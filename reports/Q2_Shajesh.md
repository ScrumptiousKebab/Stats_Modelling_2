## Group Report Draft (Continuation of Q2)

Diagnostic checks supported retaining the additive Poisson model. The residual deviance was 49.79 on 43 degrees of freedom (p = 0.221), and the estimated Pearson dispersion parameter was 0.990, indicating no evidence of overdispersion once venue and opponent rank were accounted for. Alternative quasi-Poisson and Negative Binomial models produced virtually identical estimates and did not improve fit (Negative Binomial AIC = 135.37 versus 133.43 for the Poisson model). However, influence diagnostics flagged Match 8 (the 8–0 home win against the 24th-ranked opponent) as strongly influential (standardised deviance residual = 2.61, leverage = 0.162, Cook’s distance = 0.639). Because this is a genuine result rather than a recording error, we retained it in the main model, but refitting without it weakened both associations so that neither remained significant at the 5% level (venue LRT p = 0.058; opponent rank LRT p = 0.102).

Under the final additive Poisson model, Ashford United’s expected scoring rate was estimated to be 2.00 times higher at home than away against an opponent of the same rank (95% CI: 1.18 to 3.49). Each one-place drop in opponent league position was associated with a 5.6% increase in expected goals scored (rate ratio = 1.056, 95% CI: 1.017 to 1.098), corresponding to a 1.72-fold higher expected scoring rate against an opponent 10 places lower in the table (95% CI: 1.19 to 2.54). These findings should be interpreted alongside the small sample size (46 matches), the linear assumption on opponent rank, and the sensitivity of the estimates to the single 8-goal match.

---

## Goodness of Fit and Overdispersion

To assess whether the selected additive Poisson model (`goals_scored ~ home_away + opponent_rank`) fits the data adequately, we first compared the residual deviance to a chi-squared distribution with 43 degrees of freedom. The residual deviance of 49.785 gives a goodness-of-fit p-value of 0.221, providing no evidence of overall lack of fit at the 5% significance level. However, the fitted goal counts range from 0.43 to 3.00, which are all below 5; as the chi-squared approximation to the deviance is less reliable for small fitted counts, this test should be treated cautiously alongside residual checks.

In the exploratory analysis, the sample variance of goals scored at home (2.93) was higher than the mean (1.74), raising the possibility of overdispersion. After accounting for venue and opponent rank, the dispersion parameter estimated from the Pearson residuals is:

$$\hat{\phi} = \frac{X^2}{\text{df}} = 0.990$$

Since $\hat{\phi}$ is very close to 1, there is no evidence of overdispersion in the fitted model. The apparent excess variance seen in the raw home goal counts is largely explained by opponent rank and the single 8-goal fixture.

---

## Model Diagnostics and Influential Observations

To check the model assumptions further, we examined standardised deviance residuals, leverages, and Cook’s distances (Figure 2).

*Figure 2: Diagnostic plots for the additive Poisson model — standardised deviance residuals vs fitted values, Normal Q-Q plot, Cook’s distance, and residuals vs leverage.*

