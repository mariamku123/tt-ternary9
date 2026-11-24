// Baseline: TAPS-tap 1-D convolution with signed INT4 weights and real multipliers.
// Same window/accumulator as the ternary core, for area comparison only.
`default_nettype none
module conv_int4_base #(parameter TAPS = 3, parameter ACC_W = 12) (
  input  wire                    clk, rst_n,
  input  wire                    load_w,   // 1: din carries weights (2 x 4-bit per byte)
  input  wire                    strobe,   // accept din this cycle
  input  wire                    clear,    // clear window and result
  input  wire signed [7:0]       din,
  output reg  signed [ACC_W-1:0] y,
  output reg                     out_valid
);
  localparam NB = (TAPS + 1) / 2;                 // weight bytes
  reg  signed [3:0] w [0:TAPS-1];
  reg  signed [7:0] x [0:TAPS-1];                  // x[0] = newest sample
  reg  [$clog2(NB+1)-1:0] wbyte;
  integer i;

  // combinational multiply-accumulate over the window (incl. the incoming sample)
  reg signed [ACC_W-1:0] sum;
  always @* begin
    sum = $signed(din) * w[0];
    for (i = 1; i < TAPS; i = i + 1) sum = sum + x[i-1] * w[i];
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (i = 0; i < TAPS; i = i + 1) begin w[i] <= 0; x[i] <= 0; end
      wbyte <= 0; y <= 0; out_valid <= 1'b0;
    end else begin
      out_valid <= 1'b0;
      if (clear) begin
        for (i = 0; i < TAPS; i = i + 1) x[i] <= 0;
        y <= 0;
      end else if (strobe && load_w) begin        // load 2 weights per byte
        if (2*wbyte   < TAPS) w[2*wbyte]   <= din[3:0];
        if (2*wbyte+1 < TAPS) w[2*wbyte+1] <= din[7:4];
        wbyte <= (wbyte == NB-1) ? 0 : wbyte + 1;
      end else if (strobe) begin                  // new activation
        for (i = TAPS-1; i > 0; i = i - 1) x[i] <= x[i-1];
        x[0] <= din;
        y <= sum;
        out_valid <= 1'b1;
      end
    end
  end
endmodule
`default_nettype wire
