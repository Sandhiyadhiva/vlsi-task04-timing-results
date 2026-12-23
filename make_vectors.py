"""Convert practice-data.csv to vectors.mem (bits: reset enable a b expected). Run from this folder."""
import csv
rows = list(csv.DictReader(open("practice-data.csv", newline="")))
with open("vectors.mem", "w") as f:
    for r in rows:
        f.write("".join(r[k] for k in ("reset","enable","input_a","input_b","expected_output")) + f"  // {r['case_id']}\n")
open("ids.txt", "w").write("\n".join(r["case_id"] for r in rows) + "\n")
print(len(rows), "vectors written")
