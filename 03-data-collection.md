# 3. Data collection

[← Stages of empirical research](02-stages-of-empirical-research.md) · [Contents](README.md) · [Next: Presenting results →](04-presenting-results.md)

Two questions run through this page: **who is not in your sample?** and **what do your variables really measure?**

## Primary or secondary data?

| | Primary | Secondary |
| --- | --- | --- |
| What | You collect it: surveys, experiments, interviews | Someone else collected it: INE, Eurostat, IEA, databases |
| + | You define exactly the variable you need | Cheap, large and often comparable across countries |
| + | You control the sample, the timing and the questions | Long time series and panels |
| − | Expensive and slow; it needs a pre-test | The variable you want may not exist: you need proxies |
| − | Questions cannot change once the survey is in the field | Definitions, methods and base years change; data are revised |
| − | Non-response; ethics approval and GDPR consent | You inherit someone else's sampling decisions |

## Who is not in your sample?

```mermaid
flowchart TD
    A["Target population"] -->|"− coverage"| B["Sampling frame"]
    B -->|"− sampling"| C["Drawn sample"]
    C -->|"− non-response"| D["Respondents"]
    D -->|"− item non-response, listwise deletion"| E["Complete cases"]
    E -->|"− filters and trimming"| F["Estimation sample"]
```

- **Survivorship.** Firm databases such as SABI or Amadeus over-represent firms that survived.
- **Self-selection.** Who answers an online survey on energy saving?
- **Attrition.** Panels lose the movers, the poor and the failing firms.
- **Selecting on the outcome.** Only exporters, only adopters, only published papers.

Report *N* at every step: a sample-flow table costs one line.

## Selection can create a correlation out of nothing

If a sample is selected on a combination of two variables, those two variables become correlated inside the sample even when they are independent in the population. This is collider (or Berkson) bias (Elwert & Winship, 2014). In section 3 of the script, 300 papers have independent novelty and rigour, and a paper is published when the sum of the two clears a bar:

```r
d3 <- tibble(novelty = rnorm(300), rigour = rnorm(300)) |>
  mutate(published = novelty + rigour > 1)
c(all = cor(d3$novelty, d3$rigour),
  published = with(filter(d3, published), cor(novelty, rigour)))
```

```text
        all   published
-0.04759147 -0.61936813
```

![Novelty and rigour: independent among all papers, negatively correlated among the 89 published](figures/03_collider.png)

Among the 89 published papers, novelty and rigour look like substitutes. Conditioning on a common consequence — published, surviving, exporting, employed — opens a spurious path. Always ask: *what decided who is in my sample, and does it depend on x or on y?*

## What you measure is not always what you mean

1. **Noise in *x* shrinks $\beta$.** With classical measurement error, $\operatorname{plim} \hat\beta = \lambda \beta$, where $\lambda = \text{var}(x^{\ast}) / [\text{var}(x^{\ast}) + \text{var}(u)]$. If half the variance of *x* is noise, the estimate is about half the true effect. It is worse with fixed effects or first differences: they remove signal, not noise (Griliches & Hausman, 1986).
2. **Noise in *y* costs precision.** Classical error in the dependent variable inflates standard errors but does not bias $\beta$. Non-classical error does — for example, self-reported income.
3. **Proxies need validating.** Night lights for GDP (Henderson, Storeygard & Weil, 2012), patents for innovation: show that the proxy moves with the concept in your context, not only in someone else's.
4. **Beware of bad controls.** Do not control for outcomes of the treatment — for example, occupation when estimating the return to schooling (Angrist & Pischke, 2009).

Also check series breaks, base-year changes, nominal versus real values, PPP and the vintage of the data.

## Per capita or logarithm?

Dividing two variables by the same denominator creates correlation out of nothing (Pearson, 1897; Kronmal, 1993). In section 4 of the script, *x* and *y* are independent, and so is the population *N*:

```r
d4 <- tibble(x = rlnorm(80, 3, 0.35), y = rlnorm(80, 3, 0.35), N = rlnorm(80, 1, 0.6))
c(levels = cor(d4$x, d4$y), per_capita = cor(d4$x / d4$N, d4$y / d4$N))
```

```text
    levels per_capita
 -0.103852   0.636598
```

![x and y independent (r = −0.10); both divided by N, r = 0.64](figures/04_per_capita.png)

"Per capita" is a restriction, not a neutral choice, and in logs it can be tested. Start from the unrestricted model

$$\ln y = \alpha + \beta \ln x + \gamma \ln N + e.$$

The per capita form $\ln(y/N) = \alpha + \beta \ln(x/N) + e$ holds only if $\gamma = 1 - \beta$. Rewriting the unrestricted model,

$$\ln(y/N) = \alpha + \beta \ln(x/N) + (\beta + \gamma - 1) \ln N + e,$$

