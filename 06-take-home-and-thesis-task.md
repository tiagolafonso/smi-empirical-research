# 6. Take-home messages and a task for your thesis

[← Replicability and version control](05-replicability-and-version-control.md) · [Contents](README.md) · [References →](references.md)

## Five things to remember

1. **Name the task** — describe, predict or explain — before choosing the method.
2. **Every stage hides choices:** write them down before you see the results.
3. **Test the square, plot the interaction,** justify per capita or logs.
4. **Ask who is missing from your sample** and what your variables really measure.
5. **Show the robustness, not only the best column** — and keep the code under Git.

## Apply it to your own thesis — on one page

| | Task | What to write |
| --- | --- | --- |
| 1 | One sentence | Is your main question descriptive, predictive or causal? |
| 2 | A sample-flow table | From the target population to the estimation sample, with *N* at every step |
| 3 | Your forking paths | The list of decisions, marking the specification you commit to now |
| 4 | One figure | A figure that could replace your main regression table |

Bring it to your next supervision meeting: it is the cheapest robustness check you will ever do.

**Bonus:** put the code of one chapter in a Git repository and share it with your supervisor.

## Checklist: before you show a result

**Specification**

- [ ] I said whether the question is descriptive, predictive or causal, and the conclusions use matching language.
- [ ] I tested the square of the main continuous variables; if there is a U, I checked both ends and the turning point.
- [ ] With interactions, I included the constitutive terms and plotted the marginal effect across the moderator.
- [ ] I justified per capita or logs and, if there are zeros, considered PPML.
- [ ] I used robust specification tests and did not treat them as oracles.

**Sample**

- [ ] I have a sample-flow table with *N* at every step.
- [ ] I know who is not in the sample and why, and whether that depends on *x* or on *y*.
- [ ] I ran leave-one-out by unit and by period, and named any influential unit.
- [ ] With few clusters, I reported the wild cluster bootstrap.

**Presentation**

- [ ] The main result is in a figure (coefficient plot or marginal effect), with intervals.
- [ ] The magnitude is translated into words and economic units.
- [ ] I showed the alternative specifications (specification curve or robustness table), not only the best one.
- [ ] Every table and figure has a note with the estimator, the standard errors and the source (code and access date).
- [ ] The panel descriptives show overall, between and within variation, with *N*, *n* and *T*.
- [ ] No truncated bars, dual axes, excess decimals or confusion between % and percentage points.

**Replicability**

- [ ] One master script reproduces everything from the raw data.
- [ ] The README gives the data, software versions, run time and which code makes each table.
- [ ] Seeds are set; versions are recorded (`renv`, `version` in Stata).
- [ ] The code is in Git, with a tag on the submitted version.

## Frequently asked questions

**How many clusters do I need for clustered standard errors?**
There is no magic number, but with fewer than about 30–50 clusters, conventional clustered standard errors tend to be too small. In a panel of 30 countries, also report the wild cluster bootstrap (Cameron, Gelbach & Miller, 2008; `boottest` in Stata). If both agree, good; if not, trust the bootstrap.

**The Hausman test did not reject. Can I use random effects?**
Not rejecting is not accepting: with short *T* the test has little power. Use the robust Mundlak version ([page 2](02-stages-of-empirical-research.md#a-robust-alternative-to-the-hausman-test)). In country panels, country effects are almost always correlated with the regressors, and fixed effects are the more defensible starting point.

**Per capita or logs?**
It depends on the question, but per capita imposes a restriction — a unit elasticity with respect to population — that you can test by adding $\ln N$ ([page 3](03-data-collection.md#per-capita-or-logarithm)). With logs, watch out for zeros (Chen & Roth, 2024): use PPML.

**Leave-one-out shows that one country changes everything. Should I drop it?**
Not silently. Report the plot, find out why (an error in the data, a shock of its own, a different structure) and show the results with and without it. Sometimes the heterogeneity is the most interesting result.

**My data come from the IEA and I cannot share them. What goes in the replication package?**
All the code, exact instructions to obtain the data (table, edition, extraction date, variables) and, if possible, a simulated file with the same structure so that the code runs. The README says this in its data-availability section.

**I work alone. Do I really need Git?**
Yes: it is the history of the project, the way to know which code produced the submitted results (a tag), and a backup. Learning the ten commands of [page 5](05-replicability-and-version-control.md#ten-commands) costs little.

**Table or coefficient plot in the paper?**
Both: the plot in the text, so that the reader sees the result, and the full table in the appendix, because referees and economics journals expect the numbers.

**Does a pre-analysis plan make sense with secondary data?**
Yes, even if it is weaker than in a randomised trial: write the specifications down before running the models and keep that plan with a date (a commit in Git, or on OSF). It disciplines the forking paths. The specification curve covers what was not foreseen.

**Can I use a language model to collect data or write code?**
It can be very useful (Korinek, 2023), as long as you check the output, record the model version and the prompts, validate a sample by hand and do not upload confidential data to external services. You remain responsible for every number.

**My variable of interest barely varies within countries. What can I do?**
That is what the between/within decomposition shows ([page 4](04-presenting-results.md#describing-a-panel-overall-between-and-within)). With fixed effects, the coefficient will be imprecise. Options: accept it and report it; use correlated random effects (Mundlak), which use the between variation while allowing for correlation with the country effects; or change the question to one the data can answer.

---

[← Replicability and version control](05-replicability-and-version-control.md) · [Contents](README.md) · [References →](references.md)
