"""Summarize the final results and assign one outcome category (rules in PROPOSAL.md).

Standard library only. Run from the miniple-challenge folder on the rented machine
(or on your PC if you copy the results folder there).

Usage:
    python summarize_results.py --cand-loss runs/track_d_seed1337/validation.json \
        --cand-bench runs/track_d_seed1337/evaluation.json \
        --ref-loss runs/reference_3b_validation.json \
        --ref-bench baselines/3b/evaluation.json
"""
import argparse, json, sys
from pathlib import Path

PUBLISHED_REF_CE = 3.0082439556717873
SUCCESS_GAIN = 0.01
HARM_MARGIN = 0.01
REF_TOLERANCE = 0.001
# (task, metric used by PROTOCOL.md)
TASKS = [("hellaswag", "acc_norm"), ("piqa", "acc"), ("arc_easy", "acc"), ("arc_challenge", "acc_norm")]


def load(path):
    p = Path(path)
    if not p.exists():
        sys.exit(f"MISSING FILE: {path}")
    return json.loads(p.read_text(encoding="utf-8"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cand-loss", type=Path, required=True)
    ap.add_argument("--cand-bench", type=Path, required=True)
    ap.add_argument("--ref-loss", type=Path, default=Path("runs/reference_3b_validation.json"))
    ap.add_argument("--ref-bench", type=Path, default=Path("baselines/3b/evaluation.json"))
    args = ap.parse_args()

    cand_ce = load(args.cand_loss)["loss"]
    ref_recomputed = load(args.ref_loss)["loss"] if args.ref_loss.exists() else None
    ref_res = load(args.ref_bench)["results"]
    cand_res = load(args.cand_bench)["results"]

    print("== Cross-entropy (lower is better)")
    print(f"  published default run : {PUBLISHED_REF_CE:.6f}")
    if ref_recomputed is not None:
        d = abs(ref_recomputed - PUBLISHED_REF_CE)
        print(f"  reference re-measured : {ref_recomputed:.6f}   difference {d:.6f} (limit {REF_TOLERANCE})")
    else:
        print("  reference re-measured : not found (run the reference check first)")
    print(f"  candidate             : {cand_ce:.6f}")
    gain = PUBLISHED_REF_CE - cand_ce
    print(f"  gain (positive = better): {gain:+.6f}   success needs >= {SUCCESS_GAIN}")

    print("\n== Benchmarks (candidate minus reference, limit = 2 x reference standard error)")
    beyond = []
    for task, metric in TASKS:
        ref_v = ref_res[task][f"{metric},none"]
        ref_se = ref_res[task][f"{metric}_stderr,none"]
        cand_v = cand_res[task][f"{metric},none"]
        diff = cand_v - ref_v
        limit = 2 * ref_se
        bad = diff < -limit
        if bad:
            beyond.append(task)
        flag = "BEYOND LIMIT" if bad else "ok"
        print(f"  {task:14s} {metric:9s} ref {ref_v*100:6.2f}  cand {cand_v*100:6.2f}  "
              f"diff {diff*100:+6.2f} pts  limit -{limit*100:.2f}  {flag}")

    # Decide the category
    print("\n== Outcome")
    if ref_recomputed is not None and abs(ref_recomputed - PUBLISHED_REF_CE) > REF_TOLERANCE:
        outcome = "INCONCLUSIVE: the reference re-measurement is off. The evaluator is not trusted."
    elif cand_ce - PUBLISHED_REF_CE > HARM_MARGIN:
        outcome = "HARMFUL: candidate is worse than the default run by more than 0.01."
    elif gain >= SUCCESS_GAIN and beyond:
        outcome = ("NARROWER, NOT BETTER: loss improved, but " + ", ".join(beyond) +
                   " fell beyond its limit. Report as a shift toward the validation data.")
    elif gain >= SUCCESS_GAIN:
        outcome = "SUPPORTED (preliminary, one seed): loss gain at least 0.01 and no benchmark beyond its limit."
    else:
        outcome = "NOT SUPPORTED: loss gain is below 0.01."
    print("  " + outcome)
    return 0


if __name__ == "__main__":
    sys.exit(main())
