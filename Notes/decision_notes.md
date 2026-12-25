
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



## Final Project - Q3: Player Minutes Played

**Mikael Garayev**

### Research question and initial exploration

The group allocated Q3 to investigate the extent to which playing position and training load explain differences in players' total season minutes.

I used the player dataset, containing 620 observations across 24 clubs. Minutes played was selected as the response variable, with playing position and training load as the main explanatory variables.

Exploratory analysis showed differences in average minutes across playing positions and an increasing pattern in average minutes across training-load scores. This supported investigating both variables together.

### Decision 1 - Choice of model

I chose multiple linear regression because minutes played is a quantitative response variable.

Playing position was treated as a categorical variable, with defenders as the reference category. Training load was entered as a numerical predictor and centred at 3, making the intercept the estimated mean minutes for a defender with a training-load score of 3.

### Decision 2 - Additive model versus alternative specifications

I initially compared models containing position alone, training load alone and both predictors together.

The additive model was retained because both predictors improved the model:
- Adding position to training load: F(3, 615) = 66.87, p < 0.001.
- Adding training load to position: F(1, 615) = 34.99, p < 0.001.

I also investigated whether the relationship varied across playing positions by adding an interaction. This did not provide sufficient evidence of improvement (F(3, 612) = 1.62, p = 0.184).

Treating training load as a categorical variable rather than a numerical score also did not improve the model (p = 0.750).

Adding age, BMI and previous injuries did not provide sufficient evidence of additional explanatory value (p = 0.910).

The additive model had the lowest AIC among the main specifications considered (9,707.76, compared with 9,708.85 for the interaction model). I therefore retained the simpler additive specification.

### Decision 3 - Club-level dependence

Players are grouped within clubs, so I investigated whether allowing for potential within-club dependence affected the inference.

I calculated club-clustered standard errors and confidence intervals using a CR1 correction and a t-reference distribution with 23 degrees of freedom.

The clustered Wald tests supported the same overall model-selection conclusions. I retained the additive model but reported club-clustered confidence intervals in the final analysis.

### Decision 4 - Model diagnostics and influential observations

I assessed model fit using residual plots, a Shapiro-Wilk test, a studentized Breusch-Pagan test and Cook's distances.

The Shapiro-Wilk test (p = 0.512) and Breusch-Pagan test (p = 0.168) provided no strong evidence against normality or constant variance, although these tests do not prove that the assumptions hold.

The largest Cook's distance was approximately 0.0277 (observation 531). Although 28 observations exceeded the 4/n screening threshold, there was no reason to automatically remove these observations.

I carried out a sensitivity analysis excluding the most influential observation. The main conclusions changed very little, so I retained it in the primary analysis.

### Decision 5 - Maximum observed playing time

I identified 16 players with the maximum observed season minutes of 3,960, including 12 goalkeepers.

Removing these observations reduced the estimated goalkeeper contrast from approximately 578 to 452 minutes.

I decided to retain all observations in the main model because the maximum was observed in the data, rather than being a confirmed data error. However, I highlighted the sensitivity of the goalkeeper estimate as a limitation.

### Final model and interpretation

The final additive model was:

minutes played = 2696.70 - 621.74(FWD) + 578.47(GK) - 321.57(MID) + 143.54(training load - 3).

The model explained approximately 28.0% of the variation in minutes played (adjusted R-squared = 27.5%).

At the same training-load score, forwards and midfielders played fewer minutes than defenders, while goalkeepers played more. A one-point increase in training load was associated with approximately 144 additional minutes.

These results describe statistical associations rather than causal effects. The analysis also leaves a substantial proportion of variation unexplained, and the timing of training load relative to playing time is unknown.


## Final Project - Q2: Diagnostics, Model Checking and Interpretation (Goals Scored)
**Shajesh Jeyashanker**

### Research question and starting point
Q2 investigates how home advantage and opponent strength are associated with the number of goals Ashford United scores, using the 46-match dataset. Following on from Terry's exploratory analysis and model selection, I started from the selected additive Poisson regression model with a log link, with venue (away as the reference category) and opponent rank (treated as numerical) as the explanatory variables. My role was to assess goodness of fit and overdispersion, check residuals and influential observations (especially the 8-goal match), test alternative count models, and produce the rate ratios, confidence intervals, interpretation and limitations.

