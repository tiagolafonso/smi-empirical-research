# 4. Presenting results

[← Data collection](03-data-collection.md) · [Contents](README.md) · [Next: Replicability and version control →](05-replicability-and-version-control.md)

The sequence of this page: (1) the problem, p-hacking; (2) showing that a result does not hang on one choice (the specification curve) or on one part of the sample (leave-one-out, jackknife, bootstrap); (3) showing the result itself — coefficient plots, diagrams, tables, sources, panel statistics; (4) writing and talking about it. [Page 5](05-replicability-and-version-control.md) makes it all replicable.

**The running example.** All examples on this page use one simulated panel (section 5 of `code/examples.R`): 30 countries, 2000–2022, unbalanced, N = 659. Energy intensity (`ln_ei`) depends on the energy price (`ln_price`), income (`ln_income`), the renewables share (`renew`), the industry share (`industry`) and heating degree days (`hdd`). Because the data are simulated, we know the right answer: **the true price elasticity is −0.40**.

## p-hacking: when results are chosen, not found

The signature of p-hacking is a distribution of published test statistics with a valley just below $z = 1.96$ and a bump just above it. It rarely needs bad faith: adding or dropping controls until $p < 0.05$, trimming "outliers" or moving the sample period is enough.

- Brodeur et al. (2016), with about 50,000 tests published in the *AER*, *JPE* and *QJE* between 2005 and 2011, estimate that 10% to 20% of the tests with p-values between 0.05 and 0.20 were pushed into significance.
- Brodeur, Cook and Heyes (2020), with more than 21,000 tests in 25 journals, find the problem is worst with IV, then DiD, and smaller with RCTs and RDD.

### Five antidotes

1. **Pre-specify.** Write the main specification down before seeing the results: a pre-analysis plan, the AEA RCT Registry for experiments, OSF for other designs. With secondary data, a dated document — or a dated commit in Git — still helps.
2. **Show the multiverse.** Report every defensible specification, not one "preferred" column: the specification curve, below.
3. **Correct for many tests.** Bonferroni–Holm or Romano–Wolf when you test many outcomes or subgroups.
4. **Report magnitudes, not stars.** Effect sizes with confidence intervals. A p-value is not the probability that the hypothesis is true (Wasserstein & Lazar, 2016).
5. **Make it reproducible.** Share code and data in a replication package ([page 5](05-replicability-and-version-control.md)).

Robustness is not a table you add at the end. It is a question you ask before you see the result.

## Show the whole garden: the specification curve

Instead of the best column, show every defensible specification, sorted by the estimate, with the choices behind each one underneath (Simonsohn, Simmons & Nelson, 2020). Section 8 of the script crosses four yes/no choices — long control set, drop 2008–09, trim the top and bottom 1%, year fixed effects — giving $2^4 = 16$ specifications:

```r
choices <- expand_grid(long_controls = c(FALSE, TRUE), drop_crisis = c(FALSE, TRUE),
                       trim = c(FALSE, TRUE), year_fe = c(FALSE, TRUE))
run_spec <- function(long_controls, drop_crisis, trim, year_fe) {
  df <- panel
  if (drop_crisis) df <- filter(df, !year %in% c(2008, 2009))
  if (trim) df <- filter(df, between(ln_ei, quantile(ln_ei, 0.01), quantile(ln_ei, 0.99)))
  rhs <- if (long_controls) "ln_price + ln_income + renew + industry + I(hdd/1000)" else "ln_price + ln_income"
  fe  <- if (year_fe) "country + year" else "country"
  ct  <- coeftable(feols(as.formula(paste("ln_ei ~", rhs, "|", fe)), data = df, cluster = ~country))
  tibble(est = ct["ln_price", 1], se = ct["ln_price", 2])
}
```

![Specification curve: 16 estimates of the price elasticity, sorted, with the choices behind each](figures/08_specification_curve.png)

All 16 estimates are negative and significant, between −0.55 and −0.38: the sign is robust. The size depends mostly on one choice. Without year fixed effects the estimates average −0.51; with them, −0.39. Since the truth is −0.40, the reading is clear: there is a trend common to all countries (prices rise and energy intensity falls over time) that, without year effects, is attributed to the price. A specification curve does not only show robustness; it shows *which* choice moves the result, and forces you to justify it. In R, the `specr` package automates the grid.

## Is one country, or one year, driving the result?

Re-estimate the main model dropping one country at a time, then one year at a time, and plot every estimate against the full-sample confidence interval (section 7):

