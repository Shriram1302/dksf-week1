// -----------------------------------------------------------------------------
// A4 Gate Golf: y = a ^ b, built ONLY from nand2 instances (lib/nand2.sv).
// No assign, no always, no operators. Fewest gates wins the leaderboard.
// -----------------------------------------------------------------------------
module xor_n (input logic a, input logic b, output logic y);
  logic n1, n2, n3;

  nand2 g1 (.a(a),  .b(b),  .y(n1));
  nand2 g2 (.a(a),  .b(n1), .y(n2));
  nand2 g3 (.a(b),  .b(n1), .y(n3));
  nand2 g4 (.a(n2), .b(n3), .y(y));
endmodule