### Decision 1 - Goodness of fit and overdispersion
I checked overall fit by comparing the residual deviance (49.785) against a chi-squared distribution with 43 degrees of freedom, which gave p = 0.221 and no evidence of lack of fit at the 5% level. Because all fitted goal counts were below 5 (ranging from 0.43 to 3.00), the chi-squared approximation is less reliable here, so I did not rely on this test alone.

Terry's exploratory summary showed that the sample variance of goals scored at home (2.93) was larger than the mean (1.74), suggesting possible overdispersion. Once venue and opponent rank were included in the model, the Pearson dispersion estimate was phi = 0.990. Since this is very close to 1, there was no evidence of overdispersion in the fitted model.

### Decision 2 - Alternative count models
To confirm whether an overdispersed count model was needed, I fitted both a quasi-Poisson model and a Negative Binomial model with the same predictors.
- The quasi-Poisson model estimated a dispersion parameter of 0.990, leaving the rate ratios unchanged and producing almost identical 95% confidence intervals (Home: 2.00, 95% CI 1.19 to 3.48; opponent rank: 1.056, 95% CI 1.017 to 1.098), with both predictors still significant under F-tests (venue p = 0.020; opponent rank p = 0.011).
- The Negative Binomial model gave very similar estimates (Home = 0.691, opponent rank = 0.054), with a large and poorly estimated dispersion parameter (theta = 34, SE = 144) and a higher AIC than the Poisson model (135.37 compared with 133.43).

Because neither alternative improved fit or changed the conclusions, I retained the simpler standard additive Poisson model.

### Decision 3 - Residual diagnostics and flagged matches
I assessed model assumptions using standardised deviance residuals, leverages and Cook's distances, alongside diagnostic plots (residuals vs fitted, Normal Q-Q, Cook's distance and residuals vs leverage). The residuals vs fitted plot showed no clear curvature or funnelling, and the Normal Q-Q plot looked reasonable for small discrete counts apart from the upper tail.

Using standard screening thresholds (|standardised residual| > 2, leverage > 2p/n = 0.130, and Cook's distance > 4/n = 0.087), three matches were flagged:
- Match 7 (Home vs rank 18, 0 goals scored) had a moderately large negative residual (-2.15), but low leverage (0.060) and low Cook's distance (0.049).
- Match 10 (Home vs rank 23, 2 goals scored) had slightly elevated leverage (0.136), but a small residual (-0.57) and negligible Cook's distance (0.015).

Neither Match 7 nor Match 10 had any meaningful impact on the fitted model, so both were kept without further adjustment.

### Decision 4 - Handling the 8-goal match (Match 8)
Match 8 (the 8-0 home win against the 24th-ranked opponent, fitted = 3.00) stood out across all influence measures, with the largest standardised deviance residual (2.61), highest leverage (0.162), and a Cook's distance of 0.639 (well above 0.087).

I carried out a sensitivity analysis by refitting the additive Poisson model without Match 8 (n = 45). Excluding it reduced the residual deviance to 42.387 on 42 degrees of freedom (p = 0.454) and lowered phi to 0.777. Both effects became smaller and were no longer significant at the 5% level:
- Home (vs Away): rate ratio fell from 2.00 to 1.71 (95% CI: 0.98 to 3.03; LRT p = 0.058).
- Opponent rank (per 1 place lower): rate ratio fell from 1.056 to 1.034 (95% CI: 0.993 to 1.078; LRT p = 0.102).

I decided to retain Match 8 in the primary model because it is a genuine match result rather than a data error, but I highlighted the sensitivity of both estimates to this fixture as a key limitation.

### Final model and interpretation
The final additive Poisson model was:
log(mu) = -0.899 + 0.693(Home) + 0.054(opponent rank).

Holding opponent rank constant, playing at home was associated with an expected scoring rate 2.00 times higher than playing away (95% profile-likelihood CI: 1.18 to 3.49; LRT p = 0.009). Holding venue constant, each one-place drop in opponent league position was associated with a 5.6% increase in expected goals scored (rate ratio = 1.056, 95% CI: 1.017 to 1.098; LRT p = 0.004), which corresponds to a 1.72 times higher expected scoring rate against an opponent 10 places lower in the table (95% CI: 1.19 to 2.54).

These results describe statistical associations rather than causal effects. Key limitations are the sensitivity of both effects to Match 8, the small sample size (46 matches) leading to wide confidence intervals and small fitted counts, the linear assumption on opponent rank, and omitted match-level factors such as tactics, injuries and team form.
