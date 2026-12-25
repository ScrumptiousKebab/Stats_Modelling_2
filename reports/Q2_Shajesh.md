## Group Report Draft (Continuation of Q2)

Goodness-of-fit and dispersion checks supported keeping the additive Poisson model. The residual deviance was 49.79 on 43 degrees of freedom (p = 0.221) and the Pearson dispersion estimate was 0.990, showing no evidence of overdispersion once venue and opponent rank were accounted for. Fitting quasi-Poisson and Negative Binomial models gave almost identical estimates and did not improve fit (Negative Binomial AIC = 135.37 compared to 133.43 for the Poisson model). Influence diagnostics did highlight Match 8 (the 8-0 home win against the 24th-ranked team) as strongly influential, with a standardised deviance residual of 2.61, leverage of 0.162 and Cook's distance of 0.639. Because this was a real match rather than a data error, we kept it in the main model, though refitting without it weakened both effects so that neither stayed significant at the 5% level (venue LRT p = 0.058; opponent rank LRT p = 0.102).

From the final additive Poisson model, Ashford United's expected scoring rate was 2.00 times higher at home than away against an opponent of the same rank (95% CI: 1.18 to 3.49). Each one-place drop in opponent league position was associated with a 5.6% increase in expected goals scored (rate ratio = 1.056, 95% CI: 1.017 to 1.098), which is equivalent to a 1.72 times higher expected scoring rate against an opponent 10 places lower in the table (95% CI: 1.19 to 2.54). These results need to be viewed alongside the small sample size (46 matches), the linear assumption on opponent rank, and how sensitive the estimates are to the 8-goal match.

---

## Goodness of Fit and Overdispersion

To check whether the additive Poisson model fits the data adequately, we compared the residual deviance (49.785) to a chi-squared distribution with 43 degrees of freedom. This gave a p-value of 0.221, so there is no evidence of lack of fit at the 5% level. Because the fitted goal counts range from 0.43 to 3.00 (all below 5), the chi-squared approximation is less reliable here, so this check needs to be read alongside the residual plots.

In the exploratory analysis, the sample variance of goals scored at home (2.93) was larger than the mean (1.74), which suggested possible overdispersion. Once venue and opponent rank are included in the model, the Pearson dispersion estimate is phi = 0.990. Since this is very close to 1, there is no evidence of overdispersion in the fitted model. The extra spread in the raw home goal counts is mostly explained by opponent rank and the single 8-goal match.

---

## Diagnostics and Influential Observations

We checked the model assumptions using standardised deviance residuals, leverages and Cook's distances (Figure 2).

