# Q1. Which player characteristics are associated with injury during the season?

**Mao Mao · Exploratory analysis and model selection · 16 December 2026**

## Group report draft

For Ashford United, the question is whether previous injuries still distinguish players with different chances of injury when age and training intensity are taken into account. Of 620 players across 24 clubs, 115 (18.5%) were injured in 2023/24. The observed proportion rose from 10.8% (32/295) with no injuries in the previous three seasons to 42.9% (9/21) with four. The last estimate is imprecise. Injured players were older on average (26.3 versus 24.8 years).

We used binomial logistic regression because each player had a single yes/no injury outcome. Adding age and training load to injury history improved fit (likelihood-ratio χ² = 23.44, 2 df, p < 0.001). BMI and playing position together added little (χ² = 3.04, 4 df, p = 0.551). We considered total season minutes separately because injury itself can limit playing time.

A history-by-load interaction reduced AIC by only 0.43. Predictive performance was almost identical when we held out entire clubs. We therefore propose an additive model with previous injury count, age and training load. The associations describe this simulated season and cannot establish whether changing a player's training load would change their injury risk.

## Exploration

![Two plots of the observed proportion injured, with counts and 95% Wilson intervals for previous injuries and training load.](../outputs/final_project/Q1_injury/Mao_exploration.png)

**Figure 1. Current-season injury by previous injury count and weekly training load.** The dashed line marks the overall proportion. The intervals describe raw proportions under working independence. Each fraction gives the number injured out of the total in that category. Each player appears once in each panel.

Figure 1 shows a steady increase across previous injury counts. Training load is less clear. Levels 4 and 5 had similar injury proportions (25.9% and 25.7%), while only 20 players had a load score of 1. We checked the numerical scoring of load against a model giving each level its own effect.

Among goalkeepers, 17/62 (27.4%) were injured, compared with 34/216 (15.7%) defenders. This unadjusted difference motivated testing position as a whole. Mean BMI was similar for injured and uninjured players (23.42 and 23.54). All player IDs were unique, no data were missing and all models used the same 620 players.

## Selection evidence

We retained the prior count from 0 to 4 because a simple indicator for any injury would combine players with different histories. We assessed additions with nested likelihood-ratio tests and compared AIC on the same observations. For each comparison in Table 1, the null hypothesis sets all additional coefficients to zero. The alternative allows at least one to differ. These are exploratory tests under working independence.

**Table 1. Evidence for extending each smaller model.** Lower AIC favours the corresponding model. The additive model contains previous injury count, age in years and weekly training load scored 1 to 5.

| Smaller model | Additional terms or flexibility | AIC before → after | χ² (df) | p |
|---|---|---:|---:|---:|
| Previous injury count | Age and training load | 566.71 → 547.27 | 23.44 (2) | <0.001 |
| Additive | BMI and position | 547.27 → 552.23 | 3.04 (4) | 0.551 |
| Additive with BMI and position | Season minutes | 552.23 → 554.22 | 0.002 (1) | 0.964 |
| Additive | Separate effects for each injury count | 547.27 → 552.52 | 0.75 (3) | 0.861 |
| Additive | Separate effects for each load level | 547.27 → 549.08 | 4.19 (3) | 0.242 |
| Additive | Quadratic age term | 547.27 → 548.56 | 0.71 (1) | 0.400 |
| Additive | Previous injuries × training load | 547.27 → 546.84 | 2.43 (1) | 0.119 |

Removing history, age or load in turn worsened the additive fit (1 df each, p < 0.001, p < 0.001 and p = 0.0034, respectively). The more flexible specifications gave little evidence against using one linear term per predictor on the log-odds scale. Adding position to a model already including BMI gave p = 0.452. Adding BMI to a model already including position gave p = 0.582. We cannot rule out smaller associations with either variable.

The interaction asks whether the association per previous injury varies with training load. It had the lowest AIC of the 14 fits. To assess how much its small advantage mattered, we fitted the two competing formulas to 23 clubs at a time and scored the remaining club. Across all 24 held-out clubs, mean log loss per player was 0.442358 for the additive model and 0.442322 with the interaction (lower is better). This small difference offers little practical reason to complicate interpretation. This comparison uses the same season as model selection, so it is an internal sensitivity check.

## Model for joint review

The proposed formula is `injured ~ prev_injuries + age + training_load`, using the logit link and raw numerical units. A value of 1 means the player was injured. All three slopes stayed positive when each club was omitted in turn. For comparison, the coefficient file includes a club-clustered sensitivity calculation using club sums of the score contributions, the CR1 finite-sample multiplier and a t reference with 23 degrees of freedom. Its approximate intervals are conditional on model choice.

Mao and Ammar still need to reconcile the exact terms and coding before combining this section with the fit assessment, influence checks and interpretation. The earlier Week 4 diagnostics apply to the larger model with season minutes. They cannot be transferred to this proposed model.

## Reproducibility

From the repository root, run `source("code/final_project/Q1_Mao.R")` using R 4.0 or later. No additional packages are required. The script reads [the player data](../data/league_players.csv) and stores the proposed fit as `q1_mao`. The named list `fits` retains the alternative models, including `Expanded`, `Week4` and `Interaction`.

- [R script](../code/final_project/Q1_Mao.R) · [Statistical output](../outputs/final_project/Q1_injury/Mao_results.txt)
- [Player summaries](../outputs/final_project/Q1_injury/Mao_summary.csv) · [Injury counts, proportions and intervals](../outputs/final_project/Q1_injury/Mao_injury_rates.csv)
- [Formulas and AIC](../outputs/final_project/Q1_injury/Mao_models.csv) · [All likelihood-ratio tests](../outputs/final_project/Q1_injury/Mao_LRT.csv)
- [Club-level checks](../outputs/final_project/Q1_injury/Mao_by_club.csv) · [Coefficient comparison](../outputs/final_project/Q1_injury/Mao_coefficients.csv)
