# Block: decoder
Purpose: Combinational 3-to-8 one-hot binary decoder with active-high enable.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| en | in | 1 | Active-high enable input |
| a | in | 3 | 3-bit address/index input (0 to 7) |
| y | out | 8 | One-hot decoded output vector |

## Behaviour
R1. When `en == 1'b1`, `y` shall have exactly one bit asserted: `y[a] == 1'b1` and all other bits `0`.
R2. When `en == 1'b0`, `y` shall equal `8'b00000000` regardless of `a` or any previous value.
R3. The block shall be purely combinational with `y` assigned on every path inside `always_comb` (no inferred latch).

## Corner cases
- Transitioning `en` from `1` to `0` after every address `a = 0..7` must immediately clear `y` to `8'b00000000` instead of holding the prior one-hot output.
- Boundary indices `a = 3'd0` (`y = 8'b00000001`) and `a = 3'd7` (`y = 8'b10000000`).
- Changing `a` while `en == 0` must keep `y = 8'b00000000`.

## Assumptions
- Fixed 3-bit address input and 8-bit one-hot output.
- Inputs are 2-state logic values (`0`/`1`).

## How it is tested
- `tb/tb_decoder.sv` via `python3 dksf_check.py --sim iverilog --only decoder`: checks every `a = 0..7` enabled then immediately disabled (16 checks specifically catching latched outputs), plus 1,000 seeded random checks (1,016 checks total).
- Verilator `--lint-only -Wall` checks for zero latch or width warnings.
