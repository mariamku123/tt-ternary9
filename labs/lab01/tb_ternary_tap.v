module tb_ternary_tap;
  reg [1:0] w; reg signed [7:0] x; wire signed [8:0] y; wire skip;
  integer i, j, errors = 0, exp; reg [7:0] xs [0:4];
  ternary_tap dut(.w(w), .x(x), .y(y), .skip(skip));
  initial begin
    xs[0]=8'd5; xs[1]=-8'sd7; xs[2]=8'd0; xs[3]=8'd127; xs[4]=8'h80;   // incl. -128 edge case
    for (i = 0; i < 4; i = i + 1) for (j = 0; j < 5; j = j + 1) begin
      w = i; x = xs[j]; #1;
      exp = (x == 0 || w == 0 || w == 2) ? 0 : (w == 1) ? x : -x;
      if (y !== exp || skip !== (exp == 0 && (x == 0 || w == 0 || w == 2))) begin
        $display("FAIL w=%b x=%0d y=%0d exp=%0d skip=%b", w, x, y, exp, skip); errors = errors + 1;
      end
    end
    if (errors == 0) $display("PASS: ternary_tap, 20 cases (4 codes x 5 activations)");
    else $fatal(1, "%0d errors", errors);
    $finish;
  end
endmodule