```r
full <- coeftable(m3)["ln_price", ]
loo_country <- bind_rows(lapply(unique(panel$country), function(c) {
  ct <- coeftable(feols(f3, data = filter(panel, country != c), cluster = ~country))
  tibble(dropped = c, est = ct["ln_price", 1], se = ct["ln_price", 2])
}))
loo_year <- bind_rows(lapply(sort(unique(panel$year)), function(y) {
  ct <- coeftable(feols(f3, data = filter(panel, year != y), cluster = ~country))
  tibble(dropped = as.character(y), est = ct["ln_price", 1], se = ct["ln_price", 2])
}))
range(loo_country$est); range(loo_year$est)
```

```text
Full sample (two-way FE): -0.399 (clustered s.e. 0.0236)
[1] -0.4099116 -0.3873878      drop one country
[1] -0.4159792 -0.3878097      drop one year
```

![Leave-one-out estimates by country and by year against the full-sample 95% confidence interval](figures/07_leave_one_out.png)

Here the result is stable: no country and no year moves the estimate outside the full-sample interval. If one did, you would not drop it silently. Report the plot, name the influential unit, find out why it differs (an error in the data? a shock of its own? a different structure?) and show the results with and without it.

### Jackknife and bootstrap standard errors

The same loop gives the jackknife standard error by country. The cluster bootstrap resamples whole countries — never single observations, which would destroy the correlation within each country:

```r
G <- nrow(loo_country)
se_jack <- sqrt((G - 1) / G * sum((loo_country$est - mean(loo_country$est))^2))
m3_lm <- lm(ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) + factor(country) + factor(year), data = panel)
set.seed(2026)
se_boot <- sqrt(diag(vcovBS(m3_lm, cluster = ~country, R = 199)))["ln_price"]
```

```text
clustered s.e.   0.0236
jackknife s.e.   0.0241
bootstrap s.e.   0.0265   (199 resamples of countries)
```

The three agree, which is reassuring. With few clusters (fewer than about 30–50, common in country panels), conventional clustered standard errors tend to be too small; use the wild cluster bootstrap (Cameron, Gelbach & Miller, 2008) — in Stata, `boottest` (Roodman et al., 2019).

### A toolkit to test how much the sample matters

| Method | What it checks | How to report it |
| --- | --- | --- |
| Leave one unit out (jackknife by country or firm) | Is one unit driving the result? | Plot of the *n* estimates against the full-sample CI |
| Leave one period out | Is one year or shock driving it (2008–09, 2020)? | Same plot by year, or drop crisis years |
| Jackknife and bootstrap s.e. | Is inference reliable with few clusters or serial correlation? | Cluster or block bootstrap; wild cluster bootstrap with few clusters |
| Outliers and influence | Do extreme observations drive it? | Winsorise or trim at 1%/99%; Cook's distance, DFBETA |
| Balanced panel | Do entry and exit (attrition) matter? | Re-estimate on units observed every year |
| Subsamples and weights | Is the effect specific to a group, or to how units are weighted? | EU vs non-EU, before/after; population weights |
| Placebo | Would we "find" an effect where there should be none? | Fake treatment dates or unrelated outcomes |

Stata: `jackknife`, `bootstrap`, `boottest`, `winsor2` · R: `sandwich::vcovBS`, `fixest`, a loop over units. Put one summary figure or table in the text and the rest in an appendix, on the same scale as the main result.

## A coefficient plot beats a wall of stars

Three models of the same panel (section 6): pooled OLS, country fixed effects, and country and year fixed effects, with standard errors clustered by country.

```r
f1 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000)
f2 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) | country
f3 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) | country + year
m1 <- feols(f1, data = panel, cluster = ~country)   # pooled OLS
m2 <- feols(f2, data = panel, cluster = ~country)   # country fixed effects
m3 <- feols(f3, data = panel, cluster = ~country)   # country and year fixed effects
etable(m1, m2, m3, digits = 2)                     # classic table
```

