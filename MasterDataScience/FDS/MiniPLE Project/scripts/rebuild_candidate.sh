#!/usr/bin/env bash
# rebuild_candidate.sh
# Builds the Track D candidate data on a rented GPU machine (CPU work only).
# Usage:
#   bash rebuild_candidate.sh            # full run: clone, patch, build, verify (a few hours)
#   bash rebuild_candidate.sh --verify  # only re-check an existing candidate_3b folder
# Run it inside tmux:  tmux new -s prep   then   bash rebuild_candidate.sh
set -euo pipefail

MODE="${1:-full}"
cd "$HOME"

echo "== 1. Get course code v1.1.0"
if [ ! -d miniple-challenge ]; then
  git clone --branch v1.1.0 https://github.com/spindro/miniple-challenge.git
fi
cd miniple-challenge

echo "== 2. Apply the Track D patch (once)"
cat > ../track_d_cooldown.patch <<'PATCH_EOF'
diff --git a/prepare_data.py b/prepare_data.py
index b4df763..9300c7f 100644
--- a/prepare_data.py
+++ b/prepare_data.py
@@ -381,9 +381,9 @@ def main():
 
     # Budget only the active mixture, with margin for update/cycle rounding.
     l2_mixed = math.ceil((args.stage1_tokens - args.mix_start_tokens) * 0.75
-                         + args.decay_tokens * 0.5) + 1_000_000
+                         + args.decay_tokens * (4 / 6)) + 1_000_000
     l3_each = math.ceil((args.stage1_tokens - args.mix_start_tokens) * 0.125
-                        + args.decay_tokens * 0.25) + 1_000_000
+                        + args.decay_tokens * (1 / 6)) + 1_000_000
     l2_targets = [
         (args.out_dir / "val_l2.bin", args.val_tokens + 1),
         (args.out_dir / "stage1_l2.bin", args.mix_start_tokens + 1),
@@ -426,9 +426,9 @@ def main():
                 "Ultra-FineWeb-L3 English Multi-Style Synthetic": 0.125,
             },
             "decay_l3_mix": {
-                "Ultra-FineWeb L2": 0.50,
-                "Ultra-FineWeb-L3 English QA Synthetic": 0.25,
-                "Ultra-FineWeb-L3 English Multi-Style Synthetic": 0.25,
+                "Ultra-FineWeb L2": 4 / 6,
+                "Ultra-FineWeb-L3 English QA Synthetic": 1 / 6,
+                "Ultra-FineWeb-L3 English Multi-Style Synthetic": 1 / 6,
             },
         },
         "datasets": {
diff --git a/train.py b/train.py
index 05c24f6..f3ebe0f 100644
--- a/train.py
+++ b/train.py
@@ -109,7 +109,7 @@ class DecayMixtureLoader:
     """
 
     stable_pattern = ("l2", "l2", "l2", "qa", "l2", "l2", "l2", "style")
-    cooldown_pattern = ("l2", "l2", "qa", "style")
+    cooldown_pattern = ("l2", "l2", "l2", "l2", "qa", "style")
 
     def __init__(self, l2: MemmapTokenLoader, qa: MemmapTokenLoader, style: MemmapTokenLoader):
         self.loaders = {"l2": l2, "qa": qa, "style": style}
@@ -592,12 +592,12 @@ def main():
     expected_stable = {"Ultra-FineWeb L2": 0.75,
                        "Ultra-FineWeb-L3 English QA Synthetic": 0.125,
                        "Ultra-FineWeb-L3 English Multi-Style Synthetic": 0.125}
-    expected_cooldown = {"Ultra-FineWeb L2": 0.5,
-                         "Ultra-FineWeb-L3 English QA Synthetic": 0.25,
-                         "Ultra-FineWeb-L3 English Multi-Style Synthetic": 0.25}
+    expected_cooldown = {"Ultra-FineWeb L2": 4 / 6,
+                         "Ultra-FineWeb-L3 English QA Synthetic": 1 / 6,
+                         "Ultra-FineWeb-L3 English Multi-Style Synthetic": 1 / 6}
     if (curriculum.get("stable_l3_mix") != expected_stable
             or curriculum.get("decay_l3_mix") != expected_cooldown):
-        raise ValueError("Prepared data metadata must declare the 75/12.5/12.5 stable and 50/25/25 cooldown mixtures")
+        raise ValueError("Prepared data metadata must declare the 75/12.5/12.5 stable and the Track D cooldown mixture (2/3 L2, 1/6 QA, 1/6 style)")
     source_microbatches = {"l2": 0, "qa": 0, "style": 0}
     for steps, pattern in ((stable_mix_steps, DecayMixtureLoader.stable_pattern),
                            (decay_steps, DecayMixtureLoader.cooldown_pattern)):
PATCH_EOF
if git apply --check -R ../track_d_cooldown.patch 2>/dev/null; then
  echo "Patch already applied, skipping."
else
  git apply ../track_d_cooldown.patch
  echo "Patch applied."
fi
git diff --stat

if [ "$MODE" != "--verify" ]; then
  echo "== 3. Install what preparation needs"
  python3 -m pip install --quiet "datasets==5.0.1" tokenizers numpy huggingface_hub tqdm pyarrow

  echo "== 4. Build candidate data (a few hours)"
  python3 -u prepare_data.py --out-dir data/candidate_3b
fi

echo "== 5. Verify shared files match the control (must all be OK)"
cd data/candidate_3b
grep -E ' (val_l2\.bin|stage1_l2\.bin|tokenizer\.json)$' ../../baselines/3b/data.sha256 | sha256sum --check
SHARED_OK=$?

echo "== 6. Decay files (expected to DIFFER by design; shown for the record)"
grep -E ' (decay_l2\.bin|decay_l3_qa\.bin|decay_l3_style\.bin)$' ../../baselines/3b/data.sha256 | sha256sum --check || true

echo "== 7. Result"
if [ "$SHARED_OK" -eq 0 ]; then
  echo "Shared files match. Candidate data is ready for the training check."
else
  echo "Shared files DO NOT match. Stop here. Do not train on this data."
  exit 1
fi
