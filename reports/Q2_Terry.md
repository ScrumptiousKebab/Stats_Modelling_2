**Q2: How are home advantage and opponent strength associated with the number of goals Ashford United scores?**

**_Group Report Draft_**

Across 46 matches, Ashford United scored an average of 0.87 more goals per match at home than away (1.74 versus 0.87). Ashford played each opponent once at home and once away, so the higher home average cannot be explained by facing weaker opposition at home. The eight-goal home match against the lowest-ranked opponent may be influential in estimating the relationship between goals scored and opponent rank.

As the number of goals scored per match is a non-negative count, we initially fitted an additive Poisson regression model with a log link to assess the association with each explanatory variable whilst accounting for the other:

Yᵢ ∼ Poisson(μᵢ): **_log(μᵢ) = β₀ + β₁Hᵢ + β₂Rᵢ_**

Here, μᵢ is the expected number of goals scored in match i, Hᵢ indicates venue (1 = home, 0 = away) and Rᵢ represents the opponent’s final league position (1 = highest). We treated opponent rank as numerical, assuming a constant percentage change in expected goals for each place lower in the league.

We then tested whether the relative home advantage varied with opponent rank. Including the interaction did not significantly improve model fit (likelihood-ratio χ² = 0.361, 1 df, p = 0.548). The additive model also had a lower AIC (133.43 versus 135.07). Removing either venue (p = 0.009) or opponent rank (p = 0.004) significantly worsened model fit, supporting the inclusion of both variables in the additive model.

**_Data and initial checks_**

The dataset contains 46 matches, equally split between home and away, with no missing values. Goals scored is a count variable, while home/away is categorical. Opponent rank records final league position.

**_Exploratory Analysis_**

Table 1: Summary statistics for goals scored by venue

| Measure  | Away (23 Matches) | Home (23 Matches) |
| -------- | ----------------- | ----------------- |
| Mean     | 0.87              | 1.74              |
| Median   | 1                 | 2                 |
| Variance | 0.75              | 2.93              |
| Range    | \[0,3\]           | \[0,8\]           |

Table 1 shows that Ashford United scored an average of 0.87 more goals per match at home than away. The median was also higher at home. Both findings suggest a positive marginal association between playing at home and goals scored, before accounting for opponent rank. Goals scored at Home also had greater variance than goals scored Away, with the variance exceeding the mean. This suggests possible overdispersion within the data and is something which will need checking after we introduce the explanatory variables.

Table 2: Frequency of Goals Scored Home & Away

| Goals Scored | Away | Home |
| ------------ | ---- | ---- |
| 0            | 9    | 5    |
| 1            | 9    | 6    |
| 2            | 4    | 7    |
| 3            | 1    | 4    |
| 8            | 0    | 1    |

Ashford failed to score in nine Away matches, compared to five Home matches. Scoring 2+ goals was also more common for Home matches, including a match in which they scored 8 goals. This stands out as an unusual observation in the data and the influence it has on the fitted model will later be assessed during the model diagnostics.

Figure 1: Goals scored against opponent (ranked by final league position), distinguishing home and away matches

<img width="252" height="146" alt="Opponent rank and venue plot" src="https://github.com/user-attachments/assets/b24f405a-299f-4806-8cda-e12428a8fb83" />

Ashford played each opponent once at home and once away, so the higher home average cannot be explained by facing weaker opposition at home. We can see in Figure 1 Home scoring is often greater than that of Away scoring against the same opponents. The relationship between goals and opponent rank isn't immediately clear here, with considerable variation in the graph.

We also see that the 8-goal home match occurred against the lowest ranked opponent, this observation therefore may be quite influential towards the estimated relationship between goals and opponent rank.

**_Model Identification_**

Due to the response variable (goals scored per match) being a non-negativepro count variable, we selected a Poisson regression model. The log link for the Poisson model ensures the expected number of goals is positive, while allowing us to explore the association between goals scored and the explanatory variables – fixture venue and final league position.

Let **_Yᵢ_** represent the number of goals scored by Ashford United in match **_i_**. We assume:

**_Yᵢ ∼ Poisson(μᵢ)_**

With the initial linear predictor:

**_log(μᵢ) = β₀ + β₁Hᵢ + β₂Rᵢ_**

Where:

- **_μᵢ_** is the expected number of goals scored in match **_i_**.
- **_Hᵢ_** = 1 for home matches and 0 for away matches (reference category).
- **_Rᵢ_** represents the opponent's final league position, with 1 being the highest placed. We treated opponent rank as numerical, assuming that each place lower an opponent finishes corresponds to the same percentage change in expected goals scored.

We initially fitted an additive model to explore the association between goals scored and each explanatory variable, whilst accounting for the other. As there is no interaction in this initial model it assumes the relative home advantage is constant regardless of league position.

The model also assumes that the observations are independent, and that the mean and variance of goals scored are equal once we have accounted for each explanatory variable. This assumption will later be assessed through checking for overdispersion in the model.

**_Model Selection_**

Table 3: Summary of initial additive Poisson regression model:

| Variable      | Estimate | Standard Error | Wald P-Value | Rate Ratio (Exponential of Estimate) |
| ------------- | -------- | -------------- | ------------ | ------------------------------------ |
| Intercept     | \-0.899  | 0.371          | 0.015        | \-                                   |
| Home          | 0.693    | 0.274          | 0.011        | 2.000                                |
| Opponent Rank | 0.054    | 0.019          | 0.005        | 1.056                                |

We can see in Table 3 that both explanatory variables are statistically significant at the 5% level.

We then added an interaction between venue and opponent rank to assess whether the relative home advantage varied depending on the strength of the opposition.

The linear predictor for the model including the interaction is given by:

**_log(μᵢ) = β₀ + β₁Hᵢ + β₂Rᵢ + β₃(Hᵢ × Rᵢ)_**

Where:

- **_β₃_** represents the interaction coefficient, allowing the relative home advantage to vary depending on opponent rank.

Model selection was carried out using likelihood ratio tests at the 5% significance level, with AIC used as a supporting criterion. We initially compared the additive model with the model including the interaction, testing the following hypotheses:

- **_H₀: β₃ = 0_** (No interaction between venue and opponent rank).
- **_H₁: β₃ ≠ 0_** (An interaction exists between venue and opponent rank).

The likelihood ratio test (χ² = 0.361, 1 df, p = 0.548) showed that including the interaction did not significantly improve model fit. We therefore fail to reject H₀ at the 5% significance level. This means we do not include the interaction and return back to the initial additive model. The additive model also had a lower AIC (133.43 compared to 135.07), further supporting the removal of the interaction.

We then carried out further likelihood ratio tests, removing each explanatory variable individually from the additive model to assess whether its removal significantly worsened model fit.

Table 4: Likelihood ratio tests for the removal of each explanatory variable

| Variable Removed           | Residual Deviance | AIC    | LRT   | Degrees of Freedom | P-Value |
| -------------------------- | ----------------- | ------ | ----- | ------------------ | ------- |
| None (Full Additive Model) | 49.785            | 133.43 | \-    | \-                 | \-      |
| Home/Away                  | 56.580            | 138.23 | 6.796 | 1                  | 0.009   |
| Opponent Rank              | 58.048            | 139.70 | 8.263 | 1                  | 0.004   |

Table 4 shows removing the venue variable or opponent rank variable significantly worsens the fit of the model at the 5% significance level, therefore supporting the inclusion of both variables in the model.

Therefore, the resulting fitted model is given by:

**_log(μᵢ) = -0.89880 + 0.69315Hᵢ + 0.05435Rᵢ_**
