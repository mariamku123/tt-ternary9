// Comparison: one INT4-weight multiplier tap (baseline building block)
module mult_tap (input wire signed [3:0] w, input wire signed [7:0] x, output wire signed [11:0] y);
  assign y = x * w;
endmodule
