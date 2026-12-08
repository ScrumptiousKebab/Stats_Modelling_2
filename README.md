# MTH6134 Statistical Modelling II
## Group Project 2026/27

Official deadline: 6 January 2027, 23:59.

This repository is our shared workspace for the
Statistical Modelling II group project. All code,
plots, results, written findings and analytical
decisions should be stored here.

## 1. Research Questions and Allocations

### Q1 - Player Injury Risk

Which player characteristics are associated with
the risk of injury during the season?

Dataset: league_players.csv
Method: Binomial logistic regression

Mao:
- Exploratory analysis and summary statistics
- Relevant plots
- Initial model fitting and justification
- Model selection

Ammar:
- Model diagnostics and goodness of fit
- Residuals and influential observations
- Odds ratios and 95% confidence intervals
- Interpretation and limitations

Mao and Ammar should jointly agree on the final
model and ensure their results are consistent.

### Q2 - Goals Scored

How are home advantage and opponent strength
associated with the number of goals Ashford
United scores?

Dataset: ashford_matches.csv
Method: Poisson regression

Terry:
- Exploratory analysis and summary statistics
- Relevant plots
- Initial model fitting and justification
- Model selection

Shajesh:
- Model diagnostics and goodness of fit
- Overdispersion and influential observations
- Alternative models if necessary
- Scoring-rate ratios and confidence intervals
- Interpretation and limitations

Shajesh and Terry should jointly agree on the
final model and ensure their results are consistent.

### Q3 - Player Minutes Played

To what extent can playing position and training
load explain differences in players' total
minutes played?

Dataset: league_players.csv
Method: Multiple linear regression

Mikael:
- Exploratory analysis
- Model fitting and justification
- Model selection
- Diagnostics
- Confidence intervals
- Interpretation and limitations

## 2. Repository Structure

- data/ : Original datasets
- code/ : Previous weekly R scripts
- code/final_project/ : Final project R scripts
- outputs/ : Previous weekly outputs
- outputs/final_project/ : Final project outputs
- reports/ : Written findings and report drafts
- decision_notes.md : Analytical decisions
- who_did_what.md : Individual contributions

Do not delete or overwrite previous weekly work.

## 3. Required Files

| Member | R script | Written findings |
|---|---|---|
| Mao | Q1_Mao.R | Q1_Mao.md |
| Ammar | Q1_Ammar.R | Q1_Ammar.md |
| Shajesh | Q2_Shajesh.R | Q2_Shajesh.md |
| Terry | Q2_Terry.R | Q2_Terry.md |
| Mikael | Q3_Mikael.R | Q3_Mikael.md |

Upload R scripts to:
code/final_project/

Upload written findings to:
reports/

Upload plots, tables and statistical results to
the relevant folder:

- outputs/final_project/Q1_injury/
- outputs/final_project/Q2_goals/
- outputs/final_project/Q3_minutes/

Use descriptive filenames for plots and results
to avoid overwriting each other's work.

## 4. How to Download the Data

1. Open the data folder.
2. Select the relevant CSV file.
3. Click the download button.
4. Save the file to your local project folder.

Alternatively, click the green Code button on
the main repository page and select Download ZIP
to download the entire repository.

## 5. How to Upload Your Work

You do not need to know Git commands to upload
your work.

1. Log into your GitHub account.
2. Open our repository.
3. Navigate to the correct destination folder.
4. Click Add file.
5. Select Upload files.
6. Drag and drop your files or select them
   from your computer.
7. Write a short, descriptive commit message.
8. Click Commit changes.

Example commit messages:

- Mao: Added Q1 exploratory analysis
- Terry: Completed Poisson dispersion checks
- Ammar: Added injury odds ratio estimates

Always upload using your own GitHub account.

## 6. Updating Your Work

If you have updated an existing file, upload
the new version using the same filename and
folder.

GitHub will retain the previous version in
its commit history.

Do not edit or overwrite another member's
files without discussing it with them first.

## 7. Recording Contributions

Update who_did_what.md whenever you complete
a meaningful piece of work.

Include:
- Date
- Name
- Work completed
- Relevant files

Update decision_notes.md whenever an important
analytical decision is made.

Include:
- Date
- Question number
- Decision
- Reason for the decision
- Members involved

The lecturer uses these records alongside the
Group Contribution Summary to assess individual
contributions.

## 8. Statistical Requirements

Every analysis must include:

- Exploratory data analysis
- Model choice and justification
- Model selection
- Goodness-of-fit checks and diagnostics
- Interpretation of results
- Appropriate uncertainty quantification
- Limitations

All R code must be reproducible and use
relative file paths.

Keep exploratory work and unsuccessful models.
Do not only upload the final successful model.

## 9. Internal Deadlines

| Date | Target |
|---|---|
| 7 December | Confirm allocations |
| 10 December | Initial progress uploaded |
| 14 December | Exploration and initial model selection |
| 18 December | Final analyses and diagnostics |
| 21 December | Written findings completed |
| 24 December | Combined group report |
| 28 December | Final checks and contribution summary |
| 6 January | Official submission deadline |

## 10. Final Submission

The group must produce:

- A maximum four-page analytical report
- Complete reproducible R code appendix
- Link to the shared GitHub repository
- One-page Group Contribution Summary

Each member must also independently complete
their separate individual report.

## 11. Communication

Please upload work regularly rather than
waiting until the deadline.

If you are struggling with an analysis or
cannot meet a deadline, communicate this
in the WhatsApp group as early as possible.

Everyone is responsible for understanding
and reviewing the final group report.