so adding $\ln N$ to the per capita regression and testing its coefficient against zero tests the restriction:

```r
m_pc <- lm(log(y / N) ~ log(x / N) + log(N), data = d4)
summary(m_pc)$coefficients["log(N)", ]        # rejected here: per capita does not fit
```

```text
     Estimate    Std. Error       t value      Pr(>|t|)
-1.144759e+00  1.414850e-01 -8.091032e+00  6.792642e-12
```

Here the restriction is rejected. Choose the scale that theory implies — and show both.

## Logs: what they buy and what they cost

| Model | Equation | A one-unit or 1% change in *x* means… |
| --- | --- | --- |
| Level–level | $y = \alpha + \beta x$ | +1 unit of *x* → +β units of *y* |
| Log–level | $\ln y = \alpha + \beta x$ | +1 unit of *x* → ≈ 100·β % in *y* (exactly $100(e^\beta - 1)$ %) |
| Level–log | $y = \alpha + \beta \ln x$ | +1% in *x* → ≈ β/100 units of *y* |
| Log–log | $\ln y = \alpha + \beta \ln x$ | +1% in *x* → β % in *y*: the elasticity |

**What logs buy:** effects free of units, multiplicative relations, less skewness and heteroskedasticity.

**What logs cost:**

- **Zeros.** $\log(1 + y)$ and $\text{asinh}(y)$ depend on the units of *y*, so they have no stable percentage meaning (Chen & Roth, 2024). Use Poisson pseudo-maximum likelihood (PPML), or model the extensive and intensive margins separately.
- **Back to levels.** $\exp(E[\ln y]) \neq E[y]$; with heteroskedasticity, OLS in logs can give biased elasticities — PPML again (Santos Silva & Tenreyro, 2006). In R: `fixest::fepois()`; in Stata: `ppmlhdfe`.

## New ways of collecting data

| Source | Examples | See |
| --- | --- | --- |
| Web scraping and APIs | Online prices, job ads, property listings, collected daily | Cavallo & Rigobon (2016) |
| Satellites | Night lights, land use, pollution — where statistics are weak | Henderson, Storeygard & Weil (2012) |
| Search and social media | Google Trends to nowcast unemployment, sales, sentiment | Choi & Varian (2012) |
| Text as data | Reports, news, central-bank minutes, patents turned into variables | Gentzkow, Kelly & Taddy (2019) |
| LLMs as assistants | Classify text, extract fields, code open answers at scale | Korinek (2023) |
| Transactions and sensors | Card payments, smart meters, GPS: behaviour at high frequency | e.g. smart-meter electricity data |
| Administrative microdata | Tax, social security, matched employer–employee files | e.g. Quadros de Pessoal |
| Online experiments | Survey experiments and online panels: causal designs at low cost | e.g. survey experiments |

## New data, old biases

- **Who produces the data?** Users of a platform are not the population, and who uses it changes over time.
- **Big is not the same as good.** In 2012–13 Google Flu Trends predicted more than double the flu-related doctor visits reported by the CDC (Lazer et al., 2014). A biased sample of ten million is still a biased sample: a larger *n* shrinks the sampling error, not the bias.
- **Platforms change.** Algorithms, APIs and terms of use change. Store raw extracts with their dates.
- **LLM labels are measurements.** Validate them on a human-coded sample, report agreement, and fix the model version and the prompt.
- **Law and ethics.** Terms of service, GDPR, consent and ethics-committee approval.

## Six habits for working with secondary data

| Habit | What to do |
| --- | --- |
| Source | Record the source with a direct link and the access date |
| Codes | Note each variable's code and definition; keep a codebook |
| Vintage | Note when data were collected and downloaded: series get revised |
| Units | Check units, base years, nominal vs. real, PPP and transformations |
| Scripts | No copy and paste: build the data set with scripts (Power Query, dplyr, do-files). Keep raw files read-only |
| Look | Plot every series before estimating: breaks, outliers, impossible values |

## Tools available at UBI

| Area | Tools |
| --- | --- |
| Surveys | LimeSurvey (request access from SI-UBI at [minha.ubi.pt](https://minha.ubi.pt)) · Microsoft Forms (Office 365 at [portal.office.com](https://portal.office.com)) |
| Econometrics | EViews, Stata and RStudio, plus Power BI for data visualisation: open [vdi.ubi.pt](https://vdi.ubi.pt) in your browser and select "sala 7.24" |
| NECE · software | NVivo (qualitative analysis) · SmartPLS and Mplus (structural equation models) |
| NECE · databases | SABI (Iberian firms) · Amadeus (European SMEs) · IEA Electricity Information |

---

[← Stages of empirical research](02-stages-of-empirical-research.md) · [Contents](README.md) · [Next: Presenting results →](04-presenting-results.md)
