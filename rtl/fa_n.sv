// -----------------------------------------------------------------------------
// A4 Gate Golf: full adder, {cout, sum} = a + b + cin, ONLY nand2 instances.
// Instantiate nand2 directly (not xor_n), so the gate count is honest.
// -----------------------------------------------------------------------------
module fa_n (input logic a, input logic b, input logic cin, output logic sum, output logic cout);
  logic n1, n2, n3, p;
  logic n5, n6, n7;

  nand2 g1 (.a(a),   .b(b),   .y(n1));
  nand2 g2 (.a(a),   .b(n1),  .y(n2));
  nand2 g3 (.a(b),   .b(n1),  .y(n3));
  nand2 g4 (.a(n2),  .b(n3),  .y(p));

  nand2 g5 (.a(p),   .b(cin), .y(n5));
  nand2 g6 (.a(p),   .b(n5),  .y(n6));
  nand2 g7 (.a(cin), .b(n5),  .y(n7));
  nand2 g8 (.a(n6),  .b(n7),  .y(sum));

  nand2 g9 (.a(n1),  .b(n5),  .y(cout));
endmodule
