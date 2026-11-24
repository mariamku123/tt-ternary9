// Warm-up: one ternary tap. code 01=+1, 11=-1, 00/10=0. Skip when weight or activation is zero.
module ternary_tap (input wire [1:0] w, input wire signed [7:0] x,
                    output wire signed [8:0] y, output wire skip);
  wire signed [8:0] xe = {x[7], x};                // sign-extend to 9 bits
  assign skip = (x == 8'sd0) || !(w == 2'b01 || w == 2'b11);
  assign y    = skip ? 9'sd0 : (w == 2'b01) ? xe : -xe;
endmodule
