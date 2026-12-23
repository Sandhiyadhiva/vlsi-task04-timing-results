# Task 04: Document timing and results (simulated digital controller)

All data is fictional or synthetic. **All delay numbers below are ASSUMED example values, not measured on a real chip or taken from a cell library.** Results show how the design behaves with those assumptions.

## 1. What this documents
Timing behaviour and test results of the controller from Tasks 01 to 03:
`q <= (NOT reset) AND enable AND input_a AND input_b` on the rising clock edge, synchronous active-high reset.

## 2. Timing assumptions
| Parameter | Value | Meaning |
|---|---|---|
| Clock | 100 MHz (10 ns) | Target clock |
| tCQ | 0.5 ns | Clock-to-output delay |
| tCOMB | 0.4 ns | Delay of the input logic before the flop |
| tSU | 0.3 ns | Flop setup time |
| tHD | 0.1 ns | Flop hold time |
| External input delay | 1.0 ns | Inputs arrive 1 ns after the clock edge (used for the period sweep) |

Required input stability before an edge (setup requirement) = tCOMB + tSU = **0.70 ns**.
The design has no feedback path, so the only timed paths are input to flop and flop to output.

## 3. Timing results (from `timing-log.txt`, summarized in `timing-results.csv`)
| Check | Result | Status |
|---|---|---|
| Clock-to-output delay | Measured 0.50 ns (assumed 0.50 ns) | PASS |
| Setup at 100 MHz: data 2.00, 1.00, 0.80, 0.75 ns before edge | Captured correctly (slack +1.30, +0.30, +0.10, +0.05 ns) | PASS |
| Setup at 100 MHz: data 0.65, 0.60, 0.20 ns before edge | Violation, output X (slack -0.05, -0.10, -0.50 ns) | PASS (violation detected as expected) |
| Period sweep (input launched 1.0 ns after edge): 10, 5, 2.5, 2.0, 1.8, 1.75 ns | Correct output | PASS |
| Period sweep: 1.65, 1.5, 1.2 ns | Violation, output X | PASS (violation detected as expected) |
| Hold: input changes 0.30, 0.11 ns after edge | Correct output | PASS |
| Hold: input changes 0.09, 0.05 ns after edge | Violation, output X | PASS (violation detected as expected) |

**Derived numbers (from the assumed values):**
- Setup slack at 100 MHz with the 1.0 ns input delay: 10.0 - 1.0 - 0.7 = **+8.3 ns**.
- Minimum period: 1.0 + 0.7 = 1.7 ns, so the maximum clock is about **588 MHz**. The simulation agrees: 1.75 ns passes and 1.65 ns fails.

## 4. Functional results (from `sim-log.txt`)
The Task 03 testbench (`tb_simulate.v`) was run on both the ideal design and the delay-annotated model:
| Design | Checks | Failures | Result |
|---|---|---|---|
| `controller.v` (ideal) | 25 | 0 | ALL PASS |
| `controller_timed.v` (with delays) | 25 | 0 | ALL PASS |

This includes all 16 rows of `practice-data.csv`, reset priority, enable low, reset between clock edges, X input and recovery.

## 5. Synthesis result (Yosys, `synthesis-log.txt`)
- 3 cells: 1 flip-flop with synchronous reset (`$_SDFF_PP0_`), 1 NAND and 1 AND-NOT gate.
- Longest combinational path: 2 gates (input to flop).

## 6. Files
| File | Purpose |
|---|---|
| `README.md` | This report |
| `controller.v` | Design (Task 02) |
| `controller_timed.v` | Same logic with assumed delays and setup/hold checks (X on violation) |
| `tb_simulate.v` | Functional testbench (Task 03) |
| `tb_timing.v` | Timing testbench (setup, hold, clock-to-output, period sweep) |
| `vectors.mem`, `make_vectors.py` | Vectors from `practice-data.csv` |
| `run.sh` | Runs everything |
| `sim-log.txt`, `timing-log.txt`, `timing-results.csv`, `synthesis-log.txt`, `timing_waveform.vcd` | Evidence |
| `practice-data.csv`, `data-dictionary.csv`, `validation-template.csv` | Supplied inputs |

## 7. Workflow (original to output)
`practice-data.csv` -> `make_vectors.py` -> `vectors.mem` -> `tb_simulate.v` -> `sim-log.txt`
`controller_timed.v` + `tb_timing.v` -> `timing-log.txt` -> `timing-results.csv`
`controller.v` -> Yosys -> `synthesis-log.txt`

## 8. Reproduce
Needs Python 3 and Icarus Verilog (`sudo apt install iverilog`); Yosys is optional. From this folder run: `bash run.sh`
Open `timing_waveform.vcd` in GTKWave to see the waveforms.

## 9. Decisions and limitations
- The delay values are assumptions chosen to demonstrate the method. With a real cell library and place-and-route, the numbers would differ.
- This is a simulation-based timing check, not static timing analysis (no OpenSTA or vendor tool was used).
- The delay model is behavioural: setup and hold are checked from the time inputs last changed, and a violation gives X. It does not model metastability, clock skew, jitter or temperature and voltage variation.
- No clock-domain crossing or reset synchronizer is covered.
