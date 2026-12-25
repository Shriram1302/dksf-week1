// -----------------------------------------------------------------------------
// A4 Gate Golf: y = s ? d1 : d0, built ONLY from nand2 instances.
// -----------------------------------------------------------------------------
module mux2_n (input logic d0, input logic d1, input logic s, output logic y);
  logic s_n, n0, n1;

  nand2 g1 (.a(s),  .b(s),   .y(s_n));
  nand2 g2 (.a(d0), .b(s_n), .y(n0));
  nand2 g3 (.a(d1), .b(s),   .y(n1));
  nand2 g4 (.a(n0), .b(n1),  .y(y));
endmodule
