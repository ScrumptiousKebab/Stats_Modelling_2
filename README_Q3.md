# Q3: Playing position, training load and season minutes

## Run the analysis

Place the `code/`, `outputs/` and `reports/` folders into the existing repository, alongside `data/league_players.csv`. Do not replace the group's existing README or earlier weekly work. From the repository root in RStudio, run:

```r
source("code/final_project/Q3_Mikael.R")
```

The script uses base R only and writes all analysis outputs to `outputs/final_project/Q3_minutes/`, including `R_results.txt` with session information. Check the results before merging the report. The accompanying numerical and graphical outputs were independently calculated in Python and are previews. R is unavailable in the preparation environment, so execution and verification in RStudio are still required. Running the script overwrites the preview files with the corresponding R-generated results; keep `verification_results.txt` separately as a verification record.

## What to use in the report

`reports/Q3_Mikael.md` is a concise section for the four-page group report. Renumber its table during integration and check the final page count. The coefficient table uses club-clustered confidence intervals, as do the two fitted-results plots. The coefficient plot is an optional alternative to the table. Exploratory and diagnostic plots and the CSV files are supporting evidence in the workspace, not all required in the report.

## Model decisions and limitations

- Position is a categorical predictor; defenders are the reference group. Training load is an ordered score, centred at 3 for interpretation. A five-level factor model tests whether the straight-line assumption is adequate.
- Nested partial F-tests at 5% guide selection; AIC is a secondary criterion. The additive model is preferred. The interaction is plausible but weakly supported (AIC difference about 1.1), not ruled out.
- Club-clustered CR1 confidence intervals and approximate Wald F tests with 23 denominator degrees of freedom account for potential within-club dependence. The standard partial F-tests and residual tests assume conventional independent errors. The clustered checks corroborate the substantive selection decisions, not the independence assumption.
- Club fixed effects assess whether the principal estimates change when comparing players within clubs. The same primary associations remain. The covariance estimator assumes independent clubs and may be imprecise with only 24 clusters.
- Current-season injury is excluded from the main model because its temporal relationship with playing time is unknown. Age, BMI and prior injuries were considered jointly, not claimed to be irrelevant in general.
- The observed maximum of 3,960 minutes is not a documented censoring threshold. All valid observations remain in the main fit; omission is a sensitivity exercise, not a cleaning rule.
- The model estimates group mean differences, not individual prediction accuracy or causal effects. R² measures in-sample explanatory power.

## Contribution and verification record

AI assistance was used to prepare and revise the analysis, which is permitted under the project brief. The student must run the R code, review the assumptions, check the results and record their actual decisions and contributions in the shared workspace. Keep this record for the required AI-use reflection; do not claim the code or analysis was produced independently of assistance.
