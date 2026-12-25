// -----------------------------------------------------------------------------
// A1 adder: W-bit adder with carry in and carry out.
// Spec: {cout, sum} = a + b + cin, for every input, for any W >= 1.
// -----------------------------------------------------------------------------
module adder #(parameter int W = 4) (
  input  logic [W-1:0] a,
  input  logic [W-1:0] b,
  input  logic         cin,
  output logic [W-1:0] sum,
  output logic         cout
);
  logic [W:0] full;
  assign full = {1'b0, a} + {1'b0, b} + {{W{1'b0}}, cin};
  assign sum  = full[W-1:0];
  assign cout = full[W];
endmodule
