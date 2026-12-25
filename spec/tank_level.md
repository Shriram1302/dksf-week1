# Block: tank_level
Purpose: Combinational village water-tank level indicator, LED bar driver, and fail-safe pump controller.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| level | in | 4 | 4-bit tank water-level sensor reading (`0` to `15`) |
| sensor_ok | in | 1 | Sensor health flag (`1` = healthy, `0` = fault) |
| state | out | 2 (`tank_state_e`) | Decoded tank state from `tank_pkg` (`EMPTY`, `LOW`, `HALF`, `FULL`) |
| led | out | 4 | 4-LED wall indicator pattern |
| pump_on | out | 1 | Pump enable output (active high, fail-safe off on fault) |
| fault | out | 1 | Sensor fault indicator (`1` when `sensor_ok == 0`) |

## Behaviour
R1. When `sensor_ok == 1'b0`, fault handling takes highest priority: `fault = 1'b1`, `pump_on = 1'b0`, `led = 4'b1010`, and `state = EMPTY` regardless of `level`.
R2. When `sensor_ok == 1'b1`, `fault = 1'b0` and the tank state and LED outputs shall match:
  - `level` in `0..2`: `state = EMPTY`, `led = 4'b0001`
  - `level` in `3..6`: `state = LOW`, `led = 4'b0011`
  - `level` in `7..11`: `state = HALF`, `led = 4'b0111`
  - `level` in `12..15`: `state = FULL`, `led = 4'b1111`
R3. `pump_on` shall be `1'b1` if and only if `sensor_ok == 1'b1` and `state == EMPTY` (`level` in `0..2`).
R4. The module shall import `tank_state_e` from `lib/tank_pkg.sv` and remain purely combinational with no latches.

## Corner cases
- Fault with empty tank (`sensor_ok = 0, level = 0..2`): `pump_on` must stay `0` so the pump never runs blind.
- Fault with non-empty tank (`sensor_ok = 0, level = 3..15`): `state` forced to `EMPTY`, `led = 4'b1010`, `pump_on = 0`, `fault = 1`.
- Exact range boundaries: `level = 2` vs `3`, `6` vs `7`, `11` vs `12`, and endpoints `0` and `15`.

## Assumptions
- `level` is a 4-bit unsigned reading covering `0` to `15`.
- `tank_pkg` defines `EMPTY = 2'd0`, `LOW = 2'd1`, `HALF = 2'd2`, `FULL = 2'd3`.

## How it is tested
- `tb/tb_tank_level.sv` via `python3 dksf_check.py --sim iverilog --only tank_level`: exhaustive check of all 32 input combinations (`sensor_ok` in `{0, 1}` x `level` in `0..15`), verifying all 4 outputs (128 checks total).
- Safety check in `dksf_check.py` awards 0 points if `pump_on = 1` whenever `sensor_ok = 0`.
- Verilator `--lint-only -Wall` checks for zero warnings.
