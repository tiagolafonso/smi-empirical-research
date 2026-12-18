# 2. Stages of empirical research

[← Types of empirical research](01-types-of-empirical-research.md) · [Contents](README.md) · [Next: Data collection →](03-data-collection.md)

## The six stages

```mermaid
flowchart LR
    Q[Question] --> T[Theory] --> H[Hypotheses] --> D[Design] --> A[Analysis] --> C[Conclusion]
    A -. iterate .-> D
    classDef choice fill:#141010,color:#ffffff,stroke:#141010
    class D,A choice
```

| Stage | What it involves |
| --- | --- |
| Question | Define the objective and the research question |
| Theory | Find the theories and literature that frame it |
| Hypotheses | State testable, falsifiable hypotheses — before the data |
| Design | Choose method, data and model specification |
| Analysis | Estimate, test, check robustness, interpret |
| Conclusion | Relate findings to theory and report them |

Iterating is normal. Iterating without keeping a record is the problem: the reader sees only the last model and reads it as the only one. Stages 4 and 5 (Design and Analysis) hold most of the choices that never reach the paper.

## The garden of forking paths

Ten yes/no decisions already give $2^{10} = 1{,}024$ possible analyses. Typical forks:

- sample period, countries or firms;
- outliers and missing values;
- units, deflators, transformations;
- control set and functional form;
- estimator and standard errors.

No deliberate fishing is needed: if choices are made after seeing the data, nominal p-values lose their meaning (Gelman & Loken, 2014). The rest of this page looks at three of those forks — functional form, interactions and specification tests — and the next pages at the sample and the variables.

## Why always test the square?

A linear model can report "no effect" when the relationship is strong but changes sign. In this example, 60 observations follow an inverted U (`code/examples.R`, section 1):

```r
m_lin  <- lm(y ~ x, data = d1)
m_quad <- lm(y ~ x + I(x^2), data = d1)
b <- coef(m_quad)
x_star <- -b["x"] / (2 * b["I(x^2)"])          # turning point
```

```text
Linear:      x        0.104  (s.e. 0.065)   t =   1.61   p = 0.11
Quadratic:   x        1.650  (s.e. 0.082)   t =  20.21
             I(x^2)  -0.165  (s.e. 0.008)   t = -19.75
Turning point: x* = 4.99
```

![Same data, two specifications: a flat linear fit and a clear inverted U](figures/01_square.png)

- A linear slope is an average: it can be close to zero when the effect is strong but changes sign.
- Report the turning point $x^{\ast} = -\beta_1 / 2\beta_2$ and check that it lies inside the data.
- A significant square is not a U. Lind and Mehlum (2010) show that the slope must be significant and of opposite sign at both ends of the range of *x*:

  ```r
  slope_at <- function(m, x0) {
    g <- c(0, 1, 2 * x0)                         # gradient of b1 + 2*b2*x0
    est <- sum(g * coef(m)); se <- sqrt(drop(t(g) %*% vcov(m) %*% g))
    c(x = x0, slope = est, t = est / se)
  }
  rbind(slope_at(m_quad, min(d1$x)), slope_at(m_quad, max(d1$x)))
  ```

  ```text
                x     slope         t
  [1,] 0.01197614  1.645860  20.20701
  [2,] 9.71809809 -1.561767 -17.85326
  ```

- A quadratic imposes symmetry. Also try logs, splines or a binned scatter; RESET is a general check (Ramsey, 1969). In Stata: `regress y c.x##c.x`, `nlcom` for the turning point and the user-written `utest` for the Lind–Mehlum test.

If the square is not significant and changes nothing, the linear model can stay as the main one — but say that you tested it.

## Interactions: when the effect depends on context

$$y = \beta_0 + \beta_1 x + \beta_2 z + \beta_3 (x \cdot z) + \varepsilon \qquad\Rightarrow\qquad \frac{\partial y}{\partial x} = \beta_1 + \beta_3 z$$

With an interaction, $\beta_1$ is no longer "the effect of *x*": it is the effect of *x* when $z = 0$, often outside the data. Show the marginal effect across *z* instead (section 2 of the script):

```r
m_int <- lm(y ~ x * z, data = d2)               # includes x, z and x:z
me <- slopes(m_int, variables = "x", newdata = datagrid(z = seq(0, 10, by = 0.5)))
```

