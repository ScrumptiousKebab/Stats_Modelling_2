# MTH6134 Statistical Modelling II | Q3: Minutes played
# Run from the repository root: source("code/final_project/Q3_Mikael.R")
# Base R only. All outputs are written to outputs/final_project/Q3_minutes/.
# Research question: how are position and training load associated with season minutes?
# Q3 allocation: Mikael.

# 1. Read and validate the supplied data -----------------------------------
input <- "data/league_players.csv"
out <- "outputs/final_project/Q3_minutes"
if (!file.exists(input)) stop("Run this script from the repository root; data/league_players.csv is required.")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
players <- read.csv(input, stringsAsFactors = FALSE)
required <- c("team", "position", "age", "minutes_played", "training_load",
              "prev_injuries", "bmi", "injured")
stopifnot(all(required %in% names(players)), !anyNA(players[required]),
          all(players$position %in% c("DEF", "FWD", "GK", "MID")),
          all(players$training_load %in% 1:5), all(players$minutes_played >= 0))
players$position <- factor(players$position, levels = c("DEF", "FWD", "GK", "MID"))
players$team <- factor(players$team)
# Set treatment contrasts explicitly so results do not depend on R options.
contrasts(players$position) <- contr.treatment(levels(players$position), base = 1)
contrasts(players$team) <- contr.treatment(levels(players$team), base = 1)
# Centre at score 3: the intercept represents a defender with training load 3.
players$load_c <- players$training_load - 3
n <- nrow(players)

# 2. Exploratory analysis --------------------------------------------------
group_summary <- function(group) {
  groups <- split(players$minutes_played, group)
  data.frame(group = names(groups), n = lengths(groups),
             mean = sapply(groups, mean), sd = sapply(groups, sd),
             median = sapply(groups, median), min = sapply(groups, min),
             max = sapply(groups, max), row.names = NULL)
}
by_position <- group_summary(players$position)
by_load <- group_summary(players$training_load)
write.csv(by_position, file.path(out, "summary_position.csv"), row.names = FALSE)
write.csv(by_load, file.path(out, "summary_training_load.csv"), row.names = FALSE)
write.csv(as.data.frame.matrix(table(players$position, players$training_load)),
          file.path(out, "position_load_counts.csv"))

png(file.path(out, "exploratory_plots.png"), width = 1800, height = 850, res = 170)
par(mfrow = c(1, 2), mar = c(4.5, 4.7, 2.5, 0.8), las = 1)
boxplot(minutes_played ~ position, data = players, col = "#D8E4EB",
        xlab = "Playing position", ylab = "Season minutes played", main = "A. Playing position")
boxplot(minutes_played ~ training_load, data = players, col = "#D8E4EB",
        xlab = "Training load (1-5)", ylab = "Season minutes played", main = "B. Training load")
lines(1:5, by_load$mean, type = "b", pch = 19, col = "#244E68", lwd = 2)
legend("bottomright", "Group mean", pch = 19, lty = 1, col = "#244E68", bty = "n", cex = 0.8)
dev.off()

# 3. Candidate models and model selection ---------------------------------
# Minutes are a quantitative outcome. Linear regression models the conditional
# mean in minutes; diagnostics below assess whether this is adequate.
# Position is categorical; training load is an ordered score. Compare a linear
# score effect with an unrestricted factor effect rather than assume linearity.
# Current-season injury is not a primary adjustment variable: its temporal
# relationship with accumulated minutes and training load is not observed.
m0 <- lm(minutes_played ~ 1, data = players)
m_pos <- lm(minutes_played ~ position, data = players)
m_load <- lm(minutes_played ~ load_c, data = players)
m_add <- lm(minutes_played ~ position + load_c, data = players)
m_int <- lm(minutes_played ~ position * load_c, data = players)
players$load_factor <- factor(players$training_load, levels = 1:5)
contrasts(players$load_factor) <- contr.treatment(levels(players$load_factor), base = 1)
m_factor <- lm(minutes_played ~ position + load_factor, data = players)
# An equivalent unrestricted score model makes departures from a straight line
# testable as three joint polynomial terms; used only for the robust check.
m_curve <- lm(minutes_played ~ position + load_c + I(load_c^2) +
                I(load_c^3) + I(load_c^4), data = players)
m_extra <- lm(minutes_played ~ position + load_c + age + prev_injuries + bmi, data = players)
# Sensitivity model: club fixed effects allow club-specific baseline means.
m_team <- lm(minutes_played ~ position + load_c + team, data = players)
models <- list(Intercept_only = m0, Position_only = m_pos, Training_only = m_load,
               Additive = m_add, Interaction = m_int, Training_as_factor = m_factor,
               Additional_covariates = m_extra, Club_fixed_effects = m_team)
