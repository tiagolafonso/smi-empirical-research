# Empirical research: from data to results

**Seminar on Research Methodologies** · PhD programme (3rd cycle) · UE-UBI, Universidade da Beira Interior · 2026/27

[Tiago L. Afonso](https://github.com/tiagolafonso) · ORCID [0000-0002-6120-0634](https://orcid.org/0000-0002-6120-0634) · tiago.afonso@ubi.pt

> Every stage of an empirical project involves choices. Most of them never reach the paper.
> This session is about those choices.

## Summary

1. Types of empirical research: qualitative and quantitative
2. Stages of empirical research
3. Data collection
4. Presenting results

## Why this matters: same data, same question, different answers

| Study | Set-up | What happened |
| --- | --- | --- |
| Silberzahn et al. (2018) | 29 teams, one data set: do referees give more red cards to players with darker skin? | Odds ratios from 0.89 to 2.93; 20 teams found a significant effect, 9 did not |
| Huntington-Klein et al. (2021) | Seven replicators re-ran each of two published studies in applied microeconomics | No two reported the same sample size; estimates varied 3–4 times more than the reported standard errors |
| Breznau et al. (2022) | 73 teams, one hypothesis: does immigration lower public support for social policy? | Results from strongly negative to strongly positive; over 95% of the variation was left unexplained by the coded choices |

The estimator is the obvious part. The hard part is everything around it.

## Contents

| | Page | What you will find |
| --- | --- | --- |
| 1 | [Types of empirical research](01-types-of-empirical-research.md) | Qualitative and quantitative research; describe, predict or explain; research designs |
| 2 | [Stages of empirical research](02-stages-of-empirical-research.md) | Six stages; the garden of forking paths; squares, interactions and specification tests |
| 3 | [Data collection](03-data-collection.md) | Who is not in your sample; what your variables measure; per capita or logs; new sources of data |
| 4 | [Presenting results](04-presenting-results.md) | p-hacking; specification curves; leave-one-out; coefficient plots; sources; panel statistics; writing and talks |
| 5 | [Replicability and version control](05-replicability-and-version-control.md) | Replication packages; Git and GitHub; versions of your code and of your software |
| 6 | [Take-home messages and a task for your thesis](06-take-home-and-thesis-task.md) | Five things to remember; a one-page task; a checklist; frequently asked questions |
| | [References](references.md) | Everything cited on these pages |

## Worked examples in R

Every figure on these pages comes from [`code/examples.R`](code/examples.R). The data are simulated, so the script runs without downloading anything, and because we know the true values we can see which choices move an estimate towards the truth and which move it away.

1. Get a copy of this repository: the green **Code** button → **Download ZIP**, or, with Git,

   ```bash
   git clone https://github.com/tiagolafonso/smi-empirical-research.git
   ```

2. Open `smi-empirical-research.Rproj` in RStudio, so that the working directory is the repository root.
3. Install the packages once:

   ```r
   install.packages(c("fixest", "ggplot2", "dplyr", "tidyr", "marginaleffects",
                      "modelsummary", "sandwich", "patchwork"))
   ```

4. Run `code/examples.R` section by section. Run section 0 first. Sections 1–4 then run on their own; sections 5a–8 need the simulated panel from section 5, and sections 6b–8 also need the models from section 6. Figures are written to `figures/`.

Tested with R 4.5.3, fixest 0.14.2, marginaleffects 1.0.0 and modelsummary 2.6.0. With other versions, small numerical differences are possible — which is itself one of the points of [page 5](05-replicability-and-version-control.md#versions-of-the-software-same-code-different-answer).

## Repository structure

```text
smi-empirical-research/
├─ README.md                                 this page
├─ 01-types-of-empirical-research.md
├─ 02-stages-of-empirical-research.md
├─ 03-data-collection.md
├─ 04-presenting-results.md
├─ 05-replicability-and-version-control.md
├─ 06-take-home-and-thesis-task.md
├─ references.md
├─ code/
│   └─ examples.R                            all worked examples
├─ figures/                                  produced by code/examples.R
├─ smi-empirical-research.Rproj
└─ CITATION.cff
```

## Citing these materials

GitHub shows a **Cite this repository** button, built from [`CITATION.cff`](CITATION.cff).
