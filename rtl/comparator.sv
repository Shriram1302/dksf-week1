// -----------------------------------------------------------------------------
// A2 comparator: compares two W-bit numbers.
// Spec: exactly one of lt, eq, gt is 1.
//   is_signed = 0: a and b are unsigned.
//   is_signed = 1: a and b are two's complement (e.g. 4'b1111 = -1 < 4'b0001).
// -----------------------------------------------------------------------------
module comparator #(parameter int W = 4) (
  input  logic [W-1:0] a,
  input  logic [W-1:0] b,
  input  logic         is_signed,
  output logic         lt,
  output logic         eq,
  output logic         gt
);
  always_comb begin
    if (is_signed) begin
      lt = ($signed(a) < $signed(b));
      eq = ($signed(a) == $signed(b));
      gt = ($signed(a) > $signed(b));
    end
    else begin
      lt = (a < b);
      eq = (a == b);
      gt = (a > b);
    end

  end

endmodule

