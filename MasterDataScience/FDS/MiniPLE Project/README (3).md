<div align="center">

# 🚀 Team Rocket
### More Web Text in the Cooldown
*MiniPLE Challenge · Track D · Fundamentals of Data Science 2026*

![Track](https://img.shields.io/badge/MiniPLE-Track%20D%20(data)-4C72B0)
![Verdict](https://img.shields.io/badge/hypothesis-not%20supported-D64B45)
![Main run](https://img.shields.io/badge/main--run%20gain-0.0090%20nat-DD8452)
![Mean](https://img.shields.io/badge/3--seed%20mean%20gain-0.0111%20nat-2ea44f)
![GPU](https://img.shields.io/badge/GPU-RTX%203090-76B900?logo=nvidia&logoColor=white)
![PyTorch](https://img.shields.io/badge/PyTorch-2.8-EE4C2C?logo=pytorch&logoColor=white)

</div>

## 🎯 The challenge: same model, lower loss

The [MiniPLE challenge](https://github.com/spindro/miniple-challenge) gives every group the same small language model and the same hardware:

<div align="center">

| 🧠 Parameters | 📚 Training tokens | 🖥️ GPU | 📏 Reference validation CE |
|:---:|:---:|:---:|:---:|
| **146.5M** | **3.0B** (18,310 steps) | **1 × RTX 3090** | **3.008244** |

</div>

> 📏 **Cross-entropy (CE)** is the average negative log-probability that the model gives to the correct next token, measured on a frozen validation set. **Lower CE = better predictions.**

## 🧭 Track D: change only the data

| | |
|:---|:---|
| 🔒 **Fixed points** | Architecture, optimizer and learning-rate schedule |
| 🔧 **Change** | Exactly one data factor (mixture, order, filtering…) |
| 🎯 **Objective A** | Lower validation CE at exactly **2,999,910,400 tokens** |

The reference recipe feeds the model three kinds of text in three phases:

- 🔵 **Web text (L2)**: quality-filtered web pages from Ultra-FineWeb.
- 🟢 **QA**: synthetic question-and-answer text.
- 🟠 **Style**: synthetic texts rewritten in different styles.

Phases 1 and 2 are identical in both models. **We only change the last phase: the cooldown, 0.9B tokens, 30% of training.**

<p align="center">
  <img src="figures/data_mixture.png" width="720" alt="Data mixture per training phase, reference versus ours">
</p>

---

## 🤔 Why we changed only the cooldown

We considered three data changes:

| | Idea | Problem / advantage | |
|:---:|:---|:---|:---:|
| ⚪ `filter` | Only high-quality web pages | Changes early data, so no valid control; high-score pages are ~19% shorter, so quality and length get mixed | ❌ **Rejected** |
| ⚪ `flat` | 60/20/20 from 1.5B tokens | Changes phase 2 *and* the cooldown: two factors at once | ❌ **Rejected** |
| ⭐ `cooldown` | New mix in the last 0.9B tokens | First 12,817 steps identical; one single factor changes | ✅ **Selected** |

Two reasons made the cooldown the interesting place to act:

- 📉 **The learning rate goes to 0**, so the last data shape the final weights most.
- 🎯 **The validation set is only web text**, so we move the final mix closer to it.

## 📝 Hypothesis (fixed before training)

<div align="center">

| Cooldown mixture | 🔵 Web | 🟢 QA | 🟠 Style |
|:---|:---:|:---:|:---:|
| 📘 Reference | 50% | 25% | 25% |
| ⭐ **Ours** | **66.7%** (2/3) | **16.7%** (1/6) | **16.7%** (1/6) |

</div>

| | Criterion | Rule |
|:---:|:---|:---|
| 🎯 | **Primary** | CE gain **≥ 0.01 nat** over the reference (δ = 0.01) |
| 🛡️ | **Guard** | **No drop > 2 SE** on any of the 4 benchmarks (HellaSwag, PIQA, ARC-Easy, ARC-Challenge) |

> 🛡️ **Why a guard?** Validation is web text too, so more web text could lower CE just by fitting it.

---

## ⚙️ Implementation & verification

### 🧩 Micro-batch pattern, repeated through the cooldown

```
🔵 Web   🔵 Web   🔵 Web   🔵 Web   🟢 QA   🟠 Style     =  exactly 2/3 · 1/6 · 1/6
```

Each training step is made of 4 micro-batches, each drawn from one source. A 60/20/20 split doesn't fit the 21,972 cooldown micro-batches, so we repeat this pattern of six. The whole change is one patch, [`patch/track_d_cooldown.patch`](patch/track_d_cooldown.patch), touching two course files:

```diff
# train.py: the cooldown pattern and the check on the declared mixture
- cooldown_pattern = ("l2", "l2", "qa", "style")
+ cooldown_pattern = ("l2", "l2", "l2", "l2", "qa", "style")
- expected_cooldown = {L2: 0.5,   QA: 0.25,  style: 0.25}
+ expected_cooldown = {L2: 4 / 6, QA: 1 / 6, style: 1 / 6}

# prepare_data.py: token budgets of the cooldown files and the declared mixture
- ... + args.decay_tokens * 0.5    (L2)     ... + args.decay_tokens * 0.25   (QA, style)
+ ... + args.decay_tokens * (4 / 6) (L2)    ... + args.decay_tokens * (1 / 6) (QA, style)
```

The cooldown files were then prepared again with the patched `prepare_data.py`.

<div align="center">

| Cooldown tokens per source (M) | 🔵 Web | 🟢 QA | 🟠 Style |
|:---|:---:|:---:|:---:|
| 📘 Reference | 450 | 225 | 225 |
| ⭐ **Ours** | **600** | **150** | **150** |

</div>

### ✅ Verified

- ✅ **SHA-256**: shared data files match the reference.
- ✅ **v1.1.0**: same training code and settings.
- ✅ **3.008244**: reference re-evaluated on our setup, exact match.
- ✅ **Every token is seen exactly once**: ours also reads ~150M web tokens the reference never saw.

<div align="center">

| 🎲 **3 seeds** | ⏱️ **~10 h** | 💸 **~$2.3** |
|:---:|:---:|:---:|
| 1337 · 1338 · 1339 | per run on RTX 3090, [Vast.ai](https://docs.vast.ai) | per run |

</div>

<details>
<summary><b>📦 Full token accounting over the whole run</b> (click to expand)</summary>

<br>

Millions of tokens. Phases 1 and 2 are identical for both models.

| Phase | Model | 🔵 Web | 🟢 QA | 🟠 Style | Share (%) |
|:---|:---:|:---:|:---:|:---:|:---:|
| 1: 0–1.5B | both | 1500.0 | 0 | 0 | 100 / 0 / 0 |
| 2: 1.5–2.1B | both | 450.0 | 75.0 | 75.0 | 75 / 12.5 / 12.5 |
| 3: 2.1–3.0B | reference | 450.0 | 225.0 | 225.0 | 50 / 25 / 25 |
| 3: 2.1–3.0B | **ours** | **600.0** | **150.0** | **150.0** | **66.7 / 16.7 / 16.7** |
| **Total** | reference | 2399.9 | 300.0 | 300.0 | 80 / 10 / 10 |
| **Total** | **ours** | **2549.9** | **225.0** | **225.0** | **85 / 7.5 / 7.5** |

</details>

---

## 🏆 Main results: just below the threshold

<div align="center">

| Run | Validation CE | Gain over reference |
|:---|:---:|:---:|
| 📘 Reference | 3.008244 | – |
| 🔴 **Main run (seed 1337)** | **2.999236** | **0.0090** |
| 🔵 Seed 1338 | 2.995729 | 0.0125 |
| 🔵 Seed 1339 | 2.996467 | 0.0118 |
| 🟢 **Mean of 3 seeds** | **2.997144** | **0.0111** |
| 🎯 Threshold δ | | 0.0100 |

</div>

> ⚖️ **Hypothesis not supported.** The main run gains **0.0090 nat** (CE 3.008244 → 2.999236), missing the threshold δ = 0.0100 by **0.0010**. The threshold was fixed **before** training and **never changed** after the results.

<p align="center">
  <img src="figures/ce_gain_by_seed.png" width="720" alt="CE gain over the reference for each seed, with the 0.01 threshold">
</p>

**All 3 seeds beat the reference.** The error bar on the mean is its 95% interval (0.0065–0.0157): it crosses 0.01, so we can't tell if the true gain is above it.

## 🛡️ Benchmarks: the guard holds

<p align="center">
  <img src="figures/benchmarks_worst_run.png" width="720" alt="Worst of our three runs versus the largest allowed drop on each benchmark">
</p>

- 📉 **Largest drop:** −1.31 on ARC-Easy (seed 1339), against a limit of −2.04.
- ⚖️ **Mean change** per benchmark stays within ±0.6 points.
- 🔗 **One shared reference:** we don't read these small differences as an effect.

<details>
<summary><b>📊 All benchmark results</b> (click to expand)</summary>

<br>

Reference accuracy, then each run's change in points. 15,428 items in total.

| | HellaSwag | PIQA | ARC-Easy | ARC-Challenge |
|:---|:---:|:---:|:---:|:---:|
| 📘 Reference | 32.60% | 64.85% | 54.63% | 26.37% |
| Seed 1337 | +0.46 | −0.16 | −0.29 | +0.26 |
| Seed 1338 | +0.55 | −0.32 | −0.17 | +0.25 |
| Seed 1339 | +0.36 | −1.19 | −1.31 | +0.42 |
| **Mean** | **+0.46** | **−0.56** | **−0.59** | **+0.31** |
| 🛡️ Largest drop allowed (2 SE) | −0.94 | −2.23 | −2.04 | −2.58 |

</details>

---

## 🔍 Interpretation & limitations

> 🔵 Over the whole run, **web text goes from 80% to 85%** of all training tokens (QA and style from 10% to 7.5% each). Validation is web text too, so a lower CE is the expected direction.

### 🚧 Limitations

- 🎭 **Distribution match:** we can't separate a general gain from a better fit to web text.
- 🔗 **One reference run:** the reference's own seed variation is unknown.
- 🧪 **Development set:** all results are on the dev set; reference benchmark scores are the published values.

### 🔭 Next steps

- 🍰 The last ~1M tokens of the reference QA and style files were read by **neither** model: a free held-out set for per-source loss.
- 🔁 Reference runs with seeds 1338 and 1339 would give a properly matched control.

## 🏁 Conclusion

> **More web text in the cooldown lowers CE consistently, just not quite enough to clear our 0.01 bar.**

---

## 🔁 Reproduce it

Our scripts run from the root of the course repo, so they are copied there first (no names clash with the course files).

```bash
# 1. Course code, release v1.1.0, in the home folder (rebuild_candidate.sh expects ~/miniple-challenge)
git clone --branch v1.1.0 https://github.com/spindro/miniple-challenge.git ~/miniple-challenge
cp scripts/*.sh scripts/*.py ~/miniple-challenge/
cd ~/miniple-challenge

# 2. Candidate data + patch. rebuild_candidate.sh applies patch/track_d_cooldown.patch,
#    builds data/candidate_3b (a few hours of CPU) and checks the three shared files
#    (val_l2.bin, stage1_l2.bin, tokenizer.json) against baselines/3b/data.sha256.
bash rebuild_candidate.sh
#    If data/candidate_3b was already built (we used the notebooks in colab/), copy it in and run:
#    bash rebuild_candidate.sh --verify      -> "Shared files match. Candidate data is ready..."

# 3. Environment (course install script: PyTorch 2.8.0, CUDA 12.8)
bash scripts/install.sh && source .venv/bin/activate

# 4. Validate the prepared data on CPU
python -u train.py --data-dir data/candidate_3b --validate-data-only

# 5. Train seed 1337 (~10 h on one RTX 3090). scripts/train.sh always uses seed 1337.
GPU_ID=0 DATA_DIR=data/candidate_3b OUT_DIR=runs/track_d_seed1337 bash scripts/train.sh

# 6. Official evaluation: re-measures the reference (must be within 0.001 of 3.008244),
#    then frozen CE (batch 20, BF16), the four benchmarks and the verdict (summarize_results.py).
#    It reads runs/track_d_seed1337, so keep exactly that folder name.
bash eval_candidate.sh

# 7. Seeds 1338 and 1339: run_replicate.sh calls train.py with --seed and the same
#    parameters as scripts/train.sh, then evaluates. Output: runs/candidate_seed<SEED>/
bash run_replicate.sh candidate 1338
bash run_replicate.sh candidate 1339
```

> 🚦 `stop_check.py` compares a run's validation curve with a control while it trains (descriptive before step 12,817, STOP above +0.05 nat after it):
> `python stop_check.py --candidate runs/candidate_seed1338/metrics.jsonl --control baselines/3b/metrics.jsonl`

> 📊 Our seed gains are computed against the **published reference** (3.008244). `summarize_replicates.py` and `run_replicate.sh control SEED` are there for paired candidate-vs-control runs, which we did not run (see Limitations).

> ☁️ GPUs were rented on [Vast.ai](https://docs.vast.ai); the data were prepared on Google Colab.

## 📁 What's inside

```
.
├── docs/
│   ├── PROPOSAL.md              📝 hypothesis, decision rules, chronology, declarations
│   └── RUNBOOK_REPLICHE.md      📋 step-by-step guide for the replicate runs (Italian)
├── patch/
│   └── track_d_cooldown.patch   🧩 the only change to the course code (train.py, prepare_data.py)
├── scripts/
│   ├── rebuild_candidate.sh     🏗️ applies the patch, builds or verifies data/candidate_3b
│   ├── eval_candidate.sh        📏 reference check, then CE, benchmarks and verdict for seed 1337
│   ├── summarize_results.py     ⚖️ applies the pre-registered rules, prints the outcome category
│   ├── run_replicate.sh         🎲 one run with any seed except 1337 (candidate or control) + evaluation
│   ├── summarize_replicates.py  📊 candidate-vs-control gain per seed (needs paired control runs)
│   └── stop_check.py            🚦 monitors a run's validation curve against a control
├── colab/                       ☁️ notebooks that built the control and candidate data on Colab (CPU)
├── results/
│   ├── seed1337/                📈 metrics and evaluation of the main run
│   └── replicas/                📈 seeds 1338 and 1339
├── figures/                     🖼️ figures used in this README
├── report/                      📄 two-page report (LaTeX sources + PDF)
├── slides/                      🎤 presentation (PDF)
├── .gitignore                   🚫 data, runs, checkpoints and the course clone are never committed
└── README.md
```

> 💾 Data (~6 GB per folder) and checkpoints (1.4 GB each) are not in git: see `.gitignore`.

## 📚 References

- T. Hastie, R. Tibshirani, J. Friedman. *The Elements of Statistical Learning*. Springer, 2nd ed., 2009.
- G. James, D. Witten, T. Hastie, R. Tibshirani, J. Taylor. *An Introduction to Statistical Learning: With Applications in Python*. Springer, 2023.
- MiniPLE Challenge contributors. [MiniPLE student challenge](https://github.com/spindro/miniple-challenge), release v1.1.0, 2026.
- I. Spinelli. *Fundamentals of Data Science*, lecture slides, 2026.
- Vast.ai. [Vast.ai documentation](https://docs.vast.ai), 2026.

We used Claude (Anthropic) as an AI assistant for code, analysis and drafting, as permitted by the course.

---

<div align="center">

### 👥 Team Rocket

Giovanni Rullo · Stefano Lorusso · Luca De Vecchis

*Prepare for trouble… and make it double!* 🚀

</div>
