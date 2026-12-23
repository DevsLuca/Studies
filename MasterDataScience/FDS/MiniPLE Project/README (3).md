<div align="center">

# 🚀 Team Rocket
### Does changing the last 0.9B training tokens make a better language model?

![Track](https://img.shields.io/badge/MiniPLE-Track%20D%20(data)-4C72B0)
![Verdict](https://img.shields.io/badge/verdict-not%20supported-D64B45)
![Main run](https://img.shields.io/badge/main--run%20gain-0.0090%20nat-DD8452)
![Mean](https://img.shields.io/badge/3--seed%20mean%20gain-0.0111%20nat-2ea44f)
![GPU](https://img.shields.io/badge/GPU-RTX%203090-76B900?logo=nvidia&logoColor=white)
![PyTorch](https://img.shields.io/badge/PyTorch-2.8-EE4C2C?logo=pytorch&logoColor=white)

</div>

## 🎯 The challenge

The [MiniPLE challenge](https://github.com/spindro/miniple-challenge) gives every group the **same small language model** and the same hardware:

- 🧠 **146.5M parameters**, trained from random weights to predict the next token of a text.
- 🖥️ **One RTX 3090**, for exactly **2,999,910,400 tokens** (18,310 steps, about 10 hours).
- 📏 **One score**: the cross-entropy (CE) on a frozen validation set. Lower is better. The course reference model reaches **3.008244**.

We took **Track D (data)**: keep the architecture, optimizer and schedule fixed and change **exactly one data factor**. Track D borrows its objective from Tracks A–C; we used **objective A**, a lower validation CE at exactly the same token budget.

## 🏆 How we did

<div align="center">

| | Validation CE | Gain over reference |
|:---|:---:|:---:|
| 📘 Course reference | 3.008244 | – |
| 🔴 **Our main run (seed 1337)** | **2.999236** | **+0.0090** |
| 🔵 Seed 1338 | 2.995729 | +0.0125 |
| 🔵 Seed 1339 | 2.996467 | +0.0118 |
| 🟢 **Mean of 3 seeds** | **2.997144** | **+0.0111** |
| 🎯 Success threshold (fixed before training) | | ≥ 0.0100 |

</div>

> ⚖️ **Verdict: not supported.** Our main run missed the pre-registered threshold by 0.0010 nat, and we did not move the goalposts. Every seed beat the reference, so the improvement looks real, but with three seeds the 95% interval of the mean gain (0.0065–0.0157) straddles 0.01: we cannot tell whether the true effect clears it.

<p align="center">
  <img src="figures/ce_gain_by_seed.png" width="720" alt="CE gain over the reference for each seed, with the 0.01 threshold">
</p>

---

## 🧪 The idea

The reference recipe feeds the model three kinds of text, in three phases:

- 🔵 **L2**: quality-filtered web pages from Ultra-FineWeb.
- 🟢 **QA**: synthetic question-and-answer text.
- 🟠 **style**: synthetic texts rewritten in different styles.

The last phase is the **cooldown**: the learning rate falls linearly to zero, so the data seen here shapes the final weights most directly. We changed **only the cooldown mixture**, from 50/25/25 to **2/3, 1/6, 1/6**:

<p align="center">
  <img src="figures/data_mixture.png" width="720" alt="Data mixture per training phase, reference versus ours">
</p>

> 🤔 **Why this question?** The reference recipe already changes its mixture twice, so the mixture is a deliberate design choice, yet the frozen validation set contains **only web text**. Does moving the final mixture closer to the evaluation distribution help, and at what cost to the other sources?

```mermaid
flowchart LR
    A["🔵 Phase 1<br/>0 → 1.5B tokens<br/>100% L2"] --> B["🔵🟢🟠 Phase 2<br/>1.5 → 2.1B<br/>75 / 12.5 / 12.5"]
    B --> C{"❄️ Cooldown<br/>2.1 → 3.0B<br/>LR → 0"}
    C -- "reference" --> D["50 / 25 / 25"]
    C -- "ours" --> E["⭐ 2/3 / 1/6 / 1/6"]
    D --> F["📏 Frozen validation CE<br/>+ 4 benchmarks"]
    E --> F
```

### 📝 Hypothesis and criteria (fixed before training)

| | Rule |
|:---:|:---|
| 🎯 **Primary** | The new cooldown mix lowers validation CE by **at least δ = 0.01 nat** |
| 🛡️ **Guard** | No benchmark (HellaSwag, PIQA, ARC-Easy, ARC-Challenge) drops by more than **two standard errors** of the reference score |

The guard exists because the validation set is web text too: more web text could lower CE just by fitting that kind of text more closely, without the model getting better in general.

---

## ⚙️ How we built it

### 🧩 The six-batch pattern

Each training step is made of 4 micro-batches, and each micro-batch comes from one source following a fixed pattern. A 60/20/20 split does not fit the 21,972 cooldown micro-batches, so we repeat a **pattern of six**:

```
🔵 L2   🔵 L2   🔵 L2   🔵 L2   🟢 QA   🟠 style
```

That gives **exactly 2/3, 1/6 and 1/6**. A mixture change is never a one-line edit: the pattern, its safety check in `train.py` and the per-file token budgets in `prepare_data.py` all changed together, and the cooldown files were re-prepared.

<details>
<summary><b>📦 Token accounting: who read what?</b> (click to expand)</summary>

<br>

Millions of tokens. Phases 1 and 2 are identical for both models.

| Phase | Model | 🔵 L2 | 🟢 QA | 🟠 style | Share (%) |
|:---|:---:|:---:|:---:|:---:|:---:|
| 1: 0–1.5B | both | 1500.0 | 0 | 0 | 100 / 0 / 0 |
| 2: 1.5–2.1B | both | 450.0 | 75.0 | 75.0 | 75 / 12.5 / 12.5 |
| 3: 2.1–3.0B | reference | 450.0 | 225.0 | 225.0 | 50 / 25 / 25 |
| 3: 2.1–3.0B | **ours** | **600.0** | **150.0** | **150.0** | **66.7 / 16.7 / 16.7** |
| **Total** | reference | 2399.9 | 300.0 | 300.0 | 80 / 10 / 10 |
| **Total** | **ours** | **2549.9** | **225.0** | **225.0** | **85 / 7.5 / 7.5** |

The trainer refuses to start if a file is too short, so **every token was seen exactly once**: nothing was repeated or rewound. Our model also read about 150M web tokens the reference never saw.

</details>

---

## 🔬 How we kept ourselves honest

- 🎯 **Rules first, results second.** The 0.01 threshold and the guard were fixed before any training run and never changed, even when the main run missed by 0.001.
- 🧬 **One factor only.** The phase-1 data, tokenizer and validation file are **byte-identical** to the reference (SHA256 checked), so both models read the same data for the first 12,817 steps.
- 🧾 **Same code, same GPU.** Release `v1.1.0`, whose training code is identical to the code that produced the reference, on an RTX 3090 like the reference.
- 📏 **Calibrated ruler.** Re-evaluating the reference checkpoint on our machine gave **3.008244**, exactly the published value.
- 🎲 **More than one seed.** Seeds 1337, 1338 and 1339, reported with standard deviation, standard error and a 95% *t*-interval.

<details>
<summary><b>🛡️ Benchmarks: did anything break?</b> (click to expand)</summary>

<br>

Accuracy in %. Reference scores, then each run's difference in points. "Allowed" is the largest drop the guard accepts.

| | HellaSwag | PIQA | ARC-Easy | ARC-Challenge |
|:---|:---:|:---:|:---:|:---:|
| 📘 Reference | 32.60 | 64.85 | 54.63 | 26.37 |
| Seed 1337 | +0.46 | −0.16 | −0.29 | +0.26 |
| Seed 1338 | +0.55 | −0.32 | −0.17 | +0.25 |
| Seed 1339 | +0.36 | −1.19 | −1.31 | +0.42 |
| **Mean** | **+0.46** | **−0.56** | **−0.59** | **+0.31** |
| 🛡️ Allowed | −0.94 | −2.23 | −2.04 | −2.58 |

All differences are well inside the allowed range ✅. All runs share one reference, so we don't read these small differences as an effect.

</details>

---

## 🔁 Reproduce it

```bash
# 1. Official repo at the release we used
git clone https://github.com/spindro/miniple-challenge.git
cd miniple-challenge && git checkout v1.1.0

# 2. Apply our cooldown patch and rebuild the cooldown data files
bash rebuild_candidate.sh

# 3. Check that the shared files match the reference
#    (stage1_l2.bin, tokenizer.json, val_l2.bin vs baselines/3b/data.sha256)
python train.py --data-dir data/candidate_3b --validate-data-only

# 4. Train (~10 h on one RTX 3090); repeat with seeds 1338 and 1339
GPU_ID=0 DATA_DIR=data/candidate_3b OUT_DIR=runs/track_d_s1337 bash scripts/train.sh

# 5. Official evaluation: frozen CE (batch 20, BF16) + full benchmarks + verdict
bash eval_candidate.sh
```

> ☁️ We rented the GPUs on [Vast.ai](https://docs.vast.ai) (about 2.3 $ per 10-hour run) and prepared the data on Google Colab.

## 📁 What's inside

```
.
├── rebuild_candidate.sh   🧩 applies the cooldown patch and rebuilds the cooldown files
├── eval_candidate.sh      📏 frozen CE, full benchmarks and the pre-registered verdict
├── results/               📊 metrics.jsonl, validation.json, evaluation.json per seed
├── figures/               🖼️ figures used in this README
├── report/                📄 two-page report (LaTeX sources + PDF)
└── README.md
```

## 🚧 What we couldn't settle

- 🎭 **Better, or just more web-like?** We never measured loss on held-out QA and style text, so we can't separate a general improvement from a closer fit to the web-text validation set.
- 🎲 **One reference run.** The reference's own seed-to-seed variation is unknown, so the real uncertainty of our gain is larger than reported.
- 📉 **Three seeds.** Enough to show the gain is consistent, not enough to place it above or below 0.01.
- 🧪 **Development set only.** All results use the public validation set; no separate test set was available.

### 🔭 Next steps

- 🍰 The last ~1M tokens of the reference QA and style files were read by **neither** model: a free held-out set for per-source loss.
- 🔁 Reference runs with seeds 1338 and 1339 would give a properly matched control.

---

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
