# Debug log - Week 1

Every RTL bug and issue found and fixed while verifying Week 1 modules with `dksf_check.py --sim iverilog` and `verilator --lint-only -Wall`.

## Bug 1: Adder carry-out truncation and width mismatch warnings
Date: 2026-12-25    Block: adder    Found by: checker / lint
Symptom: `%Warning-WIDTH: rtl/adder.sv:15:23: Operator ADD expects 5 bits on the RHS, but RHS's VARREF 'cin' generates 1 bits.` and `%Warning-WIDTH: rtl/adder.sv:16:15: Operator ASSIGNW expects 4 bits on the Assign RHS, but Assign RHS's VARREF 'full' generates 5 bits.`
Hypothesis: The starter code declared `full` with width `W-1:0` and took `cout` from `full[W-1]`, losing the carry bit; after widening `full` to `[W:0]`, implicit operand sizing still left width mismatches on `cin` and `sum`.
Root cause: `cin` (1 bit) was added directly into a `(W+1)`-bit expression without zero-extension, and the `(W+1)`-bit `full` bus was assigned to the `W`-bit `sum` without slicing.
Fix: Widened `full` to `logic [W:0]`, assigned `full = {1'b0, a} + {1'b0, b} + {{W{1'b0}}, cin};`, sliced `sum = full[W-1:0];`, and drove `cout = full[W];`. Also removed the stale starter-code comment.
Proof: `PASS adder 1518/1518 checks -> 10/10 pts` in `dksf_check.py --sim iverilog` (all 512 4-bit cases plus 1,006 32-bit cases) and 0 warnings in `verilator --lint-only -Wall`.
Lesson: Always match operand widths explicitly and slice narrowed outputs instead of suppressing linter width warnings.

## Bug 2: Decoder infers latch and holds previous value when disabled
Date: 2026-12-25    Block: decoder    Found by: checker
Symptom: `FAIL en=0 (after a=0): got y=00000001, expected 00000000`
Hypothesis: Because `y` only failed on `en=0` immediately after `en=1`, the `always_comb` block was probably missing an assignment path when `en` is low, holding the previous value like a latch.
Root cause: `y = 8'b0;` was placed inside `if (en)` instead of before it, so when `en == 0`, `y` was never assigned and retained its previous one-hot output.
Fix: Moved `y = 8'b0;` to the top of `always_comb` before `if (en) begin y[a] = 1'b1; end`.
Proof: `PASS decoder 1016/1016 checks -> 8/8 pts` in `dksf_check.py --sim iverilog` (including all 8 enabled-then-disabled checks) and 0 warnings in `verilator --lint-only -Wall`.
Lesson: Always set default output assignments at the top of `always_comb` so every branch assigns every output.

## Bug 3: 4-to-1 mux stub always outputs zero
Date: 2026-12-25    Block: mux4    Found by: checker
Symptom: `FAIL sel=0 d0=21 d1=01 d2=c5 d3=4f: got y=00, expected 21`
Hypothesis: `mux4.sv` still had the starter stub driving a constant zero instead of selecting among `d0` to `d3`.
Root cause: The module body was unimplemented (`assign y = '0;` with a `TODO` comment).
Fix: Replaced the stub with an `always_comb` block containing `case (sel)` for `2'd0` through `2'd3` plus a `default: y = '0;` branch, and removed the `TODO` comment.
Proof: `PASS mux4 1000/1000 checks -> 8/8 pts` in `dksf_check.py --sim iverilog` and 0 warnings in `verilator --lint-only -Wall`.
Lesson: Cover every case branch and add a safe `default` assignment inside `always_comb` case statements.

## Bug 4: Comparator starter stub and leftover TODO comment
Date: 2026-12-25    Block: comparator    Found by: checker / specs+code
Symptom: `code rtl/comparator.sv: TODO left in file` (and the original starter stub forced `lt = 0`, `eq = 0`, `gt = 0` for every input).
Hypothesis: The functional logic was already implemented with signed and unsigned branches, so only the leftover `TODO` comment in the header was costing a clean-file mark.
Root cause: The starter stub had been replaced with `always_comb` using `$signed(a)`/`$signed(b)` for `is_signed = 1` and unsigned comparison for `is_signed = 0`, but line 6 still contained `// TODO: write the body.`.
Fix: Verified all 512 signed/unsigned cases pass and removed the leftover `TODO` comment line from the header.
Proof: `PASS comparator 512/512 checks -> 8/8 pts`, 0 warnings in `verilator --lint-only -Wall`, and `specs+code 8/8 clean files`.
Lesson: In SystemVerilog comparisons, cast both operands with `$signed(...)` explicitly for two's complement mode, and clear `TODO` markers once verified.

## Bug 5: Tank level indicator ignores sensor fault and level thresholds
Date: 2026-12-25    Block: tank_level    Found by: checker
Symptom: `FAIL sensor_ok=0 level=0: led=0000, expected 1010` and `FAIL sensor_ok=0 level=0: fault=0, expected 1`
Hypothesis: `tank_level.sv` still contained constant stub assignments that neither checked `sensor_ok` nor decoded `level` ranges.
Root cause: The module body was unimplemented (`state = EMPTY`, `led = 4'b0000`, `pump_on = 1'b0`, `fault = 1'b0` with `TODO`).
Fix: Implemented `always_comb` checking `!sensor_ok` first (`state = EMPTY`, `led = 4'b1010`, `pump_on = 1'b0`, `fault = 1'b1`), and for `sensor_ok = 1` mapping `0-2` (`EMPTY`, `0001`, `pump_on = 1`), `3-6` (`LOW`, `0011`), `7-11` (`HALF`, `0111`), and `12-15` (`FULL`, `1111`); removed `TODO`.
Proof: `PASS tank_level 128/128 checks -> 15/15 pts` in `dksf_check.py --sim iverilog` with no safety violation, and 0 warnings in `verilator --lint-only -Wall`.
Lesson: Always give sensor-fault handling highest priority so a fail-safe actuator like a water pump can never turn on blind.

## Bug 6: Gate Golf modules unimplemented and driving X
Date: 2026-12-25    Block: xor_n, mux2_n, fa_n    Found by: checker
Symptom: `FAIL xor_n a=0 b=0: y=x`, `FAIL mux2_n d0=0 d1=0 s=0: y=x`, `FAIL fa_n a=0 b=0 cin=0: cout=x sum=x`
Hypothesis: All three Gate Golf modules were empty stubs with no `nand2` instances driving their outputs.
Root cause: `xor_n.sv`, `mux2_n.sv`, and `fa_n.sv` contained only `// TODO` comments, leaving all outputs undriven (`x`) and triggering `rule: no nand2 gates yet`.
Fix: Built `xor_n` using 4 `nand2` gates, `mux2_n` using 4 `nand2` gates via De Morgan's form, and `fa_n` directly from 9 `nand2` gates (two 4-gate XOR stages plus one `nand2` combining the intermediate carry terms); removed `TODO` comments.
Proof: `PASS gate_golf 24/24 checks -> 6/6 pts  gates: xor_n=4 (best 4), mux2_n=4 (best 4), fa_n=9 (best 9)` and 0 warnings in `verilator --lint-only -Wall`.
Lesson: Reusing internal NAND nodes lets a full adder drop to 9 gates while staying strictly structural with no operators.