stopifnot(isTRUE(all.equal(unname(fitted(m_factor)),
                            unname(fitted(m_curve)), tolerance = 1e-8)))
model_table <- do.call(rbind, lapply(names(models), function(nm) {
  m <- models[[nm]]; s <- summary(m)
  data.frame(model = nm, coefficients = length(coef(m)), AIC = AIC(m),
             R_squared = s$r.squared, adjusted_R_squared = s$adj.r.squared,
             residual_SD = s$sigma)
}))
write.csv(model_table, file.path(out, "model_comparison.csv"), row.names = FALSE)

# Partial F-tests at the 5% level are the primary selection criterion.
# H0: all additional coefficients in the larger nested model are zero.
# AIC is a secondary check (smaller is better; small differences are weak evidence).
compare_models <- function(reduced, full, label) {
  a <- anova(reduced, full)
  data.frame(comparison = label, df_num = a$Df[2], df_den = a$Res.Df[2],
             F = a$F[2], p_value = a$`Pr(>F)`[2])
}
tests <- rbind(compare_models(m0, m_add, "Overall additive model"),
               compare_models(m_pos, m_add, "Add training load to position"),
               compare_models(m_load, m_add, "Add position to training load"),
               compare_models(m_add, m_int, "Position by load interaction"),
               compare_models(m_add, m_factor, "Nonlinear load (factor vs score)"),
               compare_models(m_add, m_extra, "Age, previous injuries and BMI"),
               compare_models(m_add, m_team, "Club fixed effects (sensitivity)"))
write.csv(tests, file.path(out, "nested_F_tests.csv"), row.names = FALSE)
# For the supplied data, retain the additive model: both core terms contribute,
# while the interaction, factor load and extra player characteristics do not
# give sufficient evidence of improvement. Club effects are assessed separately.
final <- m_add

# 4. Coefficients, 95% intervals and club sensitivity -----------------------
co <- summary(final)$coefficients
ci <- confint(final)
# Club-clustered covariance (CR1): allow errors within the same club to
# be correlated. Apply a finite-sample correction and use G-1 degrees of
# freedom for inference. With only 24 clubs, this remains approximate.
cluster_vcov <- function(model, club) {
  X <- model.matrix(model)
  e <- residuals(model)
  n_model <- nrow(X)
  k_model <- ncol(X)
  G_model <- length(unique(club))
  stopifnot(length(club) == n_model, G_model > 1, n_model > k_model)
  scores <- rowsum(X * e, group = club, reorder = FALSE)
  bread <- solve(crossprod(X))
  correction <- (G_model / (G_model - 1)) * ((n_model - 1) / (n_model - k_model))
  correction * bread %*% crossprod(scores) %*% bread
}
G <- nlevels(players$team)
k <- length(coef(final))
X <- model.matrix(final)
e <- residuals(final)
V_club <- cluster_vcov(final, players$team)
club_se <- sqrt(diag(V_club))
club_margin <- qt(0.975, df = G - 1) * club_se
coef_names <- names(coef(final))
coef_table <- data.frame(term = coef_names, estimate = coef(final), std_error = co[, 2],
                         lower_95 = ci[, 1], upper_95 = ci[, 2], p_value = co[, 4],
                         club_SE = club_se, club_lower_95 = coef(final) - club_margin,
                         club_upper_95 = coef(final) + club_margin,
                         club_p_value = 2 * pt(-abs(coef(final) / club_se), df = G - 1),
                         row.names = NULL)
write.csv(coef_table, file.path(out, "coefficients.csv"), row.names = FALSE)

# Check the main model-selection conclusions using clustered Wald F tests.
# H0: the coefficients in the specified block are jointly zero.
# This is a sensitivity check, not an exact finite-sample F test.
cluster_test <- function(model, indices, label) {
  b <- coef(model)[indices]
  V <- cluster_vcov(model, players$team)[indices, indices, drop = FALSE]
  q <- length(indices)
  F_stat <- as.numeric(crossprod(b, solve(V, b))) / q
  data.frame(comparison = label, df_num = q, df_den = G - 1,
             F = F_stat, p_value = pf(F_stat, q, G - 1, lower.tail = FALSE))
}
stopifnot(identical(names(coef(m_add))[2:5], c("positionFWD", "positionGK", "positionMID", "load_c")),
          all(grepl(":", names(coef(m_int))[6:8])),
          all(startsWith(names(coef(m_curve))[6:8], "I(")),
          identical(names(coef(m_extra))[6:8], c("age", "prev_injuries", "bmi")))
