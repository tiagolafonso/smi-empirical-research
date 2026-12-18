# =============================================================================
# Empirical research: from data to results
# Seminar on Research Methodologies (PhD, UE-UBI)
# Worked examples. All data are simulated: nothing to download.
# Tiago L. Afonso · github.com/tiagolafonso
#
# Packages: fixest, ggplot2, dplyr, tidyr, marginaleffects, modelsummary, sandwich, patchwork
# install.packages(c("fixest", "ggplot2", "dplyr", "tidyr", "marginaleffects",
#                    "modelsummary", "sandwich", "patchwork"))
#
# Run from the repository root (open smi-empirical-research.Rproj in RStudio).
# Run section 0 first. Sections 1-4 then run on their own; sections 5a-8 need the
# simulated panel from section 5, and sections 6b-8 also need the models from section 6.
# Figures are saved to figures/.
# =============================================================================

# ---- 0. Setup ---------------------------------------------------------------
library(fixest)
library(ggplot2)
library(dplyr)
library(tidyr)
library(marginaleffects)
library(modelsummary)
library(sandwich)
library(patchwork)

dir.create("figures", showWarnings = FALSE)
RED <- "#E31C13"; INK <- "#141010"; GREY <- "#9C9590"; LGREY <- "#D9D4CE"

theme_smi <- function() {
  theme_minimal(base_size = 12, base_family = "serif") +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(),
          plot.title = element_text(face = "bold"),
          legend.position = "bottom")
}
save_fig <- function(p, file, w = 7, h = 4.2) {
  ggsave(file.path("figures", file), p, width = w, height = h, dpi = 200, bg = "white")
}

# ---- 1. Why always test the square? -----------------------------------------
set.seed(2026)
d1 <- tibble(x = runif(60, 0, 10),
             y = 2 + 1.6 * x - 0.16 * x^2 + rnorm(60, 0, 0.55))

m_lin  <- lm(y ~ x, data = d1)
m_quad <- lm(y ~ x + I(x^2), data = d1)
summary(m_lin)$coefficients     # slope ~ 0: "no effect"
summary(m_quad)$coefficients    # a very clear inverted U

b <- coef(m_quad)
x_star <- -b["x"] / (2 * b["I(x^2)"])          # turning point
x_star

# Lind & Mehlum (2010), simple version: the slope b1 + 2*b2*x must be significant
# and of opposite sign at the two ends of the range of x.
slope_at <- function(m, x0) {
  g <- c(0, 1, 2 * x0)                         # gradient of b1 + 2*b2*x0
  est <- sum(g * coef(m)); se <- sqrt(drop(t(g) %*% vcov(m) %*% g))
  c(x = x0, slope = est, t = est / se)
}
rbind(slope_at(m_quad, min(d1$x)), slope_at(m_quad, max(d1$x)))

grid1 <- tibble(x = seq(0, 10, length.out = 200))
grid1$Linear <- predict(m_lin, grid1); grid1$Quadratic <- predict(m_quad, grid1)
p1 <- ggplot(d1, aes(x, y)) +
  geom_point(colour = GREY, size = 2) +
  geom_line(data = grid1, aes(y = Linear, linetype = "Linear"), colour = INK, linewidth = 0.9) +
  geom_line(data = grid1, aes(y = Quadratic, linetype = "Quadratic"), colour = RED, linewidth = 1.1) +
  geom_vline(xintercept = x_star, linetype = "dotted", colour = RED) +
  scale_linetype_manual(values = c(Linear = "dashed", Quadratic = "solid"), name = NULL) +
  labs(title = "Same data, two specifications",
       subtitle = sprintf("Linear slope = %.2f; turning point of the quadratic at x = %.1f", coef(m_lin)[2], x_star)) +
  theme_smi()
save_fig(p1, "01_square.png")

# ---- 2. Interactions: the marginal effect across the moderator -------------
set.seed(2026)
d2 <- tibble(z = runif(800, 0, 10), x = rnorm(800),
             y = 1 - 0.45 * x + 0.3 * z + 0.11 * x * z + rnorm(800, 0, 1.5))
m_int <- lm(y ~ x * z, data = d2)               # includes x, z and x:z
summary(m_int)$coefficients

