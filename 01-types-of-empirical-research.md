# 1. Types of empirical research

[← Contents](README.md) · [Next: Stages of empirical research →](02-stages-of-empirical-research.md)

## Qualitative and quantitative research

| | Qualitative | Quantitative |
| --- | --- | --- |
| Typical question | How? Why? What does it mean? | How much? How many? What is the effect? |
| Data | Words, observations, documents | Numbers, measurements, records |
| Sample | Small and purposive | Large, ideally random |
| Analysis | Coding, themes, case comparison | Statistics and econometrics |
| Output | Mechanisms, concepts, new hypotheses | Estimates, tests, forecasts |
| Methods | Case study, observation, interviews, focus groups, text analysis | Experimental, correlational, longitudinal, cross-sectional, causal-comparative |

**Mixed methods.** Qualitative work can discover the mechanism and quantitative work measure it — or the reverse: interviews with firms or policymakers to explain an estimate that makes no sense. Many economics theses are quantitative with a qualitative component that helps choose the variables and interpret the results.

## Before choosing a method, name the task

The most useful distinction for a thesis is not qualitative versus quantitative, but what the analysis is for.

| | Describe | Predict | Explain |
| --- | --- | --- | --- |
| Question | What happened, how much, for whom? | What will *y* be for a new case? | What happens to *y* if *x* changes? |
| Target | Means, distributions, maps, indices | $\hat{y}$, judged out of sample | $\beta$ |
| Tools | Descriptive statistics, decompositions, maps, indices | Forecasting, machine learning | Experiments, IV, DiD, RDD, panel fixed effects |
| Main threat | Measurement and representativeness | Overfitting | Confounding, reverse causality, selection |

A high $R^2$ does not make $\beta$ causal, and a significant $\beta$ does not make a good forecast (Mullainathan & Spiess, 2017). Machine learning is excellent at $\hat{y}$; on its own it does not give interpretable coefficients.

## Research designs: what each step buys you

Each step up trades assumptions about the model for assumptions about the design — and none is free (Angrist & Pischke, 2010).

| Step | Design | What it buys | What it assumes |
| --- | --- | --- | --- |
| 1 | Cross-section correlation | Controls for what you observe | Nothing important is unobserved |
| 2 | Panel with fixed effects | Removes time-invariant unobservables | No time-varying confounders |
| 3 | Natural experiments: DiD, IV, RDD | Exploits as-good-as-random variation | DiD: parallel trends · IV: relevance and exclusion · RDD: no manipulation at the cut-off |
| 4 | Randomised experiment | Randomisation by design | Compliance, low attrition, external validity |

In energy economics and macroeconomics we are often on step 2, with country panels. That is not a problem, as long as the language of the conclusions matches the step: *is associated with*, not *causes*.

## Your turn

Classify the main question of your thesis: descriptive, predictive or causal? Then ask which step of the ladder your design is on, and whether the verbs in your abstract match it.

---

[← Contents](README.md) · [Next: Stages of empirical research →](02-stages-of-empirical-research.md)
