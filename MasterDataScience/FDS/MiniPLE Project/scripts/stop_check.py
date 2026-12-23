"""Monitor a candidate run against a control run, checkpoint by checkpoint.

Standard library only. Read-only: it never changes any file.

Rules (as amended in PROPOSAL.md, section 6):
  - Before the cooldown (step 12,817): NO pass/fail rule. Differences are printed
    so they can be described in the report.
  - After the cooldown starts: STOP if the candidate is more than 0.05 nat above the control.
  - A NaN loss stops the run.

Usage (from the miniple-challenge folder):
  python stop_check.py --candidate runs/cand_seed1338/metrics.jsonl --control runs/ctrl_seed1338/metrics.jsonl

Exit codes: 0 = keep going, 1 = STOP.
"""
import argparse, json, math, sys
from pathlib import Path

COOLDOWN_STEP = 12817
STOP_MARGIN = 0.05


def validation_points(path):
    pts = {}
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if line.strip():
            row = json.loads(line)
            if row.get("event") == "validation":
                pts[row["step"]] = row["loss"]
    return pts


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidate", type=Path, required=True)
    ap.add_argument("--control", type=Path, required=True)
    args = ap.parse_args()

    cand = validation_points(args.candidate)
    ctrl = validation_points(args.control)
    shared = sorted(set(cand) & set(ctrl))
    if not shared:
        print("No matching validation points yet. Keep going.")
        return 0

    status = 0
    print(f"{'step':>7} {'control CE':>11} {'candidate CE':>13} {'diff':>9}  note")
    for s in shared:
        diff = cand[s] - ctrl[s]
        if math.isnan(cand[s]):
            note = "NaN: STOP"
            status = 1
        elif s < COOLDOWN_STEP:
            note = "before cooldown (descriptive)"
        elif diff > STOP_MARGIN:
            note = "STOP: more than 0.05 above control"
            status = 1
        else:
            note = "ok"
        print(f"{s:>7} {ctrl[s]:>11.4f} {cand[s]:>13.4f} {diff:>+9.4f}  {note}")
    print()
    print("STOP THE RUN." if status else "KEEP GOING: within the stop rules.")
    return status


if __name__ == "__main__":
    sys.exit(main())