Figure 2: Diagnostic plots for the additive Poisson model (standardised deviance residuals vs fitted values, Normal Q-Q plot, Cook's distance, and residuals vs leverage).

The residuals vs fitted plot shows no clear curvature or funnelling, and the Normal Q-Q plot follows the straight line reasonably well for small discrete counts, apart from the upper tail. Using standard cut-offs (|standardised residual| > 2, leverage > 2p/n = 0.130, and Cook's distance > 4/n = 0.087), three matches stood out. Match 7 (Home vs rank 18, 0 goals scored, fitted = 2.17) had a moderately large negative residual (-2.15), but its leverage (0.060) and Cook's distance (0.049) were both small. Match 10 (Home vs rank 23, 2 goals scored, fitted = 2.84) had slightly high leverage (0.136), but a small residual (-0.57) and negligible Cook's distance (0.015).

Match 8 (Home vs rank 24, 8 goals scored, fitted = 3.00) was much more influential, with the largest standardised deviance residual (2.61), highest leverage (0.162), and a Cook's distance of 0.639, well above 0.087. To check how much this single fixture was driving the results, we refitted the additive Poisson model without it (n = 45). Removing Match 8 lowered the residual deviance to 42.387 on 42 degrees of freedom (p = 0.454) and reduced phi to 0.777. Both estimated effects became smaller and were no longer significant at the 5% level: the home rate ratio dropped from 2.00 to 1.71 (95% CI: 0.98 to 3.03; LRT p = 0.058), and the opponent rank rate ratio dropped from 1.056 to 1.034 (95% CI: 0.993 to 1.078; LRT p = 0.102). Since Match 8 is a real result rather than a recording error, we kept it in the main model and report the sensitivity fit as a caveat.

---

## Alternative Models

We fitted a quasi-Poisson model and a Negative Binomial model to double-check whether an overdispersed count model was needed. The quasi-Poisson model estimated a dispersion parameter of 0.990, giving the same rate ratios and almost identical 95% confidence intervals (Home: 2.00, 95% CI 1.19 to 3.48; Opponent rank: 1.056, 95% CI 1.017 to 1.098), with both variables still significant under F-tests (p = 0.020 and p = 0.011). The Negative Binomial model also gave very similar estimates (Home = 0.691, Opponent rank = 0.054), with a large and poorly estimated theta (34, SE = 144) and a higher AIC than the Poisson model (135.37 vs 133.43). This confirms that the extra dispersion parameter is not needed and that the standard additive Poisson model is the best choice.

---

## Rate Ratios and Interpretation

Table 5 summarises the estimates, scoring-rate ratios and 95% profile-likelihood confidence intervals for the final additive Poisson model, along with the sensitivity model excluding Match 8.

Table 5: Estimated coefficients, scoring-rate ratios (RR) and 95% profile-likelihood confidence intervals for the additive Poisson model (n = 46) and sensitivity check excluding Match 8 (n = 45).

| Variable | Estimate | SE | Rate Ratio | 95% CI for RR | LRT p-value |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Full model (n = 46)** | | | | | |
| Intercept | -0.899 | 0.371 | - | - | - |
| Home (vs. Away) | 0.693 | 0.274 | 2.00 | (1.18, 3.49) | 0.009 |
| Opponent rank (per 1 place lower) | 0.054 | 0.019 | 1.056 | (1.017, 1.098) | 0.004 |
| Opponent rank (per 10 places lower) | - | - | 1.72 | (1.19, 2.54) | - |
| **Sensitivity model (excluding Match 8, n = 45)** | | | | | |
| Home (vs. Away) | 0.534 | 0.285 | 1.71 | (0.98, 3.03) | 0.058 |
| Opponent rank (per 1 place lower) | 0.034 | 0.021 | 1.034 | (0.993, 1.078) | 0.102 |

Holding opponent rank constant, playing at home is associated with an expected scoring rate 2.00 times higher than playing away (an estimated 100% increase in expected goals). The 95% confidence interval (1.18 to 3.49) lies entirely above 1, supporting a positive association, though the interval is fairly wide and compatible with anything from an 18% increase to more than triple the away scoring rate.

Holding venue constant, each one-place drop in opponent league position is associated with a 5.6% increase in expected goals scored (RR = 1.056, 95% CI: 1.017 to 1.098). Across a 10-place gap in the table, this corresponds to a 72% higher expected scoring rate (RR = 1.72, 95% CI: 1.19 to 2.54). Because the interaction term was dropped earlier, the model implies that this relative home advantage is similar against stronger and weaker opponents.

---

## Limitations

The main limitation is how sensitive the results are to Match 8. Without that single 8-0 home win, both venue and opponent rank still show positive associations with goals scored, but neither remains statistically significant at the 5% level. With only 46 matches from one season, the sample size is small, which leads to fairly wide confidence intervals and makes the chi-squared goodness-of-fit test less reliable because the fitted counts are all under 5.

Treating final league position as a numerical variable also assumes a constant percentage increase in expected goals for every single place lower in the table, which may not hold evenly across the league, and final league rank is partly affected by each team's results against Ashford United. Finally, the model treats all matches as independent and does not include other match factors such as tactics, injuries or team form, so these findings should be read as associations rather than causal effects.
