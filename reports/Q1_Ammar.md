# Q1: Player Injury Risk — Model Fit, Diagnostics and Interpretation (Ammar)

*Mao's exploratory analysis and model selection are covered in `Q1_Mao.md`. This document covers model fit, residuals, influential observations, club-level grouping, and odds ratios/confidence intervals.*

**All of Mao's reported figures above were verified directly against `league_players.csv` and match exactly.** The proposed final model is therefore:

```r
final_model <- glm(injured ~ prev_injuries + age + training_load,
                    data = players, family = binomial(link = "logit"))
```

Everything below is recalculated on this model. 

### Why only three predictors?
Because the statistical evidence doesn't support more: BMI and position don't improve fit once the three retained variables are in the model, and season minutes is additionally awkward to interpret causally (injury can shorten playing time, so it's as much a consequence of injury as a predictor of it) — Mao's report flags this reasoning, and it matches the testing.

## 1. Introduction

My responsibility: assess whether the final model is adequate, check residuals and influence diagnostics, consider club-level grouping, and translate coefficients into odds ratios with confidence intervals.

## 2. Model assessed

`injured ~ prev_injuries + age + training_load` — binomial, logit link, 620 players, 115 injured, no missing values, same sample Mao used.

## 3. Model fit and assumptions

- `injured` is 0/1 — binomial logistic regression is the correct family.
- Residual deviance: 539.27 on 616 df (matches Mao's reported 547.27 AIC exactly: 539.27 + 2×4 = 547.27).
- Deviance GOF p = 0.988; Pearson GOF: χ² = 656.0, p = 0.128.
- **Caveat, as before**: `injured` is ungrouped binary data with a continuous predictor (age), so most covariate patterns are unique. Per the Week 4 lecture notes (Agresti), the deviance is "completely uninformative about model fit" in this situation. These GOF numbers are reported because they're asked for, not as proof of fit.
- The model1→final_model LRT (χ² = 23.44, 2 df, p < 0.001) is not subject to this caveat and is solid evidence the two added predictors matter.

## 4. Residual analysis

- Deviance residuals: −1.53 to 2.53 (confirmed in R; close to, but not identical to, the six-predictor model's range — expected, since it's a different fit on overlapping but not identical predictors).
- **26 of 620 players (4.2%) have |standardised deviance residual| > 2** (down slightly from 28 in the six-predictor model — two fewer because the simpler model fits comparably well with fewer parameters). As before, **every flagged player was actually injured but given a low fitted probability** (mostly 0.04–0.14). This suggests the model **struggles to identify some injured players** rather than that those observations are erroneous — it's a limitation of the model's discriminative ability for this subgroup, not evidence of bad data.
- Residuals-vs-fitted and Pearson-vs-fitted plots. 

## 5. Influential observations

- Leverage: mean = p/n = 0.00645 (4 parameters / 620 players) exactly, confirming the hat matrix. Highest leverage ≈ 0.030 (a 30-year-old player with 4 previous injuries and load 2) — not extreme.
- Cook's distance: maximum ≈ 0.0255, shared by two players (rows 238 and 281 — both load-1, age-22, zero-prior-injury players who were nonetheless injured). 51/620 clear the "4/n" rule of thumb — expected at this n, not a concern on its own.
- **Refitting without the five highest-Cook's-distance players moves the coefficients more than expected** (confirmed in R): `training_load` rises from 0.320 to 0.420 (+31% relative), `age` from 0.105 to 0.130 (+23%), `prev_injuries` from 0.511 to 0.565 (+10%) — all three in the same direction, all remaining clearly significant. This is worth reporting honestly rather than glossed over: no *single* observation dominates (consistent with the small individual Cook's distances), but the five highest-Cook's-D players collectively are pulling the fitted slopes down somewhat, because they're exactly the kind of "surprising" injury (low prior injury count, lower training load) the model otherwise under-predicts. **Still no reason to exclude them** — they're genuine players, not data errors — but the final report should state the coefficients as estimated on the full sample and flag this sensitivity as a limitation (see Section 8), rather than imply the estimates are rock-solid to the last observation.

## 6. Club-level considerations

- Injury rates by club range from 8.3% (Moorfield FC and Penwick Rangers, tied) to 44.4% (**Grantwick FC**, the clear outlier — the next-highest club is 28.0%, so Grantwick FC sits well above the rest of the distribution, not just at the top of a smooth spread) — unchanged from before, since this is a property of the raw data, not the model.
- Adding `team` as a fixed effect: deviance drops from 539.27 to 518.39 (23 extra parameters), **not significant** (LRT χ² = 20.88, df = 23, p = 0.588); AIC strongly prefers the simpler model (547.27 vs 572.39 with club added).
- **Important distinction, as instructed**: a non-significant fixed-effects comparison does **not prove** players within a club are statistically independent. It only indicates that this comparison did not find sufficient evidence that adding club improves the model — a different test, more data, or a properly specified random-effects model could still detect dependence this comparison missed.

### Reviewing Mao's club-clustered (CR1) sensitivity check


| Term | Model-based SE | Club-clustered SE | Ratio |
|---|---:|---:|---:|
| (Intercept) | 0.859 | 0.933 | 1.09 |
| prev_injuries | 0.091 | 0.096 | 1.05 |
| age | 0.029 | 0.031 | 1.06 |
| training_load | 0.110 | 0.121 | 1.10 |

The club-clustered SEs are only 5–10% larger than the model-based ones — consistent with the fixed-effect test above finding no significant club effect. **Both lines of evidence point the same way**: club-level clustering is not a material concern for this model's standard errors.


## 7. Odds ratios and 95% confidence intervals

*Coefficients are on the log-odds scale; exponentiating gives the odds ratio (OR) — a multiplicative change in the odds of injury, not a direct change in probability.*

| Variable | Coefficient | SE | p-value | Odds ratio | 95% CI (profile-likelihood) |
|---|---:|---:|---:|---:|---:|
| (Intercept) | −5.789 | 0.859 | <0.001 | 0.0031 | (0.0005, 0.0158) |
| prev_injuries | 0.511 | 0.091 | <0.001 | **1.667** | (1.396, 1.997) |
| age | 0.105 | 0.029 | <0.001 | **1.111** | (1.050, 1.177) |
| training_load | 0.320 | 0.110 | 0.004 | **1.377** | (1.111, 1.714) |


**Interpretation:**
- **Previous injuries**: each additional prior injury is associated with the odds of current-season injury being multiplied by about 1.67 (a 67% increase), holding age and training load constant. This is the largest effect and the clearest finding.
- **Age**: each additional year is associated with about an 11% increase in the odds of injury, holding the other two variables constant.
- **Training load**: each one-point increase on the 1–5 scale is associated with about a 38% increase in the odds of injury, holding the other two variables constant.
- All are **adjusted associations**, not causal claims — e.g. we cannot say increasing a player's training load *causes* more injuries from this observational data alone; players might also be assigned higher loads *because* coaches judge them durable, which would work in the opposite causal direction.
- Odds and probability are not the same thing: an OR of 1.67 means the *odds* are 67% higher, not the probability — the probability change depends on the baseline risk (e.g. going from a 10% to a 15.6% probability is a much bigger jump in relative terms than going from 40% to 47.3%, even though both reflect the same OR).

## 8. Limitations

- GOF statistics remain structurally unreliable for this response type (Section 3).
- The model systematically under-predicts injury among players who look low-risk (Section 4) — a genuine limitation, not a data error.
- **Coefficient estimates are somewhat sensitive to a handful of "surprising" injury cases**: excluding the 5 highest-Cook's-distance players shifts `training_load` by +31%, `age` by +23%, and `prev_injuries` by +10% (Section 5, confirmed in R). Direction and significance are unchanged, but this means the precise odds-ratio values in Section 7 should be presented as estimates from this particular sample, not treated as fixed quantities — a different season's data could plausibly give somewhat different magnitudes.
- Club-level clustering was checked two ways (fixed-effect LRT and CR1 clustered SEs) and found not to materially matter here, but neither approach *proves* independence, and a formal mixed-effects model remains the statistically ideal (if not-yet-taught) solution.
- The interaction term Mao considered (prev_injuries × training_load) was not included in the final model despite a marginally lower AIC, since its predictive advantage was negligible — worth a one-line mention in the report as a considered-and-rejected alternative, not a silent omission.

## 9. Conclusion

The final additive model finds previous injury count, age, and training load all significantly associated with current-season injury risk (all three 95% CIs exclude 1). Diagnostics show no single influential observation and no evidence that club membership materially affects the standard errors or fit, though this doesn't rule out clustering effects too subtle to detect at this sample size. The model's main limitation is a systematic under-prediction of injury among players with a low-risk profile on paper, worth stating plainly in the report's limitations section.

