# Block: comparator
Purpose: Parameterized W-bit combinational magnitude comparator supporting unsigned and two's complement signed inputs.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| a | in | W | First operand |
| b | in | W | Second operand |
| is_signed | in | 1 | `0` for unsigned comparison, `1` for two's complement signed comparison |
| lt | out | 1 | Asserted when `a < b` |
| eq | out | 1 | Asserted when `a == b` |
| gt | out | 1 | Asserted when `a > b` |

## Behaviour
R1. For every input combination, exactly one of `lt`, `eq`, and `gt` shall be `1'b1`.
R2. When `is_signed == 1'b0`, `a` and `b` shall be compared as unsigned integers.
R3. When `is_signed == 1'b1`, `a` and `b` shall be compared as two's complement signed integers (for example, `4'b1111` is `-1 < 4'b0001`).
R4. The block shall be purely combinational with all outputs assigned in every branch of `always_comb`.

## Corner cases
- Equal values: `a == b` gives `lt = 0, eq = 1, gt = 0` for both unsigned and signed modes (including `0 == 0` and `-1 == -1`).
- Sign-bit flip: `4'b1000` (`-8` signed, `8` unsigned) vs `4'b0111` (`7` signed, `7` unsigned).
- Negative vs positive: `4'b1111` (`-1` signed, `15` unsigned) vs `4'b0001` (`1`).
- Minimum/maximum signed and unsigned extremes.

## Assumptions
- Parameter `W` is an integer with `W >= 1` (default `W = 4`).
- Inputs are 2-state logic values (`0`/`1`).

## How it is tested
- `tb/tb_comparator.sv` via `python3 dksf_check.py --sim iverilog --only comparator`: exhaustive test of all 512 combinations at `W = 4` (256 unsigned + 256 signed).
- Verilator `--lint-only -Wall` checks for zero warnings.
