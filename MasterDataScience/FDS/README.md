<div align="center">

# 🚀 Team Rocket · Fundamentals of Data Science 2026

🎓 **Two projects, one approach: state the rule first, then let the data decide.** 📏

Giovanni Rullo · Stefano Lorusso · Luca De Vecchis

</div>

📚 This folder collects our two projects for the *Fundamentals of Data Science* course (2026). Each project has its own folder with a detailed README, the code and the figures. The two final reports are also here at the top level.

<div align="center">

| | ⚔️ [Pokémon Battles Prediction](FDS%20Prediction%20Challenge%202026/) | 🧠 [MiniPLE Challenge, Track D](MiniPLE%20Project/) |
|:---|:---|:---|
| ❓ **Question** | Who wins a Pokémon battle, after only 30 turns? | Does more web text at the end of training make a better language model? |
| 🗂️ **Data** | 10,000 real Gen 2 OU battles from Pokémon Showdown | 3B tokens of web and synthetic text (Ultra-FineWeb) |
| 🛠️ **Method** | Feature engineering + LightGBM / logistic regression blend | One change to the training data mixture of a 146.5M-parameter model |
| 📏 **Metric** | Accuracy (cross-validation and Kaggle leaderboard) | Validation cross-entropy at a fixed token budget |
| 🏆 **Result** | 🥇 **69.3%** CV, **68.28%** leaderboard, **top 10** | ⚖️ **+0.0090 nat** main run, **+0.0111** mean of 3 seeds: below our 0.01 threshold |
| 📄 **Report** | [PDF](2026FDS_Prediction_TeamRocket_Final_Report.pdf) | [PDF](2026FDS_MiniPLE_TeamRocket_TrackD_Final_Report.pdf) · [slides](MiniPLE%20Project/2026TrackD_TeamRocket.pdf) |

</div>

---

## ⚔️ Project 1: Pokémon Battles Prediction

![Kaggle](https://img.shields.io/badge/Kaggle-Top%2010-20BEFF?logo=kaggle&logoColor=white)
![Leaderboard](https://img.shields.io/badge/Leaderboard-68.28%25-2ea44f)
![CV](https://img.shields.io/badge/CV%20accuracy-69.3%25-4C72B0)
![LightGBM](https://img.shields.io/badge/LightGBM-%2B%20LogReg-DD8452)

🎮 The *FDS Pokémon Battles Prediction 2026* Kaggle competition gave us real human-vs-human battles: 🧢 Player 1's full team, 👀 Player 2's lead and 📜 the first 30 turns. The task was to predict whether Player 1 wins, using classical machine learning only.

- 🛠️ **What we built:** about 250 numeric and 1,700 sparse features per battle, fed to a 70/30 blend of LightGBM and a strongly regularised logistic regression.
- 🕵️ **Two findings that shaped the model:** Player 2's faints are often missing from the battle log, and players reuse their teams, so a team's past win rate works as a "player fingerprint" (computed out-of-fold to avoid leakage).
- 🔬 **How we validated:** every idea was tested on the same 10 cross-validation splits, with log-loss as the guide, and the final pipeline was re-measured on fresh splits.

➡️ **Details:** [FDS Prediction Challenge 2026/README.md](FDS%20Prediction%20Challenge%202026/README.md)

## 🧠 Project 2: MiniPLE Challenge, Track D

![Track](https://img.shields.io/badge/MiniPLE-Track%20D%20(data)-4C72B0)
![Verdict](https://img.shields.io/badge/hypothesis-not%20supported-D64B45)
![Mean](https://img.shields.io/badge/3--seed%20mean%20gain-0.0111%20nat-2ea44f)
![GPU](https://img.shields.io/badge/GPU-RTX%203090-76B900?logo=nvidia&logoColor=white)

🖥️ The [MiniPLE challenge](https://github.com/spindro/miniple-challenge) gives every group the same 146.5M-parameter language model, trained from scratch on one RTX 3090 for 3 billion tokens. In Track D, only the training data may change.

- 🔧 **What we changed:** the data mixture of the final training phase (the cooldown), from 🔵 50% web / 🟢 25% QA / 🟠 25% style to 2/3, 1/6, 1/6. Everything else stayed identical and was checked by file checksums.
- 📊 **What we found:** all three seeds beat the course reference, but the main run's gain (0.0090 nat) missed the 0.01 threshold we set before training, so the hypothesis is **not supported**. With three seeds we cannot tell whether the true gain is above 0.01.
- 🛡️ **What we checked:** the four benchmarks stayed within their limits, and the reference model re-evaluated on our machine gave exactly the published score.

➡️ **Details:** [MiniPLE Project/README.md](MiniPLE%20Project/README.md)

---

## 🔬 What the two projects have in common

- 🎯 **Rules before results.** Success criteria and validation schemes were fixed before looking at the final numbers, and kept even when they went against us.
- 🎲 **Uncertainty is reported, not hidden.** Both projects compare their differences with the noise of the measurement (test-set standard error, seed-to-seed spread).
- 🔒 **Leakage is the first thing we look for.** Duplicate battles and label-based features in Project 1; identical early training data and verified checksums in Project 2.

## 📁 What's inside

```
FDS/
├── FDS Prediction Challenge 2026/                       ⚔️ Project 1: Pokémon battles
│   ├── challenge report/                                📄 report sources
│   ├── figures/                                         🖼️ figures used in its README
│   ├── 2026fds-team-rocket-final-model.ipynb            🧪 full pipeline: EDA, features, experiments, submission
│   └── README.md                                        📘 detailed project README
├── MiniPLE Project/                                     🧠 Project 2: MiniPLE Track D
│   ├── patch/                                           🧩 the only change to the course code
│   ├── scripts/                                         ⚙️ data check, evaluation and replicate scripts
│   ├── colab/                                           ☁️ notebooks that built the training data
│   ├── figures/                                         🖼️ figures used in its README
│   ├── 2026TrackD_TeamRocket.pdf                        🎤 presentation slides
│   └── README.md                                        📘 detailed project README
├── 2026FDS_Prediction_TeamRocket_Final_Report.pdf       📄 final report, Project 1
├── 2026FDS_MiniPLE_TeamRocket_TrackD_Final_Report.pdf   📄 final report, Project 2
└── README.md                                            👋 this file
```

---

<div align="center">

### 👥 Team Rocket

Giovanni Rullo · Stefano Lorusso · Luca De Vecchis

*Prepare for trouble… and make it double!* 🚀

</div>
