# ============================================================
# MTH6134 Group Project - Q1: Player Injury Risk
# Ammar's section: model fit, diagnostics, influential observations,
# club-level grouping, odds ratios and confidence intervals.
#
# ============================================================

# ---- 0. Load data (same loader as before, same players as Mao's script) ----
root <- NULL
for (candidate in c(".", "..", "../..")) {
  if (file.exists(file.path(candidate, "data", "league_players.csv"))) {
    root <- candidate
    break
  }
}
if (is.null(root)) {
  local_dir <- "C:/School/Stat modelling/Data"
  if (file.exists(file.path(local_dir, "league_players.csv"))) {
    players <- read.csv(file.path(local_dir, "league_players.csv"), stringsAsFactors = FALSE)
  } else {
    stop("Cannot find league_players.csv. Edit local_dir above to point at your data folder.")
  }
} else {
  players <- read.csv(file.path(root, "data", "league_players.csv"), stringsAsFactors = FALSE)
}
n <- nrow(players)
cat("n =", n, " clubs =", length(unique(players$team)),
    " injured =", sum(players$injured), "\n")


# ---- 1. FINAL model -- Mao's proposed additive specification ----
final_model <- glm(
  injured ~ prev_injuries + age + training_load,
  data = players, family = binomial(link = "logit")
)
summary(final_model)
# Sanity check against Mao's reported figures (AIC 547.27, deviance 539.27
# on 616 df) before trusting anything downstream.

# ============================================================
# A. Deviance residuals
# ============================================================
dev_resid <- residuals(final_model, type = "deviance")
summary(dev_resid)

# ============================================================
# B. Standardised deviance residuals
# ============================================================
std_dev_resid <- rstandard(final_model, type = "deviance")  # type given explicitly -- see notes
flagged <- which(abs(std_dev_resid) > 2)
cat("Flagged (|r'| > 2):", length(flagged), "of", n, "\n")
flagged_table <- data.frame(
  players[flagged, c("injured", "prev_injuries", "age", "training_load", "team")],
  fitted = round(fitted(final_model)[flagged], 3),
  std_dev_resid = round(std_dev_resid[flagged], 3)
)
print(flagged_table)

pearson_resid <- residuals(final_model, type = "pearson")
hat_vals <- hatvalues(final_model)
cooks_d <- cooks.distance(final_model)


  # C. Residuals vs fitted values
  plot(fitted(final_model), std_dev_resid,
       xlab = "Fitted probabilities", ylab = "Standardised deviance residuals",
       main = "Std. Deviance Residuals vs Fitted (final model)")
  abline(h = 0, lty = 2); abline(h = c(-2, 2), lty = 2, col = "red")

  # D. Normal Q-Q plot
  qqnorm(std_dev_resid, main = "Normal Q-Q Plot of Std. Deviance Residuals")
  qqline(std_dev_resid)

  # E. Pearson residuals
  plot(fitted(final_model), pearson_resid,
       xlab = "Fitted probabilities", ylab = "Pearson residuals",
       main = "Pearson Residuals vs Fitted")
  abline(h = 0, lty = 2)

  # G. Cook's distance
  plot(cooks_d, type = "h", xlab = "Player index", ylab = "Cook's distance",
       main = "Cook's Distance (final model)")
  abline(h = 4 / n, lty = 2, col = "red")

  par(mfrow = c(1, 1))
}



# F. Leverage (numeric output, not a saved plot)
cat("mean(hatvalues):", round(mean(hat_vals), 5),
    " p/n:", round(length(coef(final_model)) / n, 5), "\n")
head(sort(hat_vals, decreasing = TRUE), 10)

influential <- which(cooks_d > 4 / n)
cat("Flagged by 4/n rule of thumb:", length(influential), "of", n, "\n")

# Sensitivity: do coefficients change materially if we drop the top few
# Cook's-distance players? (Not a reason to remove them permanently.)
top_cooks <- order(cooks_d, decreasing = TRUE)[1:5]
sens_model <- update(final_model, data = players[-top_cooks, ])
cat("\nCoefficients, all players vs excluding top-5 Cook's distance:\n")
print(round(cbind(all = coef(final_model), excl_top5 = coef(sens_model)), 4))

# ============================================================
# Goodness of fit -- read the caution below before trusting the p-values
# ============================================================
cat("Residual deviance:", final_model$deviance, "on", final_model$df.residual, "df\n")
cat("Deviance GOF p-value:", 1 - pchisq(final_model$deviance, final_model$df.residual), "\n")
pearson_stat <- sum(pearson_resid^2)
cat("Pearson GOF p-value:", 1 - pchisq(pearson_stat, final_model$df.residual), "\n")
# CAUTION: `injured` is ungrouped binary data with continuous predictors
# (age), so almost every covariate pattern is unique. 

# ============================================================
# Club-level investigation
# ============================================================
club_rates <- aggregate(injured ~ team, data = players, FUN = mean)
print(club_rates[order(club_rates$injured), ])

club_model <- update(final_model, . ~ . + team)
anova(final_model, club_model, test = "Chisq")
AIC(final_model, club_model)
# Both the LRT and AIC should be read as "no evidence club adds anything
# once prev_injuries/age/training_load are in the model" -- NOT as proof
# that players within a club are independent (a non-significant test
# doesn't establish independence, only that we didn't detect dependence
# strong enough to matter for these coefficients).

# ---- Reviewing Mao's CR1 club-clustered SE sensitivity check ----
# Mao's script computes cluster-robust ("sandwich") standard errors using
# club-summed score contributions and a CR1 finite-sample correction, as
# a sensitivity check on whether within-club correlation matters for the
# final_model SEs specifically (not a different model). Reproduced here
# for the additive model to confirm/extend his calculation:
X <- model.matrix(final_model)
G <- length(unique(players$team))
k <- ncol(X)
scores <- rowsum(X * (players$injured - fitted(final_model)), players$team)
bread <- vcov(final_model)
adjustment <- G / (G - 1) * (n - 1) / (n - k)
Vclub <- adjustment * bread %*% crossprod(scores) %*% bread
club_se <- sqrt(diag(Vclub))
model_se <- sqrt(diag(bread))
cat("\nModel-based SE vs club-clustered SE (ratio close to 1 = clustering doesn't matter much):\n")
print(data.frame(term = names(coef(final_model)),
                  model_se = round(model_se, 4), club_se = round(club_se, 4),
                  ratio = round(club_se / model_se, 3)))


# ============================================================
# Odds ratios and 95% confidence intervals (final_model only)
# ============================================================
exp(coef(final_model))
exp(confint(final_model))   # profile-likelihood CIs (R's default)

or_table <- data.frame(
  variable = names(coef(final_model)),
  estimate = round(coef(final_model), 4),
  se = round(summary(final_model)$coefficients[, "Std. Error"], 4),
  p_value = round(summary(final_model)$coefficients[, "Pr(>|z|)"], 4),
  odds_ratio = round(exp(coef(final_model)), 4)
)
print(or_table)

cat("\nScript complete. See Q1_Ammar.md for interpretation.\n")