```text
                              m1               m2               m3
Dependent Var.:            ln_ei            ln_ei            ln_ei

Constant            -4.2** (1.4)
ln_price          -0.19** (0.06)  -0.49*** (0.02)  -0.40*** (0.02)
ln_income          0.38** (0.13)  -0.59*** (0.05)    0.26** (0.08)
renew           -0.02*** (0.003) -0.01*** (0.002) -0.004** (0.001)
industry          -0.01* (0.006) 0.009*** (0.002) 0.009*** (0.001)
I(hdd/1000)       0.92*** (0.08)   0.16*** (0.01)   0.15*** (0.01)
Fixed-Effects:  ---------------- ---------------- ----------------
country                       No              Yes              Yes
year                          No               No              Yes
_______________ ________________ ________________ ________________
S.E.: Clustered      by: country      by: country      by: country
Observations                 659              659              659
R2                       0.53315          0.94826          0.96090
Within R2                     --          0.82008          0.41538
---
Signif. codes: 0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

![The same three models as a coefficient plot with 95% confidence intervals](figures/06_coefplot.png)

In the table the eye goes to the stars, and almost everything has stars. In the plot you see at once what matters:

- the price elasticity moves from −0.19 (pooled) to −0.49 (country effects) and −0.40 (country and year effects — the true value);
- the income coefficient changes sign from model to model (0.38, −0.59, 0.26): it is not a robust result, however many stars it has;
- pooled OLS is far off for heating degree days, because it mixes differences between countries with changes over time.

**Watch the scales.** All coefficients in a coefficient plot share one axis. If the variables are in very different units, small coefficients stick to zero (the renewables and industry shares in the figure). Standardise them (the effect of one standard deviation), use separate panels, or plot only the coefficient of interest across specifications.

**Watch the stars.** `etable` marks `***` at 0.001 and `*` at 0.05; economics tables usually use 0.01 and 0.1. Whatever you use, say it in the note. `modelsummary` lets you set them, together with a source note:

```r
notes_src <- "Source: simulated data. In a real paper: Eurostat (nrg_pc_204, accessed 12 Dec 2026); IEA World Energy Balances (2025 edition)."
modelsummary(list("Pooled OLS" = m1, "Country FE" = m2, "Two-way FE" = m3),
             stars = c("*" = .1, "**" = .05, "***" = .01), gof_map = c("nobs", "r.squared"),
             notes = notes_src, output = "markdown")
```

Shortcut for the plot: `modelplot(list(m1, m2, m3)) + geom_vline(xintercept = 0)`. For Word, use `output = "table.docx"`. In Stata: `esttab` (estout) for the table and `coefplot` (Jann, 2014) for the plot.

Journals in economics still expect tables, so a good default is the coefficient plot in the text and the full table in the appendix.

## What every regression table should tell the reader

- **Dependent variable** and its units
- **Observations** and number of clusters
- **Fixed effects and controls** as Yes/No rows
- **Standard errors:** type and cluster level
- **Mean of *y*,** so magnitudes can be read
- **Economic size:** a one-standard-deviation effect or an elasticity
- **Diagnostics,** e.g. the first-stage *F* for IV
- **The same sample across columns** — or say why not

Tools — R: `modelsummary`, `fixest::etable`, `marginaleffects` · Stata: `etable`, `esttab`, `margins`, `coefplot`.

## Diagrams instead of paragraphs

**The design at a glance.** One diagram at the start of the methods section, or on a conference slide:

```mermaid
flowchart LR
    D["Data<br/>IEA · Eurostat · World Bank WDI"] --> S["Sample<br/>30 OECD countries, 2000–2022"]
    S --> M["Model<br/>log–log, two-way FE"]
    M --> R["Robustness<br/>leave-one-out, PPML, balanced panel"]
    R --> E["Results<br/>elasticities and marginal effects"]
```

**A causal diagram (DAG).** For example, the digital economy and energy intensity:

```mermaid
flowchart LR
    Z["Income (z)<br/>confounder"] --> X["Digital economy (x)"]
    Z --> Y["Energy intensity (y)"]
    X --> Y
    X --> M["Industry structure (m)<br/>mediator"]
    M --> Y
