
# Who Did What


## Lefteris Panayiotis - Week 2: Normal Linear Regression
For Week 2, I worked on exploring the datasets and the relationships between variables within the datasets, and applied a linear model to two of the variables.

- Looked through both datasets and checked/classified the variables.
- Produced summary statistics for both of the datasets
- Produced plots looking at the distributions of each variable individually, and then where applicable looked at distributions of two linked variables .
- Fitted a linear model exploring the relationship between BMI & age.
- Interpreted the results of the linear model through both plots and summary statistics to draw a conclusion regarding the validity of a linear model between these two variables

**Files:**  


## Mikael Garayev - Week 3: Introduction to GLMs

For Week 3, I worked on exploring the datasets and applying the GLM methods from the practical.

- Looked through both datasets and checked the variables, summary statistics and missing values.
- Identified possible response variables for Gaussian, binomial and Poisson GLMs.
- Fitted a Poisson GLM using goals scored and opponent rank.
- Worked through the IWLS calculation from Question 3 and compared it with R's `glm()` function.
- Produced graphs and saved the results so they could be viewed on GitHub.

**Files:** `code/week3_Mikael.R` and `outputs/week3/`


## Mao Mao - Week 4: Binomial Regression

For Week 4, I worked on fitting and interpreting binomial logistic regression models using the player dataset.

- Checked the player dataset and examined the binary response variable injured.
- Explored the relationship between previous injuries and current-season injury status.
- Fitted a binomial logistic regression model using prev_injuries as the explanatory variable.
- Fitted an adjusted model including age, minutes played, training load, BMI and playing position.
- Interpreted the estimated coefficients, odds ratios, confidence intervals and p-values.
- Compared the models using AIC and a likelihood ratio test.
- Started documenting the findings and identifying further model diagnostic checks.

**Files** `code/week4_Mao.R` and `outputs/week4`

## Ammar Islam - Week 5: Residuals and Diagnostics

For Week 5, I worked on residuals and diagnostics for the binomial logistics regression model.

- Ran Deviance/Residual diagnostics, the deviance GOF test, Leverage, Cook's Distance and a sensitivity refit
- Flagged the key limitation specific to this model: injured is ungrouped binary data with continuous predictors, so per the diagnostics lecture notes (Agresti) the GOF p-values and residual plot shape as evidence of fit the way they could for grouped data
- Identified that all 28 flagged residuals ([r] >2) are injred players the model gaver a low fitted probability, i.e a systematic under-prediction of the minority class rather rthan isolated outliers; no single dominant influential point


## Shajesh Jeyashanker - Week 6: Poisson Regression

For Week 6, I worked on identifying count outcomes in the datasets and fitting Poisson regression models to them.

- Reviewed both datasets and selected goals_scored and prev_injuries as appropriate count response variables.
- Fitted Poisson GLMs for both variables, including testing a square-root link function alongside the default log link.   
- Performed parsimonious model selection using the difference in deviances test.   
- Conducted goodness-of-fit tests by comparing residual deviances to a Chi-square distribution to check for potential overdispersion.   
- Produced the standard diagnostic plots (residuals vs fitted, QQ-plots, Cook's distances, and leverage) to assess model fit.   
- Implemented relative file paths in the R script to ensure the code runs seamlessly across the group's shared workspace.


## Mao Mao - Week 9: Contingency Tables II

For Week 9, I revisited the injury question from Week 4 to see whether the association with previous injuries held within each playing position.

- Compared the numbers and percentages injured among players with and without a previous injury in the last three seasons.
- Constructed a 2 × 2 × 4 table by playing position and calculated odds ratios with 95% confidence intervals.
- Compared three log-linear models to check whether one odds ratio could summarise the association across positions.
- Reported the Mantel–Haenszel estimate, plotted the results and discussed the uncertainty for goalkeepers.


## Lefteris Panayiotis - Week 10: Ordinal Regression
For Week 10, I explored how home/away status and opponent rank were related to match results, using an ordinal regression model.

- Created an ordered match result variable: Loss, Draw and Win.
- Fitted a proportional odds model using home/away status and opponent rank.
- Interpreted the model coefficients and odds ratios to understand their relationship with match results.
- Tested an interaction between home/away status and opponent rank, retaining the simpler model based on the likelihood-ratio test and AIC.
- Checked the proportional odds assumption by comparing coefficients from separate binary logistic models, noting some differences.
- Calculated predicted probabilities of losing, drawing and winning for different home/away and opponent rank combinations, and summarised the key findings.


## Final Group Project - Q3: Player Minutes Played

**Mikael Garayev**

For the final project, I was responsible for the analysis of how playing position and training load are associated with players' total minutes played.

- Explored the player dataset, including summary statistics and visualisations of minutes played across playing positions and training-load levels.
- Developed and fitted multiple linear regression models to investigate the relationship between minutes played, playing position and training load.
- Compared alternative model specifications, including separate predictors, an additive model, interaction effects and alternative treatments of training load.
- Carried out model selection using partial F-tests and AIC, and investigated whether additional variables such as age, BMI and previous injuries improved the model.
- Examined model assumptions and fit using residual plots, normality and heteroscedasticity tests, and influence diagnostics.
- Investigated the effect of influential observations and players at the maximum observed playing time through sensitivity analyses.
- Calculated coefficient estimates, 95% confidence intervals and club-clustered standard errors to account for potential dependence between players at the same club.
- Interpreted the findings, considered the limitations of the analysis and prepared the written Q3 analysis and supporting technical notes.

**Files:**
- `code/final_project/Q3_Mikael.R`
- `reports/Q3_Mikael.md`
- `reports/Q3_technical_notes.md`
- `outputs/final_project/Q3_minutes/`

## Final Group Project - Q2: Ashford United Goals Scored (Diagnostics and Interpretation)
Shajesh Jeyashanker

For the final project, I was responsible for the diagnostics, model checking, alternative model comparisons and interpretation for Q2. This was followed on from Terry's exploratory analysis and selected additive Poisson model.

- Refitted the selected additive Poisson regression model in a self-contained R script using relative file paths.
- Assessed overall goodness of fit and checked for overdispersion using the residual deviance test, fitted-count checks and the Pearson dispersion estimate.
- Examined model assumptions and identified unusual observations using standardised deviance residuals, leverages, Cook's distances and diagnostic plots.
- Investigated the influence of the 8-goal home match (Match 8) through a sensitivity analysis refitting the model without that observation.
- Fitted and compared alternative count models (quasi-Poisson and Negative Binomial) using F-tests and AIC to confirm whether an overdispersed model was needed.
- Calculated scoring-rate ratios and 95% profile-likelihood confidence intervals, including a 10-place opponent-rank comparison, and formatted the results table.
- Interpreted the findings in context, discussed the limitations of the analysis and prepared the written Q2 continuation and supporting decision notes.

**Files:** 
- `code/Q2_Shajesh.R`
- `Q2_Shajesh.md`
- `outputs/Q2_diagnostics.png`
