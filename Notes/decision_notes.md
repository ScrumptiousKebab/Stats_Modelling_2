
# Decision Notes

## Week 3 - Introduction to GLMs
**Mikael Garayev | 17 October 2026**

### Initial exploration

I started by looking through both datasets to understand the variables and which ones might be suitable for different GLMs.

I considered three possible response variables:

- **BMI:** Gaussian model, since BMI is continuous.
- **Injured:** Binomial model, since it is either 0 or 1.
- **Goals scored:** Poisson model, since it is count data.

### Model choice

I decided to focus on goals scored against opponent rank because this was closest to Question 3 of the Week 3 practical.

I used a **Poisson GLM** with goals scored as the response and opponent rank as the explanatory variable.

For the IWLS calculation, I noticed that some matches had zero goals. Using the starting values from the practical would involve taking `log(0)`, so I used the overall mean number of goals instead.

### Observations

A few things I noticed:

- The variance of goals scored was higher than the mean, which could suggest overdispersion.
- One match had 8 goals, which might be worth checking during diagnostics.
- Opponent rank appeared to have a positive relationship with goals scored.

### Next steps

I kept all observations for now rather than removing any matches. The model still needs further diagnostic checks to see how well it fits the data.

These are just initial findings from Week 3, not a final model selection for the group project.



## Week 4 - Binomial Regression
**Mao Mao | 22 October 2026**

### Initial exploration

I started by reviewing the player dataset to identify a suitable binary response variable for binomial regression.

I focused on the injured variable, where 1 indicates that a player experienced an injury during the current season and 0 indicates otherwise.

The dataset contained 620 players, including 115 players who were injured during the season. There were no missing values in the dataset.

### Model choice

I decided to use binomial logistic regression because the response variable injured is binary.

I first fitted a model using prev_injuries as the explanatory variable to investigate whether previous injury history was associated with current-season injury status.

I then fitted an adjusted model including age, minutes_played, training_load, bmi and position to examine whether the association remained after accounting for these additional variables.

### Observations

A few things I noticed:

- The observed proportion of injured players increased with the number of previous injuries.
- In the initial model, prev_injuries had a positive estimated coefficient.
- The association between prev_injuries and current-season injury status remained statistically significant in the adjusted model.
- Age and training load were also positively associated with current-season injury status in the adjusted model.
- The AIC was lower for the adjusted model than for the initial model, suggesting an improvement in model fit.

These findings indicate statistical associations rather than causal relationships.

### Next steps

I will check the model output and diagnostic plots to assess whether the fitted models are reasonable.

I will also save the R code and relevant outputs in the shared workspace, including the model summaries, odds ratios, confidence intervals and model comparison results.

Finally, I will document any further modelling decisions and discuss the findings with the group before the final report is completed.

These are my current findings from Week 4 and should not be treated as the group's final model selection.

## Week 5 Residuals and Diagnostics
**Ammar Islam**

## Decision 1 — Which model, and why type = "deviance" is specified explicitly

Checked model2 (injured ~ prev_injuries + age + minutes_played + training_load + bmi + position), the richer of Mao Mao's two models, since model1 is nested inside it.
rstandard(model2, type = "deviance") was called with the type given explicitly from the start, learning from Decision 3 above (the Pearson-vs-deviance default mismatch on the Week 3 model). Confirmed by running in actual R: output matched a Python replication exactly.


## Decision 2 — Goodness-of-fit numbers reported, but flagged as unreliable for this model

Deviance GOF p = 0.987, Pearson GOF p = 0.076 (both computed and reported, since the brief asks for them).
Decision: flag both as unreliable rather than cited as evidence the model fits. injured is ungrouped binary data (one row per player) with continuous predictors (age, minutes_played, bmi), so almost every covariate pattern is unique — exactly the situation the Week 4 lecture notes (citing Agresti) warn makes "the deviance... completely uninformative about model fit." The residual-vs-fitted and Pearson-vs-fitted plots show the matching "two parallel lines of dots" artefact the notes describe, which shouldn't be read as an extra pattern.
The model1-vs-model2 likelihood ratio test is not subject to this caveat and can be cited normally (stat = 26.49, df = 7, p = 0.0004 — confirmed in R).


## Decision 3 — Residual/influence findings: no single dominant point, but a systematic pattern

28 of 620 players (4.5%) have |standardised deviance residual| > 2 — confirmed in R to match exactly, row-by-row.
All 28 are players who were injured but were given a low fitted probability (mostly 0.03–0.14) — a systematic under-prediction of the minority class, not a handful of unrelated outliers.
Cook's distance has no standout point (max ≈ 0.025) — unlike the Week 3 Poisson model's match 8, nothing here is individually influential in that sense, even though 54/620 clear the crude "4/n" rule of thumb (expected at this sample size, not itself a red flag).
Decision: report the 28-case pattern as a genuine limitation of model2 (it under-predicts injuries for younger/lower-training-load players specifically), rather than investigating or removing individual rows — there's no single row to investigate the way there was for the Poisson model's match 8.


## Week 6 - Poisson Regression
**Shajesh Jeyashanker | 12 November 2026**

## Initial Exploration

I started by reviewing both datasets to identify natural count outcomes suitable for Poisson regression. In the matches dataset, goals_scored is a count of events. In the players dataset, prev_injuries is also a clear example of count data.

## Model choice 

I used a Poisson GLM for both response variables. For the match data, I modelled goals_scored against home_away and opponent_rank. 

I also fitted a second version using a square-root link function, as demonstrated in the Week 6 AIDS cases practical, to see if it provided a better fit than the default log link. 

For the player data, I fitted a model for prev_injuries testing the explanatory effects of age, training_load, and position.

## Observations

A few things I noticed:

• I used the drop1 function with a Chi-square test to check if any variables could be dropped to form a more parsimonious model, following the hierarchy principle.

• I conducted a goodness-of-fit test by comparing the residual deviance to a Chi-square distribution.

• If the goodness-of-fit p-value is very small, it suggests the Poisson model doesn't fit the data well and might suffer from overdispersion (greater variance than expected), similar to what we saw with the Galapagos tortoise dataset.

## Next steps

I checked the standard diagnostic plots, including residuals vs fitted values to look for lack of fit, and Cook’s distances to check for influential observations.

If there is evidence of overdispersion, we may need to adjust our approach by using a quasipoisson family or a negative binomial model later in the project. 

I will upload my R script to the group’s shared workspace and document my variable choices in our decision-notes file. 
These are my current exploratory findings from Week 6 and should not be treated as the group's final model selection.


## Week 9 - Contingency Tables II
**Mao Mao | 16 December 2026**

### Choice of variables

I returned to the Week 4 injury question. I grouped the number of injuries in the three previous seasons into none and at least one. This gives a clear comparison within each playing position and avoids splitting small groups of players across five injury counts. I kept the original counts in the output because the binary comparison loses information about repeated injuries.

### Comparing positions

I used playing position as the third variable because injury proportions could differ by role. I fitted three log-linear models to the cell counts. Adding a common association between previous and current injury improved the fit over conditional independence (G² = 24.46, 1 df, p < 0.001). Allowing this association to vary by position gave little further improvement (G² = 2.38, 3 df, p = 0.497). The minimum fitted count under the common association model was 5.80.

### Decision

I reported a common Mantel–Haenszel odds ratio of 2.94 (95% CI 1.88–4.61) alongside the four position-specific estimates. I kept the separate intervals visible because the goalkeeper estimate was imprecise. This comparison adjusts for position only. The final Q1 analysis can still use the original injury count and examine other player characteristics.