me <- slopes(m_int, variables = "x", newdata = datagrid(z = seq(0, 10, by = 0.5)))
p2 <- ggplot(me, aes(z, estimate)) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high), fill = RED, alpha = 0.15) +
  geom_line(colour = RED, linewidth = 1.1) +
  geom_hline(yintercept = 0, colour = INK) +
  geom_rug(data = d2, aes(x = z), inherit.aes = FALSE, alpha = 0.2, sides = "b") +
  labs(title = "Marginal effect of x across the moderator z",
       x = "z", y = "dy/dx (95% CI)") +
  theme_smi()
save_fig(p2, "02_interaction.png")
# Shortcut: plot_slopes(m_int, variables = "x", condition = "z")

# ---- 3. Selection creates correlation (collider / Berkson) ------------------
set.seed(2)
d3 <- tibble(novelty = rnorm(300), rigour = rnorm(300)) |>
  mutate(published = novelty + rigour > 1)
c(all = cor(d3$novelty, d3$rigour),
  published = with(filter(d3, published), cor(novelty, rigour)))
p3 <- ggplot(d3, aes(novelty, rigour, colour = published)) +
  geom_point(size = 2, alpha = 0.8) +
  geom_smooth(data = filter(d3, published), method = "lm", se = FALSE, colour = RED) +
  scale_colour_manual(values = c(`FALSE` = LGREY, `TRUE` = RED), labels = c("Rejected", "Published"), name = NULL) +
  labs(title = "Selection creates a correlation",
       subtitle = "Independent in the population; negatively correlated among the published") +
  theme_smi()
save_fig(p3, "03_collider.png")

# ---- 4. Per capita: spurious correlation and a test of the restriction -----
set.seed(2026)
d4 <- tibble(x = rlnorm(80, 3, 0.35), y = rlnorm(80, 3, 0.35), N = rlnorm(80, 1, 0.6))
c(levels = cor(d4$x, d4$y), per_capita = cor(d4$x / d4$N, d4$y / d4$N))

# Per capita in logs: ln(y/N) = a + b ln(x/N). Adding ln(N) tests the restriction:
# the coefficient on ln(N) is (b + g - 1); if it is zero, the per capita form is fine.
m_pc <- lm(log(y / N) ~ log(x / N) + log(N), data = d4)
summary(m_pc)$coefficients["log(N)", ]        # rejected here: per capita does not fit

p4 <- ggplot(d4, aes(x / N, y / N)) + geom_point(colour = INK, size = 2) +
  labs(title = "Ratios with a common denominator",
       subtitle = sprintf("x and y independent (r = %.2f); both divided by N: r = %.2f",
                          cor(d4$x, d4$y), cor(d4$x / d4$N, d4$y / d4$N))) +
  theme_smi()
save_fig(p4, "04_per_capita.png")

# ---- 5. A simulated panel: 30 countries, 2000-2022 --------------------------
set.seed(11)
countries <- sprintf("C%02d", 1:30); years <- 2000:2022
panel <- expand_grid(country = countries, year = years) |>
  group_by(country) |>
  mutate(a_i = rnorm(1, 0, 0.35), inc_i = rnorm(1, 0, 0.3), start = sample(c(rep(2000, 24), 2003:2008), 1)) |>
  ungroup() |>
  mutate(t = year - 2000,
         ln_income = 10.6 + inc_i + 0.012 * t + rnorm(n(), 0, 0.03),
         ln_price  = -1.8 + 0.4 * a_i + 0.015 * t + rnorm(n(), 0, 0.10),
         renew     = pmax(1, 20 + 25 * inc_i + 0.45 * t + rnorm(n(), 0, 2)),
         industry  = 22 - 8 * inc_i + rnorm(n(), 0, 1.5),
         hdd       = 2800 + 600 * a_i + rnorm(n(), 0, 150),
         ln_ei     = 1.3 + a_i - 0.40 * ln_price + 0.25 * (ln_income - 10.6) - 0.006 * renew +
                     0.010 * industry + 0.00015 * (hdd - 2800) - 0.015 * t + rnorm(n(), 0, 0.06)) |>
  filter(year >= start) |>
  slice_sample(prop = 0.98)                        # some years missing: unbalanced panel

