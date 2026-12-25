// -----------------------------------------------------------------------------
// A2 decoder: 3-to-8 decoder with enable.
// Spec: when en = 1, y has exactly one bit set: y[a] = 1. When en = 0, y = 0.
// -----------------------------------------------------------------------------
module decoder (
  input  logic       en,
  input  logic [2:0] a,
  output logic [7:0] y
);
  always_comb begin
    y = 8'b0;
    if (en) begin
      y[a] = 1'b1;
    end
  end
endmodule
