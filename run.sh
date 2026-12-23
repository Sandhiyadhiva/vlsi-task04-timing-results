#!/bin/bash
# Run from this folder: bash run.sh   (needs Python 3 and Icarus Verilog; Yosys optional)
set -e
python3 make_vectors.py
# 1) Functional regression (Task 03 testbench) on the ideal design and on the delay-annotated model
iverilog -g2005 -Wall -o f1.vvp controller.v tb_simulate.v
iverilog -g2005 -Wall -o f2.vvp controller_timed.v tb_simulate.v
{ echo "== controller.v (ideal) =="; vvp f1.vvp | grep -E "SUMMARY|RESULT";
  echo "== controller_timed.v (delay-annotated) =="; vvp f2.vvp | grep -E "SUMMARY|RESULT"; } | tee sim-log.txt
# 2) Timing measurements
iverilog -g2005 -Wall -o t.vvp controller_timed.v tb_timing.v
vvp t.vvp | grep -v -E "VCD|finish" | tee timing-log.txt
python3 - <<'P'
import csv
rows=[l.strip().split(",",6) for l in open("timing-log.txt") if l.startswith("TIMING,")]
with open("timing-results.csv","w",newline="") as f:
    w=csv.writer(f); w.writerow(["test_id","test_case","condition","expected","observed","pass_fail","evidence"])
    for _,i,d,c,e,o,r in rows: w.writerow([i,d,c,e,o,r,"timing-log.txt"])
P
# 3) Optional synthesis check
if command -v yosys >/dev/null; then
  yosys -p "read_verilog controller.v; synth -top controller; ltp -noff; stat" 2>&1 | tail -40 > synthesis-log.txt
fi