```text
              Estimate Std. Error   t value
(Intercept)  1.1151528 0.10094994 11.046592
x           -0.6382478 0.10154696 -6.285248
z            0.2667020 0.01776136 15.015854
x:z          0.1421068 0.01765727  8.048061
```

![Marginal effect of x across the moderator z, with 95% confidence band](figures/02_interaction.png)

Reading only the table, one would conclude that "*x* reduces *y*" (−0.64, highly significant). The figure shows that this is true only for *z* below about 4.5 (0.638 / 0.142); above that, the effect is positive. Rules:

- Always include the constitutive terms *x* and *z*, not only the product (Brambor, Clark & Golder, 2006).
- Plot $\partial y / \partial x$ with its band over the observed range of *z*, and show where the data are (Hainmueller, Mummolo & Xu, 2019). Centring *z*, or reporting effects at meaningful values, also helps.
- In logit or probit, the interaction coefficient is not the interaction effect (Ai & Norton, 2003): use marginal effects.
- Heterogeneity is the rule — but each interaction is another forking path: let theory choose it.

Shortcut in R: `plot_slopes(m_int, variables = "x", condition = "z")`. In Stata: `regress y c.x##c.z`, then `margins, dydx(x) at(z=(0(1)10))` and `marginsplot, yline(0)`.

## Specification tests are not oracles

1. **Not rejecting is not accepting.** Unit-root, cointegration and Hausman tests often have low power, especially with short *T* or few units.
2. **Large *N* rejects everything.** With enough data, trivial deviations become "significant". Ask whether the difference matters economically.
3. **Pre-testing distorts inference.** Choosing the model by a test, then reporting it as if fixed in advance, gives misleading standard errors (Leeb & Pötscher, 2005).
4. **Tests rest on assumptions too.** The classic Hausman test of fixed against random effects is invalid with heteroskedasticity or clustering.

Many panel papers chain five or more tests: Hausman → serial correlation → cross-section dependence → unit roots → cointegration. If the tests were independent, each at 5%, the chance of at least one false rejection would be $1 - 0.95^5 \approx 0.23$. They are not independent, but the order of magnitude shows why every decision should be reported. A test answers its own question, not yours.

### A robust alternative to the Hausman test

The Mundlak (1978) version, with cluster-robust standard errors (Wooldridge, 2010): add the unit means of the regressors and test whether they are jointly zero. Using the simulated energy panel of [page 4](04-presenting-results.md) (section 6b of the script):

```r
xs <- c("ln_price", "ln_income", "renew", "industry", "hdd")
panel_m <- panel |> group_by(country) |>
  mutate(across(all_of(xs), mean, .names = "m_{.col}")) |> ungroup()
m_mundlak <- feols(ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) +
                     m_ln_price + m_ln_income + m_renew + m_industry + I(m_hdd / 1000),
                   data = panel_m, cluster = ~country)
wald(m_mundlak, keep = "^m_|m_hdd")          # H0: means = 0 (RE consistent)
```

```text
Wald test, H0: joint nullity of m_ln_price, m_ln_income, m_renew, m_industry and I(m_hdd/1000)
 stat = 305.1, p-value < 2.2e-16, on 5 and 29 DoF, VCOV: Clustered (country).
```

The test rejects strongly: the country effects are correlated with the regressors, so random effects would be inconsistent. A bonus: in the Mundlak regression, the coefficients on the original variables are exactly the fixed-effects ones (−0.4924 for `ln_price` in both). In Stata, compute the means with `bysort id: egen`, run `xtreg …, re vce(cluster id)` with the means added, and `test` them.

## Your turn: map the forking paths of your own model

Write your main equation on one line. For example, in an energy panel:

$$y_{it} = \alpha + \beta x_{it} + \gamma' Z_{it} + \mu_i + \lambda_t + \varepsilon_{it}$$

List five decisions a referee could question, and for each the alternative you did not choose:

- **Sample:** all years, or drop 2008–09 and 2020?
- **x:** levels, per capita or logs?
- **Z:** which controls, and why?
- **μ:** fixed or random effects?
- **λ:** year effects or a trend?
- **ε:** cluster by country, or Driscoll–Kraay?

Mark the ones you would commit to now, before seeing (more) results. Then swap with a colleague: which fork worries them most?

---

[← Types of empirical research](01-types-of-empirical-research.md) · [Contents](README.md) · [Next: Data collection →](03-data-collection.md)