Overall, the residuals vs fitted plot shows no strong curvature or funnelling, and the Normal Q-Q plot follows the reference line reasonably well given the small discrete counts, apart from the upper tail. Using standard diagnostic thresholds ($|r'_i| > 2$, leverage $> 2p/n = 0.130$, and Cook’s distance $> 4/n = 0.087$), three matches were flagged for inspection:

* **Match 7** (Home vs rank 18; 0 goals scored, fitted = 2.17): moderately large negative standardised deviance residual ($-2.15$), but low leverage (0.060) and low Cook’s distance (0.049), so it has little influence on the fitted coefficients.
* **Match 10** (Home vs rank 23; 2 goals scored, fitted = 2.84): slightly elevated leverage (0.136), but a small residual ($-0.57$) and negligible Cook’s distance (0.015).
* **Match 8** (Home vs rank 24; 8 goals scored, fitted = 3.00): the largest standardised deviance residual (2.61), the highest leverage (0.162), and a Cook’s distance of 0.639, which is far above the $4/n$ threshold of 0.087.

Because Match 8 combines an extreme outcome with the lowest-ranked opponent at home, we carried out a sensitivity analysis by refitting the additive Poisson model without it (n = 45). Excluding Match 8 reduced the residual deviance to 42.387 on 42 degrees of freedom (p = 0.454) and lowered $\hat{\phi}$ to 0.777. More importantly, both estimated effects became smaller and lost statistical significance at the 5% level:

* **Home (vs Away):** rate ratio fell from 2.00 (95% CI: 1.18 to 3.49) to 1.71 (95% CI: 0.98 to 3.03; LRT p = 0.058).
* **Opponent rank (per 1-place lower):** rate ratio fell from 1.056 (95% CI: 1.017 to 1.098) to 1.034 (95% CI: 0.993 to 1.078; LRT p = 0.102).

Although Match 8 has a substantial impact on the precision and significance of the estimates, it is a genuine match rather than a data error, so removing it from the main analysis would not be justified. Instead, we retain the full dataset for our primary model and treat the sensitivity results as an important caveat.

---

## Alternative Models Considered

To confirm whether an overdispersed count model was needed, we fitted both a quasi-Poisson model and a Negative Binomial model with the same predictors:

* **Quasi-Poisson model:** Estimated a dispersion parameter of $\hat{\phi} = 0.990$, leaving the coefficient estimates unchanged and producing almost identical standard errors and 95% confidence intervals (Home rate ratio = 2.00, 95% CI: 1.19 to 3.48; Opponent rank rate ratio = 1.056, 95% CI: 1.017 to 1.098). Both predictors remained significant under $F$-tests (venue p = 0.020; opponent rank p = 0.011).
* **Negative Binomial model:** Produced very similar estimates (Home $\hat{\beta}_1 = 0.691$, Opponent rank $\hat{\beta}_2 = 0.054$), with a large, poorly determined dispersion parameter ($\hat{\theta} = 34$, SE = 144) consistent with a Poisson variance structure. Its AIC was higher than that of the Poisson model (135.37 versus 133.43), indicating that the extra parameter is not warranted.

Taken together, these checks confirm that the standard additive Poisson model is the most suitable and parsimonious choice.

---

## Scoring-Rate Ratios and Interpretation

Table 5 presents the estimated coefficients, scoring-rate ratios, and 95% profile-likelihood confidence intervals from the final additive Poisson model, alongside the sensitivity fit excluding Match 8.

**Table 5: Estimated coefficients, scoring-rate ratios (RR), and 95% profile-likelihood confidence intervals for the additive Poisson model (full data, n = 46) and sensitivity check (excluding Match 8, n = 45).**

| Variable | Estimate | SE | Rate Ratio | 95% CI for RR | LRT p-value |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Full model (n = 46)** | | | | | |
| Intercept | -0.899 | 0.371 | – | – | – |
| Home (vs. Away) | 0.693 | 0.274 | 2.00 | (1.18, 3.49) | 0.009 |
| Opponent rank (per 1 place lower) | 0.054 | 0.019 | 1.056 | (1.017, 1.098) | 0.004 |
| Opponent rank (per 10 places lower) | – | – | 1.72 | (1.19, 2.54) | – |
| **Sensitivity model (excluding Match 8, n = 45)** | | | | | |
| Home (vs. Away) | 0.534 | 0.285 | 1.71 | (0.98, 3.03) | 0.058 |
| Opponent rank (per 1 place lower) | 0.034 | 0.021 | 1.034 | (0.993, 1.078) | 0.102 |

* **Home advantage:** Holding opponent rank constant, playing at home is associated with an expected scoring rate 2.00 times that of playing away (an estimated 100% increase in expected goals per match). The 95% confidence interval (1.18 to 3.49) lies entirely above 1, indicating a statistically significant positive association, although the width of the interval reflects considerable uncertainty around the exact magnitude (anywhere from an 18% increase to more than triple the away rate).
* **Opponent strength:** Holding venue constant, each one-place drop in the opponent’s final league position is associated with a 5.6% increase in Ashford United’s expected goals scored (RR = 1.056, 95% CI: 1.017 to 1.098). In more practical terms, facing an opponent 10 places lower in the table is associated with a 72% higher expected scoring rate (RR = 1.72, 95% CI: 1.19 to 2.54).
* **No interaction:** Because the venue-by-rank interaction was not significant, the model indicates that the relative home advantage is consistent across stronger and weaker opponents.

---

## Limitations

Several limitations should be noted when interpreting these results:

* **Sensitivity to Match 8:** Both the venue and opponent-rank associations depend heavily on the single 8–0 home win against the bottom-placed side. Without it, the direction of both effects remains positive, but neither is statistically significant at the 5% level.
* **Small sample size:** With only 46 matches from a single season, statistical power is limited and the 95% confidence intervals are fairly wide. In addition, the small fitted counts (0.43 to 3.00) reduce the reliability of the asymptotic chi-squared goodness-of-fit test.
* **Linearity of opponent rank:** Treating final league position as a numerical variable assumes a constant multiplicative change in expected goals for every place lower in the table. In practice, the gap in quality between teams at the top and bottom of the league may not be evenly spaced, and final league rank is itself partly influenced by results against Ashford United.
* **Omitted match-level factors:** The dataset does not include other variables that are likely associated with goal scoring, such as match tactics, player availability, shots created, or fixture congestion, so these estimates reflect observational associations rather than causal effects.
* **Independence assumption:** The Poisson model treats all 46 matches as independent, whereas Ashford United played each opponent twice (home and away) across the season, and form or fatigue could create dependence across consecutive fixtures.
