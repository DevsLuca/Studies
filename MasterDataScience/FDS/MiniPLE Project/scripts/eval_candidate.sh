#!/usr/bin/env bash
# eval_candidate.sh  (punto 12)
# Run inside ~/miniple-challenge with the venv active, in tmux, AFTER training finished.
# Order: install eval tools -> verify evaluator on the reference model -> evaluate candidate -> summary.
# Stops at the first problem.
set -euo pipefail
export CUDA_VISIBLE_DEVICES=0
CAND_DIR=runs/track_d_seed1337
CAND_CKPT="$CAND_DIR/final_l3_mix.pt"
REF_CE="3.0082439556717873"

echo "== 0. Check the candidate checkpoint exists"
if [ ! -f "$CAND_CKPT" ]; then
  echo "Missing $CAND_CKPT. Training did not finish. Stop and send the output of: ls $CAND_DIR"
  exit 1
fi

echo "== 1. Install the benchmark tools (once)"
python -m pip install -r requirements-eval.txt

echo "== 2. Verify the evaluator on the published reference model"
python scripts/download_checkpoints.py --checkpoint 3b
python scripts/verify_artifacts.py --checkpoints 3b
python scripts/evaluate_loss.py --checkpoint baselines/3b/final_l3_mix.pt \
  --data-dir baselines/validation --batch-size 20 --out runs/reference_3b_validation.json
python - <<PY
import json, sys
got = json.load(open("runs/reference_3b_validation.json"))["loss"]
ref = float("$REF_CE")
diff = abs(got - ref)
print(f"reference loss re-measured: {got:.6f}  published: {ref:.6f}  difference: {diff:.6f}")
if diff > 0.001:
    print("REFERENCE CHECK FAILED (limit 0.001). Stop. Do not use the candidate numbers.")
    sys.exit(1)
print("Reference check passed.")
PY

echo "== 3. Candidate validation loss"
python scripts/evaluate_loss.py --checkpoint "$CAND_CKPT" \
  --data-dir baselines/validation --batch-size 20 --out "$CAND_DIR/validation.json"

echo "== 4. Candidate benchmarks (full suite, no --limit; takes a while)"
python scripts/evaluate.py --checkpoint "$CAND_CKPT" \
  --data-dir baselines/validation --batch-size 8 --out "$CAND_DIR/evaluation.json"

echo "== 5. Summary and outcome"
python summarize_results.py --cand-loss "$CAND_DIR/validation.json" \
  --cand-bench "$CAND_DIR/evaluation.json" \
  --ref-loss runs/reference_3b_validation.json \
  --ref-bench baselines/3b/evaluation.json
echo "Done. Copy runs/ to your PC before destroying the machine."
