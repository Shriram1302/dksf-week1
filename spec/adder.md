# Block: adder
Purpose: Parameterized W-bit combinational binary adder with carry input and carry output.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| a | in | W | First unsigned/two's complement operand |
| b | in | W | Second unsigned/two's complement operand |
| cin | in | 1 | Carry-in bit |
| sum | out | W | Lower W bits of `a + b + cin` |
| cout | out | 1 | Carry-out bit (MSB of `(W+1)`-bit result) |

## Behaviour
R1. The concatenated output `{cout, sum}` shall equal `{1'b0, a} + {1'b0, b} + {{W{1'b0}}, cin}` for every input combination and any parameter `W >= 1`.
R2. The block shall be purely combinational with no latches and no lint width mismatches.
R3. `cout` shall be bit `W` of the `(W+1)`-bit sum, and `sum` shall be bits `[W-1:0]`.

## Corner cases
- All zeros: `a = 0, b = 0, cin = 0` produces `cout = 0, sum = 0`.
- Overflow from all ones: `a = 32'hFFFFFFFF, b = 1, cin = 0` produces `cout = 1, sum = 0`.
- Carry propagation via `cin`: `a = 32'hFFFFFFFF, b = 0, cin = 1` produces `cout = 1, sum = 0`.
- Maximum inputs: `a = 32'hFFFFFFFF, b = 32'hFFFFFFFF, cin = 1` produces `cout = 1, sum = 32'hFFFFFFFF`.
- Signed boundary values: `32'h7FFFFFFF + 1` and `32'h80000000 + 32'h80000000`.
- Minimum width `W = 1` must preserve `(W+1)`-bit carry-out arithmetic without width errors.

## Assumptions
- Parameter `W` is an integer with `W >= 1` (default `W = 4`).
- Inputs are 2-state logic values (`0`/`1`).

## How it is tested
- `tb/tb_adder.sv` via `python3 dksf_check.py --sim iverilog --only adder`: exhaustive test of all 512 combinations at `W = 4`, 6 targeted 32-bit corner cases, and 1,000 seeded random 32-bit cases (1,518 checks total).
- Verilator `--lint-only -Wall` checks for zero width or style warnings.