```

- **Confounder *z*** affects both *x* and *y*: control for it.
- **Mediator *m*** is part of the effect of *x*: controlling for it removes that part — the "bad control" of [page 3](03-data-collection.md#what-you-measure-is-not-always-what-you-mean).

One diagram replaces a page of "methodology" text, and shows the referee why each control is there. Tools: [dagitty](https://dagitty.net) (also in R) and `ggdag`, or simply PowerPoint or draw.io. To go further: Huntington-Klein (2022), the chapters on causal diagrams.

**A sample-flow diagram** — from the target population to the estimation sample, with *N* and the reason for each exclusion — is just as useful (see [page 3](03-data-collection.md#who-is-not-in-your-sample)).

## Say exactly where every number comes from

"Source: Eurostat" is not enough: Eurostat has thousands of tables, and energy and national-accounts data are revised every year. Sources appear in three places.

**1. A table of variables,** in the data section or the appendix. For example (illustrative — check codes and definitions at the source before using them):

| Variable | Definition | Unit | Source and code | Years |
| --- | --- | --- | --- | --- |
| Energy intensity | Total energy supply / GDP | MJ per $ (PPP) | IEA, World Energy Balances | 2000–2022 |
| GDP per capita | GDP / population | constant int. $ (PPP) | World Bank WDI, NY.GDP.PCAP.PP.KD | 2000–2022 |
| Electricity price | Households, all taxes, 2,500–4,999 kWh/year | EUR per kWh | Eurostat, nrg_pc_204 | 2007–2022 |
| Renewables share | Share in gross final energy consumption | % | Eurostat, nrg_ind_ren | 2004–2022 |

**2. A note under every table and figure,** with the estimator, the type of standard errors and the source, with its edition or access date:

> *Notes:* Two-way fixed effects; standard errors clustered by country in parentheses. *Source:* Eurostat (nrg_pc_204, accessed 12 Dec 2026); IEA World Energy Balances (2025 edition); author's calculations.

**3. The reference list,** where data sets are cited like any other source: producer, year, title, code, edition or access date, URL, and DOI if there is one.

Also:

- say what you did to the data: deflated, per capita, logs, interpolated;
- respect the licence and terms of use. IEA data, for instance, usually cannot be redistributed in a replication package; give exact instructions to obtain them instead.

## Describing a panel: overall, between and within

In a panel, the variation of each variable splits into variation **between** units and variation **within** each unit over time. Country fixed effects use only the within part, so looking at both before estimating tells you what fixed effects can do. Section 5a of the script reproduces Stata's `xtsum`:

```r
xtsum <- function(df, var, id = "country") {
  v <- df[[var]]; g <- df[[id]]; m <- mean(v)
  means <- tapply(v, g, mean)
  within <- v - means[g] + m                       # Stata convention
  # ... (full function in code/examples.R)
}
bind_rows(xtsum(panel, "ln_ei"), xtsum(panel, "renew"), xtsum(panel, "ln_price"))
```

```text
  variable part     mean    sd   min   max obs
