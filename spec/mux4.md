# Block: mux4
Purpose: Parameterized W-bit combinational 4-to-1 multiplexer.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| d0 | in | W | Input selected when `sel == 2'd0` |
| d1 | in | W | Input selected when `sel == 2'd1` |
| d2 | in | W | Input selected when `sel == 2'd2` |
| d3 | in | W | Input selected when `sel == 2'd3` |
| sel | in | 2 | 2-bit select line |
| y | out | W | Selected output word |

## Behaviour
R1. When `sel == 2'd0`, `y` shall equal `d0`.
R2. When `sel == 2'd1`, `y` shall equal `d1`.
R3. When `sel == 2'd2`, `y` shall equal `d2`.
R4. When `sel == 2'd3`, `y` shall equal `d3`.
R5. The block shall use `always_comb` with a `case` statement including a `default` branch so no latch is inferred.

## Corner cases
- All four `sel` values (`0, 1, 2, 3`) explicitly exercised with distinct data values.
- All-zero and all-one data words passed through unchanged.
- Non-selected inputs changing while `sel` stays fixed must not affect `y`.
- Unexpected/default `sel` value safely drives `y = '0`.

## Assumptions
- Parameter `W` is an integer with `W >= 1` (default `W = 8`).
- Inputs are 2-state logic values (`0`/`1`).

## How it is tested
- `tb/tb_mux4.sv` via `python3 dksf_check.py --sim iverilog --only mux4`: 1,000 seeded random checks covering `W = 8`, guaranteeing all four `sel` values are hit in the first four cycles.
- Verilator `--lint-only -Wall` checks for zero warnings.
