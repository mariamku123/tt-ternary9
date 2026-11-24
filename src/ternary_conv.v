// Ternary 1-D convolution core: y = sum w_i * x[n-i], w_i in {-1,0,+1} -> add / subtract / skip.
// Zero-skipping: tap skipped when weight==0 OR activation==0. Fixed 2-cycle latency (pipelined):
//   stage 1 (on strobe): shift window, register each tap's term t = +x, -x or 0
//   stage 2 (next cycle): y = sum of registered terms
`default_nettype none
module ternary_conv #(parameter TAPS = 3, parameter ACC_W = 12) (
  input  wire                    clk, rst_n,
  input  wire                    load_w,    // 1: din carries 4 x 2-bit weight codes
  input  wire                    strobe,    // accept din this cycle
  input  wire                    clear,     // clear window + result (weights kept)
  input  wire signed [7:0]       din,
  output reg  signed [ACC_W-1:0] y,
  output reg                     out_valid, // 1-cycle pulse with each new y
  output reg                     all_skip,  // every tap skipped for this sample
  output reg                     w_ready    // all weights loaded
);
  localparam NB = (TAPS + 3) / 4;                  // weight bytes (4 codes per byte)
  localparam [1:0] W_POS = 2'b01, W_NEG = 2'b11;   // 00/10 = 0
  localparam WB_W = (NB > 1) ? $clog2(NB) : 1;
  /* verilator lint_off WIDTHTRUNC */            // intended: NB-1 always fits in WB_W bits
  localparam [WB_W-1:0] WB_LAST = NB - 1;
  /* verilator lint_on WIDTHTRUNC */
  reg  [1:0]        w  [0:TAPS-1];
  reg  signed [7:0] x  [0:TAPS-1];                 // x[0] = newest sample
  reg  signed [8:0] t  [0:TAPS-1];                 // registered tap terms (9 bits: -(-128) = +128)
  reg  [WB_W-1:0]   wbyte;                         // weight byte counter (sized)
  reg               pend;                          // terms ready, y due next cycle
  reg               any_r;                         // at least one tap active (registered)
  integer i, j, k, m;                              // j: stage-1 comb, m: stage-2 comb, i/k: clocked

  // ---- stage 1 (comb): term of each tap for the window after this strobe ----
  reg signed [8:0]  tn [0:TAPS-1];
  reg [TAPS-1:0]    act;
  reg signed [7:0]  xi;
  always @* begin
    for (j = 0; j < TAPS; j = j + 1) begin
      xi = (j == 0) ? din : x[j-1];              // new window: din, then the old samples
      act[j] = (xi != 0) && (w[j] == W_POS || w[j] == W_NEG);
      if (!act[j])           tn[j] = 9'sd0;      // skip
      else if (w[j] == W_POS) tn[j] =  {xi[7], xi};
      else                    tn[j] = -{xi[7], xi};
    end
  end

  // ---- stage 2 (comb): add the registered terms ----
  reg signed [ACC_W-1:0] sum;
  always @* begin
    sum = 0;
    for (m = 0; m < TAPS; m = m + 1) sum = sum + {{(ACC_W-9){t[m][8]}}, t[m]};
  end

  // ---- control ----
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < TAPS; i = i + 1) begin w[i] <= 2'b00; x[i] <= 8'sd0; t[i] <= 9'sd0; end
      wbyte <= 0; pend <= 1'b0; any_r <= 1'b0; y <= 0; out_valid <= 1'b0; all_skip <= 1'b0; w_ready <= 1'b0;
    end else begin
      out_valid <= 1'b0; pend <= 1'b0;
      if (pend && !clear) begin y <= sum; all_skip <= ~any_r; out_valid <= 1'b1; end   // stage 2
      if (clear) begin
        for (i = 0; i < TAPS; i = i + 1) begin x[i] <= 8'sd0; t[i] <= 9'sd0; end
        y <= 0; all_skip <= 1'b0;
      end else if (strobe && load_w) begin         // 4 weight codes per byte, tap 0 in [1:0]
        for (k = 0; k < 4; k = k + 1)
          if (4*wbyte + k < TAPS) w[4*wbyte + k] <= din[2*k +: 2];
        if (wbyte == WB_LAST) begin wbyte <= 0; w_ready <= 1'b1; end
        else wbyte <= wbyte + 1'b1;
      end else if (strobe) begin                   // stage 1: new activation
        for (i = TAPS-1; i > 0; i = i - 1) x[i] <= x[i-1];
        x[0] <= din;
        for (i = 0; i < TAPS; i = i + 1) t[i] <= tn[i];
        any_r <= |act; pend <= 1'b1;
      end
    end
  end
endmodule
`default_nettype wire
