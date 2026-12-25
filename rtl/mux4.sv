// -----------------------------------------------------------------------------
// A2 mux4: 4-to-1 multiplexer, W bits wide.
// Spec: y = d0 when sel = 0, d1 when sel = 1, d2 when sel = 2, d3 when sel = 3.
// -----------------------------------------------------------------------------
module mux4 #(parameter int W = 8) (
  input  logic [W-1:0] d0, d1, d2, d3,
  input  logic [1:0]   sel,
  output logic [W-1:0] y
);
  always_comb begin
    case (sel)
      2'd0:    y = d0;
      2'd1:    y = d1;
      2'd2:    y = d2;
      2'd3:    y = d3;
      default: y = '0;
    endcase
  end
endmodule