# ---- 5a. Panel descriptive statistics (like Stata's xtsum) -----------------
xtsum <- function(df, var, id = "country") {
  v <- df[[var]]; g <- df[[id]]; m <- mean(v)
  means <- tapply(v, g, mean)
  within <- v - means[g] + m                       # Stata convention
  tibble(variable = var,
         part = c("overall", "between", "within"),
         mean = c(m, NA, NA),
         sd   = c(sd(v), sd(means), sd(within)),
         min  = c(min(v), min(means), min(within)),
         max  = c(max(v), max(means), max(within)),
         obs  = c(sprintf("N = %d", length(v)), sprintf("n = %d", length(means)),
                  sprintf("T-bar = %.1f", length(v) / length(means))))
}
bind_rows(xtsum(panel, "ln_ei"), xtsum(panel, "renew"), xtsum(panel, "ln_price")) |>
  mutate(across(where(is.numeric), ~ round(.x, 2))) |> print(n = Inf)

coverage <- expand_grid(country = countries[1:15], year = years) |>
  left_join(distinct(panel, country, year) |> mutate(observed = TRUE), by = c("country", "year")) |>
  mutate(observed = !is.na(observed))
p5 <- ggplot(coverage, aes(year, country, fill = observed)) +
  geom_tile(colour = "white", linewidth = 0.4) +
  scale_fill_manual(values = c(`TRUE` = INK, `FALSE` = "#F1D3D0"), labels = c("missing", "observed"), name = NULL) +
  scale_y_discrete(limits = rev) +
  labs(title = "Coverage: who is observed when", x = NULL, y = NULL) +
  theme_smi() + theme(panel.grid = element_blank())
save_fig(p5, "05_coverage.png", h = 4.6)

# ---- 6. Three models: classic table and coefficient plot -------------------
f1 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000)
f2 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) | country
f3 <- ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) | country + year
m1 <- feols(f1, data = panel, cluster = ~country)   # pooled OLS
m2 <- feols(f2, data = panel, cluster = ~country)   # country fixed effects
m3 <- feols(f3, data = panel, cluster = ~country)   # country and year fixed effects
etable(m1, m2, m3, digits = 2)                     # classic table

notes_src <- "Source: simulated data. In a real paper: Eurostat (nrg_pc_204, accessed 12 Dec 2026); IEA World Energy Balances (2025 edition)."
modelsummary(list("Pooled OLS" = m1, "Country FE" = m2, "Two-way FE" = m3),
             stars = c("*" = .1, "**" = .05, "***" = .01), gof_map = c("nobs", "r.squared"),
             notes = notes_src, output = "markdown")

coefs <- bind_rows(lapply(list("(1) Pooled OLS" = m1, "(2) Country FE" = m2, "(3) Two-way FE" = m3),
                          function(m) {
                            ct <- coeftable(m)
                            tibble(term = rownames(ct), est = ct[, 1], se = ct[, 2])
                          }), .id = "model") |>
  filter(term != "(Intercept)") |>
  mutate(term = recode(term, ln_price = "ln(price)", ln_income = "ln(income)", renew = "Renewables share",
                       industry = "Industry share", `I(hdd/1000)` = "HDD (thousands)"))
p6 <- ggplot(coefs, aes(est, term, colour = model)) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  geom_pointrange(aes(xmin = est - 1.96 * se, xmax = est + 1.96 * se),
                  position = position_dodge(width = 0.5)) +
  scale_colour_manual(values = c(INK, RED, GREY), name = NULL) +
  labs(title = "Same estimates as the table, read at a glance", x = "Estimate and 95% CI", y = NULL) +
  theme_smi()
save_fig(p6, "06_coefplot.png")
# Shortcut: modelplot(list(m1, m2, m3)) + geom_vline(xintercept = 0)

# ---- 6b. A robust Hausman test (Mundlak): FE or RE? ------------------------
# Add the country means of the regressors and test whether they are jointly zero,
# with standard errors clustered by country (Wooldridge, 2010). Rejecting means random
# effects are inconsistent: keep fixed effects. The coefficients on x equal the FE ones.
xs <- c("ln_price", "ln_income", "renew", "industry", "hdd")
panel_m <- panel |> group_by(country) |>
  mutate(across(all_of(xs), mean, .names = "m_{.col}")) |> ungroup()
m_mundlak <- feols(ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) +
                     m_ln_price + m_ln_income + m_renew + m_industry + I(m_hdd / 1000),
                   data = panel_m, cluster = ~country)
wald(m_mundlak, keep = "^m_|m_hdd")          # H0: means = 0 (RE consistent)
coef(m_mundlak)["ln_price"]; coef(m2)["ln_price"]  # identical: Mundlak gives FE

# Economic reading of the main coefficient (two-way FE): a 10% higher price
100 * (1.10^coef(m3)["ln_price"] - 1)        # % change in energy intensity