robust_tests <- rbind(
  cluster_test(m_add, 2:4, "Position"),
  cluster_test(m_add, 5, "Training load"),
  cluster_test(m_int, 6:8, "Interaction"),
  cluster_test(m_curve, 6:8, "Nonlinear load"),
  cluster_test(m_extra, 6:8, "Additional covariates"))
write.csv(robust_tests, file.path(out, "clustered_Wald_tests.csv"), row.names = FALSE)

# Confidence intervals for the fitted mean use the same covariance estimate
# as the coefficient table. These are pointwise mean intervals, not intervals
# for the playing time of a single new player.
mean_ci <- function(newdata) {
  Z <- model.matrix(delete.response(terms(final)), newdata,
                    contrasts.arg = final$contrasts, xlev = final$xlevels)
  Z <- Z[, coef_names, drop = FALSE]
  fit <- drop(Z %*% coef(final))
  se <- sqrt(pmax(0, rowSums((Z %*% V_club) * Z)))
  margin <- qt(0.975, G - 1) * se
  data.frame(fit = fit, lwr = fit - margin, upr = fit + margin)
}
new <- data.frame(position = factor(levels(players$position), levels = levels(players$position)), load_c = 0)
means <- cbind(position = as.character(new$position), mean_ci(new))
write.csv(means, file.path(out, "adjusted_means_load3.csv"), row.names = FALSE)

# 5. Residual diagnostics --------------------------------------------------
# Studentized Breusch-Pagan (Koenker) test: regress squared residuals on
# the design matrix; n*R^2 is asymptotically chi-squared with k-1 df.
aux <- lm(I(e^2) ~ position + load_c, data = players)
bp <- n * summary(aux)$r.squared
bp_p <- pchisq(bp, df = k - 1, lower.tail = FALSE)
sw <- shapiro.test(e)
cook <- cooks.distance(final)
max_i <- which.max(cook)
student <- rstudent(final)
max_obs <- max(players$minutes_played)
# Do not remove valid observations just because they are influential.
# Refit after omitting the largest Cook's D and, separately, the observations
# at the maximum observed minutes (possible ceiling; not a documented cap).
m_no_influence <- lm(minutes_played ~ position + load_c, data = players[-max_i, ])
m_no_max <- lm(minutes_played ~ position + load_c, data = players[players$minutes_played < max_obs, ])
check_models <- list(Additive = final, Club_fixed_effects = m_team,
                     Exclude_largest_Cook = m_no_influence, Exclude_observed_max = m_no_max)
sensitivity <- do.call(rbind, lapply(names(check_models), function(nm) {
  m <- check_models[[nm]]; slopes <- coef_names[-1]
  b <- coef(m)[slopes]; ints <- confint(m)[slopes, ]
  data.frame(model = nm, term = slopes, estimate = unname(b), lower_95 = ints[, 1],
             upper_95 = ints[, 2], row.names = NULL)
}))
write.csv(sensitivity, file.path(out, "sensitivity.csv"), row.names = FALSE)
summary_diag <- data.frame(metric = c("n", "clubs", "missing_cells", "duplicate_rows", "mean_minutes", "sd_minutes",
  "min_minutes", "max_minutes", "n_at_observed_max", "GK_at_observed_max", "GK_count",
  "residual_SD", "BP_statistic", "BP_p", "Shapiro_W", "Shapiro_p", "max_Cook_D", "max_Cook_row",
  "Cook_above_4_over_n", "max_abs_studentized_residual", "min_fitted", "max_fitted"),
  value = c(n, G, sum(is.na(players[required])), sum(duplicated(players[required])), mean(players$minutes_played),
    sd(players$minutes_played), min(players$minutes_played), max_obs, sum(players$minutes_played == max_obs),
    sum(players$minutes_played == max_obs & players$position == "GK"), sum(players$position == "GK"),
    summary(final)$sigma, bp, bp_p, unname(sw$statistic), sw$p.value, max(cook), max_i,
    sum(cook > 4/n), max(abs(student)), min(fitted(final)), max(fitted(final))))
write.csv(summary_diag, file.path(out, "diagnostic_summary.csv"), row.names = FALSE)
write.csv(data.frame(row = seq_len(n), team = players$team, position = players$position,
                     fitted = fitted(final), residual = e, studentized = student, cooks_D = cook),
          file.path(out, "observation_diagnostics.csv"), row.names = FALSE)

