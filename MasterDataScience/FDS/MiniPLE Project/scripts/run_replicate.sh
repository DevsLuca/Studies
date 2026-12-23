#!/usr/bin/env bash
# run_replicate.sh: one replicate run plus its final evaluation.
#
# Usage (inside ~/miniple-challenge, venv active, inside tmux):
#   bash run_replicate.sh candidate 1338
#   bash run_replicate.sh control   1338
#
# candidate = our Track D data (data/candidate_3b)
# control   = default course data (data/ultrafineweb_3b), the same recipe as the published run
#
# Steps: check arguments -> check data -> validate data (CPU) -> train (GPU, ~11 h)
#        -> evaluate loss -> evaluate the four benchmarks.
# Each run writes ONLY to its own folder runs/<arm>_seed<SEED>. An existing folder is never reused.
set -euo pipefail

ARM="${1:-}"
SEED="${2:-}"
if [[ "$ARM" != "candidate" && "$ARM" != "control" ]]; then
  echo "Usage: bash run_replicate.sh candidate|control SEED" >&2; exit 2
fi
if [[ ! "$SEED" =~ ^[0-9]+$ ]]; then
  echo "SEED must be an integer, e.g. 1338" >&2; exit 2
fi
if [[ "$SEED" == "1337" ]]; then
  echo "Seed 1337 is the primary run and is already done. Choose 1338 or 1339." >&2; exit 2
fi

if [[ "$ARM" == "candidate" ]]; then DATA_DIR="data/candidate_3b"; else DATA_DIR="data/ultrafineweb_3b"; fi
OUT="runs/${ARM}_seed${SEED}"

if [[ -e "$OUT" ]]; then
  echo "$OUT already exists. Never reuse an output folder. Stop." >&2; exit 1
fi
if [[ ! -f "$DATA_DIR/metadata.json" ]]; then
  echo "Missing $DATA_DIR/metadata.json. Copy the data folder first." >&2; exit 1
fi
if [[ -n "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]]; then
  echo "The GPU is busy with another process. Stop." >&2; exit 1
fi

mkdir -p "$OUT"
exec > >(tee -a "$OUT/run.log") 2>&1
echo "== $(date -Is) ARM=$ARM SEED=$SEED DATA=$DATA_DIR OUT=$OUT"

echo "== 1. Checksums of the data"
if [[ "$ARM" == "control" ]]; then
  # The default-data control must match all six official files
  grep -E ' (val_l2\.bin|stage1_l2\.bin|tokenizer\.json|decay_l2\.bin|decay_l3_qa\.bin|decay_l3_style\.bin)$' \
    baselines/3b/data.sha256 | (cd "$DATA_DIR" && sha256sum --check)
else
  # The candidate differs by design in the three decay files; check only the shared three
  grep -E ' (val_l2\.bin|stage1_l2\.bin|tokenizer\.json)$' \
    baselines/3b/data.sha256 | (cd "$DATA_DIR" && sha256sum --check)
fi

echo "== 2. Validate the data on CPU"
CUDA_VISIBLE_DEVICES="" python -u train.py --data-dir "$DATA_DIR" --validate-data-only

echo "== 3. Train (GPU)"
export CUDA_VISIBLE_DEVICES=0
python -u train.py --data-dir "$DATA_DIR" --out-dir "$OUT" \
  --stage1-tokens 2100000000 --decay-tokens 900000000 --mix-start-tokens 1500000000 \
  --micro-batch 20 --grad-accum 4 --seq-len 2048 \
  --lr 6e-4 --muon-lr 8e-4 --warmup-tokens 10000000 \
  --attn flash --loss-backend liger --dtype bf16 \
  --sampled-softmax pr360 --full-softmax-at-decay \
  --compile --compile-mode max-autotune-no-cudagraphs \
  --log-interval 10 --eval-interval 250 --eval-sequences 128 --save-interval 1000 \
  --seed "$SEED"

CKPT="$OUT/final_l3_mix.pt"
if [[ ! -f "$CKPT" ]]; then
  echo "Training did not produce $CKPT. Stop and send the log." >&2; exit 1
fi

echo "== 4. Final validation loss (full vocabulary)"
python scripts/evaluate_loss.py --checkpoint "$CKPT" \
  --data-dir baselines/validation --batch-size 20 --out "$OUT/validation.json"

echo "== 5. Four benchmarks (full suite, no --limit)"
python scripts/evaluate.py --checkpoint "$CKPT" \
  --data-dir baselines/validation --batch-size 8 --out "$OUT/evaluation.json"

echo "== $(date -Is) DONE. Copy $OUT to your PC before destroying the machine."