# ---- 7. Robustness of the sample: leave one country / one year out --------
full <- coeftable(m3)["ln_price", ]
loo_country <- bind_rows(lapply(unique(panel$country), function(c) {
  ct <- coeftable(feols(f3, data = filter(panel, country != c), cluster = ~country))
  tibble(dropped = c, est = ct["ln_price", 1], se = ct["ln_price", 2])
}))
loo_year <- bind_rows(lapply(sort(unique(panel$year)), function(y) {
  ct <- coeftable(feols(f3, data = filter(panel, year != y), cluster = ~country))
  tibble(dropped = as.character(y), est = ct["ln_price", 1], se = ct["ln_price", 2])
}))
loo <- bind_rows(country = loo_country, year = loo_year, .id = "type")
range(loo_country$est); range(loo_year$est)

p7 <- ggplot(loo, aes(est, reorder(dropped, est))) +
  annotate("rect", xmin = full[1] - 1.96 * full[2], xmax = full[1] + 1.96 * full[2],
           ymin = -Inf, ymax = Inf, fill = RED, alpha = 0.12) +
  geom_vline(xintercept = full[1], colour = RED, linetype = "dashed") +
  geom_pointrange(aes(xmin = est - 1.96 * se, xmax = est + 1.96 * se), colour = INK, size = 0.2) +
  facet_wrap(~type, scales = "free_y", labeller = as_labeller(c(country = "Drop one country", year = "Drop one year"))) +
  labs(title = "Leave-one-out: price elasticity, two-way FE", x = "Estimate and 95% CI", y = NULL) +
  theme_smi() + theme(axis.text.y = element_text(size = 6))
save_fig(p7, "07_leave_one_out.png", h = 5)

# Jackknife standard error (drop one country at a time)
G <- nrow(loo_country)
se_jack <- sqrt((G - 1) / G * sum((loo_country$est - mean(loo_country$est))^2))
c(se_cluster = unname(full[2]), se_jackknife = se_jack)

# Cluster bootstrap (resample whole countries), with lm and fixed effects as dummies
m3_lm <- lm(ln_ei ~ ln_price + ln_income + renew + industry + I(hdd / 1000) + factor(country) + factor(year), data = panel)
set.seed(2026)
se_boot <- sqrt(diag(vcovBS(m3_lm, cluster = ~country, R = 199)))["ln_price"]
se_boot

# ---- 8. Specification curve ------------------------------------------------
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
spec <- bind_cols(choices, bind_rows(lapply(seq_len(nrow(choices)), function(i) do.call(run_spec, as.list(choices[i, ]))))) |>
  arrange(est) |> mutate(rank = row_number(), sig = abs(est / se) > 1.96)

bottom <- spec |> pivot_longer(long_controls:year_fe, names_to = "choice", values_to = "on") |>
  mutate(choice = recode(choice, long_controls = "Long controls", drop_crisis = "Drop 2008-09",
                         trim = "Trim 1%", year_fe = "Year FE"))
p8_top <- ggplot(spec, aes(rank, est, ymin = est - 1.96 * se, ymax = est + 1.96 * se, colour = sig)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_pointrange(size = 0.3) +
  scale_colour_manual(values = c(`FALSE` = GREY, `TRUE` = RED), guide = "none") +
  labs(title = "Specification curve: every defensible model", x = NULL, y = "Estimate (95% CI)") +
  theme_smi()
p8_bottom <- ggplot(bottom, aes(rank, choice, alpha = on)) +
  geom_point(colour = INK, size = 2) +
  scale_alpha_manual(values = c(`FALSE` = 0.12, `TRUE` = 1), guide = "none") +
  labs(x = "Specifications, sorted by estimate", y = NULL) +
  theme_smi()
p8 <- p8_top / p8_bottom + plot_layout(heights = c(2, 1))
save_fig(p8, "08_specification_curve.png", h = 5)

# ---- 9. Software versions: same code, different answer ---------------------
RNGkind(sample.kind = "Rounding");  set.seed(2019); sample(1:10, 1)   # R <= 3.5: 8
RNGkind(sample.kind = "Rejection"); set.seed(2019); sample(1:10, 1)   # R >= 3.6: 9
# To reproduce old results: RNGversion("3.5.0")

# ---- 10. A reproducible environment (once per project) --------------------
# renv::init()       # a package library for this project
# renv::snapshot()   # writes the versions to renv.lock (commit it to Git)
# renv::restore()    # rebuilds the environment on another computer
sessionInfo()