png(file.path(out, "diagnostic_plots.png"), width = 1800, height = 1450, res = 170)
par(mfrow = c(2, 2), mar = c(4.4, 4.5, 2.4, 0.9), las = 1)
plot(fitted(final), e, pch = 16, cex = 0.55, col = "#244E6870",
     xlab = "Fitted minutes", ylab = "Residual (minutes)", main = "A. Residuals vs fitted")
abline(h = 0, lty = 2); lines(lowess(fitted(final), e), col = "#9A4B36", lwd = 2)
qqnorm(rstandard(final), pch = 16, cex = 0.55, col = "#244E6870", main = "B. Normal Q-Q")
qqline(rstandard(final), col = "#9A4B36", lwd = 2)
scale_res <- sqrt(abs(rstandard(final)))
plot(fitted(final), scale_res, pch = 16, cex = 0.55, col = "#244E6870",
     xlab = "Fitted minutes", ylab = "Sqrt(abs(standardized residual))", main = "C. Scale-location")
lines(lowess(fitted(final), scale_res), col = "#9A4B36", lwd = 2)
plot(cook, type = "h", col = "#244E68", xlab = "Data row", ylab = "Cook's distance", main = "D. Influence")
abline(h = 4/n, lty = 2, col = "#9A4B36"); text(max_i, max(cook), labels = max_i, pos = 2, cex = 0.8)
dev.off()

# 6. Model-based visualisation ---------------------------------------------
# Lines have a common slope because the additive model was retained.
new_grid <- expand.grid(position = levels(players$position), training_load = 1:5)
new_grid$position <- factor(new_grid$position, levels = levels(players$position))
new_grid$load_c <- new_grid$training_load - 3
pred_grid <- cbind(new_grid, mean_ci(new_grid))
write.csv(pred_grid, file.path(out, "fitted_means.csv"), row.names = FALSE)
cols <- c("#244E68", "#A65A39", "#527B58", "#74628C")
png(file.path(out, "adjusted_means.png"), width = 1450, height = 1050, res = 170)
par(mar = c(4.5, 4.8, 4, 1), las = 1)
plot(1:5, rep(NA_real_, 5), ylim = range(pred_grid$lwr, pred_grid$upr), xlab = "Training load (1-5)",
     ylab = "Estimated mean minutes played", xaxt = "n")
title("Fitted mean playing time by position", line = 2)
axis(1, at = 1:5)
for (j in seq_along(cols)) {
  d <- pred_grid[pred_grid$position == levels(players$position)[j], ]
  polygon(c(d$training_load, rev(d$training_load)), c(d$lwr, rev(d$upr)),
          col = adjustcolor(cols[j], alpha.f = 0.15), border = NA)
  lines(d$training_load, d$fit, col = cols[j], lwd = 2, type = "b", pch = 16)
}
legend("topleft", legend = levels(players$position), col = cols, lwd = 2, pch = 16, bty = "n")
mtext("Shading: pointwise 95% club-clustered confidence intervals", side = 3, line = 0.2, cex = 0.65)
dev.off()

# A compact coefficient plot is an alternative to the report table.
d <- coef_table[-1, ]
y <- rev(seq_len(nrow(d)))
png(file.path(out, "coefficient_plot.png"), width = 1450, height = 690, res = 170)
par(mar = c(4.5, 10, 1, 1), las = 1)
plot(d$estimate, y, xlim = range(d$club_lower_95, d$club_upper_95),
     ylim = c(0.5, 4.5), yaxt = "n", ylab = "",
     xlab = "Estimated difference in season minutes", pch = 19, col = "#244E68", bty = "n")
axis(2, at = y, labels = c("Forward vs defender", "Goalkeeper vs defender",
                           "Midfielder vs defender", "Training load (+1)"), tick = FALSE, cex.axis = 0.8)
abline(v = 0, lty = 2, col = "grey50")
arrows(d$club_lower_95, y, d$club_upper_95, y, angle = 90,
       code = 3, length = 0.05, col = "#244E68", lwd = 2)
dev.off()

# Save a human-readable record of model fitting and decisions.
capture.output({
  print(by_position); print(by_load); print(model_table); print(tests)
  print(summary(final)); print(coef_table); print(robust_tests); print(summary_diag); print(sensitivity)
  print(sessionInfo())
}, file = file.path(out, "R_results.txt"))
print(summary(final)); print(tests); print(robust_tests); print(coef_table); print(summary_diag)

message("Q3 analysis finished. Outputs saved to: ", out)