1 ln_ei    overall  1.78  0.29  1.01  2.64 N = 659
2 ln_ei    between NA     0.24  1.39  2.33 n = 30
3 ln_ei    within  NA     0.15  1.37  2.17 T-bar = 22.0
4 renew    overall 24.5   7.64  1    43.6  N = 659
5 renew    between NA     6.94  8.54 36.6  n = 30
6 renew    within  NA     3.43 16.5  32.6  T-bar = 22.0
7 ln_price overall -1.68  0.17 -2.31 -1.21 N = 659
8 ln_price between NA     0.1  -1.87 -1.44 n = 30
9 ln_price within  NA     0.14 -2.17 -1.26 T-bar = 22.0
```

![Panel coverage: which country is observed in which year](figures/05_coverage.png)

*Coverage of the first 15 countries. A run of missing cells at the start of a row is a late entrant (C08 enters in 2003); isolated missing cells are single missing years.*

- The renewables share varies mostly between countries (between s.d. 6.94, within 3.43). Country fixed effects discard that between variation and identify the coefficient from changes within each country — and in the coefficient plot above, it shrinks from −0.022 (pooled) to −0.004 (two-way FE).
- The price varies more within countries (0.14) than between them (0.10), so fixed effects still have plenty to work with.
- Always report *N*, *n* and the average *T*, say whether the panel is balanced, and show where the gaps are.

Stata: `xtset id year`, `xtdescribe` (patterns of presence) and `xtsum` · R: `plm::pdim`, or a few lines of `dplyr` as above.

## Choose the chart for the comparison you want

| Comparison | Chart |
| --- | --- |
| Distributions over time | Ridgeline |
| Distributions across groups | Violin |
| Regions without area distortion | Hex map |
| Flows between states | Sankey |
| Parts of a whole | Treemap |
| Composition over time | Stream graph |

Guides: [Infogram](https://infogram.com/blog/choose-the-right-chart/) · [HubSpot](https://blog.hubspot.com/marketing/types-of-graphs-for-data-visualization) · [Chartio](https://chartio.com/learn/charts/how-to-choose-data-visualization/)

## Six traps when presenting results

| Avoid | Do instead |
| --- | --- |
| Truncated bars | Bars start at zero. Lines and dot plots need not |
| Two y-axes | Two panels sharing the x-axis: dual axes can show any correlation you want |
| Six decimals | Two or three significant digits, the same within a table |
| % or pp? | From 20% to 25% is +5 percentage points, or +25%. Say which |
| Rainbow colours | Few colours, colour-blind safe (viridis, Okabe–Ito), each with a meaning |
| Points without uncertainty | Show CIs or bands — and say which: 95%? Clustered by what? |

**Translate the coefficient into economics.** An elasticity of −0.40 means that a 10% higher energy price is associated with about 3.7% lower energy intensity ($1.10^{-0.40} - 1 = -3.7\%$). That sentence is worth more than three stars. The script computes it at the end of section 6b.

## Writing it up

- Lead with the answer, then the evidence.
- One paragraph, one idea.
- Every number with its unit and a sense of size.
- Say what the estimate is not: causal or not, for whom.
- Report what did not work, too.

Further reading: [Writing like an economist](https://www.gov.uk/government/publications/fcdo-next-generation-economics-competition-writing-like-an-economist/writing-like-an-economist) (GOV.UK) · [Writing Economics](https://writingproject.fas.harvard.edu/files/hwp/files/writingeconomics.pdf) (Harvard Writing Project) · [5 tips from The Economist Style Guide](https://writingcooperative.com/5-tips-on-writing-from-the-economist-style-guide-28a7ff736ade) (The Writing Cooperative) · [Writing Tips](https://dash.harvard.edu/bitstream/handle/1/11041649/WritingTips_0720.pdf?sequence=5&isAllowed=y) (Harvard, PDF)

### The results section: an order that works

| | Step | What it contains |
| --- | --- | --- |
| 1 | Main result | The one table or figure that answers the question |
| 2 | Magnitude | In economic terms: elasticity, % of the mean, € per household |
| 3 | Robustness | Summarised in the text; the full set in the appendix |
| 4 | Heterogeneity | For whom and where — pre-specified, not mined |
| 5 | Mechanisms | Why: channels consistent with the theory |
| 6 | Limits | What the results do not show |

Each table or figure answers one question, and its title states the answer. Avoid a tour of every coefficient in column order. Lead with the size of the effect, not with its stars.

## Talks, posters and discussants

### A 15-minute talk: where the minutes go

| Minutes | Content |
| --- | --- |
| 0–2 | Question and answer |
| 2–4 | Why it matters |
| 4–7 | Data and design |
| 7–12 | Main result and its size |
| 12–14 | Robustness |
| 14–15 | Take-away |

1. **Say the answer in the first two minutes.** The audience decides early whether your topic deserves their attention.
2. **One message per slide.** Its title is that message, written as a full sentence.
3. **Robustness goes to backup slides.** Show one summary slide; keep the rest ready for questions.
4. **Rehearse with a timer.** About one slide per minute. If it is too long, cut — do not speak faster.

See Shapiro, *How to Give an Applied Micro Talk*.

### Slides that show results: a sentence and its evidence

| Topic + bullets | Assertion + evidence |
| --- | --- |
| Title: "Results" | Title: "A 10% rise in electricity prices cuts household consumption by about 4%" |
| Bullets: ln(price): −0.41\*\*\* (0.09); ln(income): 0.28\*\* (0.12); household and year FE; clustered s.e.; N = 4,210; robust to alternative samples | One figure: ln(kWh) against ln(electricity price), with the slope and its standard error |

In an experiment with 110 students, slides with a sentence headline and visual evidence gave better comprehension, fewer misconceptions and lower cognitive load (Garner & Alley, 2013). Write the headline as a sentence with the number; let the figure prove it.

### Posters, discussants and questions

| Poster | Discussant | Questions |
| --- | --- | --- |
| One question, one key figure, the answer in the title | Make the paper better, not yourself look clever | Listen to the whole question before answering |
| Readable from two metres | Summarise the paper in one or two slides | Write it down; answer briefly |
| Less text than you think | Two or three points that would change the paper | "I don't know, but this is how I would check" is a good answer |
| A 30-second pitch ready | Minor comments in writing, to the author | Thank, and follow up after the session |

## Your turn: your main result in one slide

1. Pick the main result of your thesis (or of one chapter).
2. Write the slide title as a full sentence, with the number and its unit — not "Results", "Estimation output" or "Table 3".
3. Choose the one figure that proves it.
4. Say it to a colleague in 60 seconds. Did they get it?

---

[← Data collection](03-data-collection.md) · [Contents](README.md) · [Next: Replicability and version control →](05-replicability-and-version-control.md)
