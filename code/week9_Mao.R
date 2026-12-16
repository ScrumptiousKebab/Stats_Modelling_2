# ============================================================
# Week 9: Contingency Tables II
# Mao Mao
# Research question:
# Is a previous injury associated with injury this season
# after allowing for playing position?
# ============================================================

# 1. Read the player data from the project root or code folder
root <- if (file.exists("data/league_players.csv")) "." else ".."
players <- read.csv(file.path(root, "data", "league_players.csv"))
out <- file.path(root, "outputs", "week9")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# Check the variables used in the tables
positions <- c("GK", "DEF", "MID", "FWD")
stopifnot(!anyDuplicated(players$player_id),
          !anyNA(players[c("player_id", "prev_injuries", "injured", "position")]),
          all(players$prev_injuries >= 0), all(players$injured %in% 0:1),
          all(players$position %in% positions))

# 2. Compare at least one previous injury with none in the last three seasons
# Putting Any and Yes first makes an OR above 1 mean higher injury odds.
history <- factor(players$prev_injuries > 0, levels = c(TRUE, FALSE),
                  labels = c("Any", "None"))
injury <- factor(players$injured, levels = c(1, 0), labels = c("Yes", "No"))
position <- factor(players$position, levels = positions)
overall <- table(history, injury)
by_position <- table(history, injury, position)
stopifnot(sum(by_position) == nrow(players), all(by_position > 0))

# 3. Examine the crude association and the injury percentages in each position
pearson <- chisq.test(overall, correct = FALSE)
rates <- 100 * prop.table(by_position, margin = c(1, 3))[, "Yes", ]
overall_rates <- 100 * prop.table(overall, margin = 1)[, "Yes"]
gap <- overall_rates[1] - overall_rates[2]

# Odds ratio and 95% Wald confidence interval for a 2 x 2 table
odds_ratio <- function(x) {
  OR <- (x[1, 1] * x[2, 2]) / (x[1, 2] * x[2, 1])
  se <- sqrt(sum(1 / x))
  c(OR = OR, lower = OR * exp(-qnorm(0.975) * se),
    upper = OR * exp(qnorm(0.975) * se))
}
crude <- odds_ratio(overall)
separate <- t(apply(by_position, 3, odds_ratio))

# 4. Fit log-linear models to the 16 cell counts
cells <- as.data.frame(by_position)
# Model 1: history and injury are independent within each position
model1 <- glm(Freq ~ history * position + injury * position,
              family = poisson, data = cells)
# Model 2: the history-injury odds ratio is common across positions
model2 <- update(model1, . ~ . + history:injury)
# Model 3: the odds ratio can differ by position (saturated model)
model3 <- glm(Freq ~ history * injury * position,
              family = poisson, data = cells)
stopifnot(model1$converged, model2$converged, model3$converged)
G2 <- c(deviance(model1) - deviance(model2), deviance(model2) - deviance(model3))
df <- c(df.residual(model1) - df.residual(model2),
        df.residual(model2) - df.residual(model3))
p <- pchisq(G2, df, lower.tail = FALSE)

# 5. Estimate the common odds ratio allowing for position
# Check model 2 against model 3 before interpreting this summary.
mh <- mantelhaen.test(by_position, correct = FALSE)
pooled <- c(as.numeric(mh$estimate), as.numeric(mh$conf.int))
est <- rbind(separate, "Pooled" = pooled)

# 6. Save the counts, percentages, tests and fitted cell checks
report <- capture.output({
  cat("Week 9 - Contingency Tables II | Mao Mao\n")
  cat("Source: data/league_players.csv\n")
  cat(sprintf("Players: %d   Clubs: %d   Injured: %d\n",
              nrow(players), length(unique(players$team)), sum(players$injured)))
  cat("Previous injuries in three seasons: Any = 1 or more, None = 0.\n")
  cat("All odds ratios compare Any with None for current-season injury.\n\n")
  cat("Original previous injury counts and current-season injury\n")
  print(table(previous = players$prev_injuries, injury))
  cat("\nObserved counts with totals\n")
  print(addmargins(overall))
  cat("\nRow percentages\n")
  print(round(100 * prop.table(overall, 1), 2))
  cat(sprintf("Difference (Any minus None) = %.2f percentage points\n", gap))
  cat("\nExpected counts under independence\n")
  print(round(pearson$expected, 2))
  cat(sprintf("\nPearson X2(1) = %.4f, p = %.5g (uncorrected)\n",
              pearson$statistic, pearson$p.value))
  cat(sprintf("Crude OR = %.4f (95%% CI %.4f to %.4f)\n",
              crude[1], crude[2], crude[3]))
  cat("\nCounts within each position\n")
  print(ftable(by_position, row.vars = c("position", "history")))
  cat("\nPercentage injured within each group\n")
  print(round(rates, 2))
  cat("\nOdds ratios and 95% CIs by position (Wald) and pooled (MH)\n")
  print(round(est, 4))
  cat("\nPoisson log-linear models for the 16 cell counts\n")
  cat("M1: conditional independence | M2: common OR | M3: saturated\n")
  for (i in 1:2) {
    cat(sprintf("M%d vs M%d: G2(%d) = %.4f, p = %.5g\n",
                i, i + 1, df[i], G2[i], p[i]))
  }
  cat(sprintf("Minimum fitted count: M1 %.2f, M2 %.2f\n",
              min(fitted(model1)), min(fitted(model2))))
  cat(sprintf("Largest absolute Pearson residual for M2: %.3f\n",
              max(abs(residuals(model2, type = "pearson")))))
  cat(sprintf("\nMantel-Haenszel X2(1) = %.4f, p = %.5g (uncorrected)\n",
              mh$statistic, mh$p.value))
  cat(sprintf("Position-adjusted MH OR = %.4f (95%% CI %.4f to %.4f)\n",
              pooled[1], pooled[2], pooled[3]))
})
report <- trimws(report, which = "right")
writeLines(report, file.path(out, "results.txt"))
cat(report, sep = "\n")

# 7. Plot the odds ratios on a log scale. The dashed line is OR = 1.
png(file.path(out, "week9_plots.png"), width = 2000, height = 1020,
    res = 144, pointsize = 14, bg = "white")
par(mar = rep(0, 4), family = "sans", bg = "white", col = "#18334A")
y <- c(5, 4, 3, 2, 0.75)
plot(1, type = "n", log = "x", xlim = c(0.10, 52), ylim = c(-0.92, 7.75),
     xaxs = "i", yaxs = "i", axes = FALSE, xlab = "", ylab = "")
rect(0.10, -0.92, 52, 7.75, col = "white", border = NA)
# A headless R session may have no system fonts available.
if (strwidth("A", units = "inches") == 0 || grepl("wasm", R.version$platform)) {
  par(family = "HersheySans", font = 2, cex = 1.10)
}
ticks <- c(0.5, 1, 2, 4, 8)
rect(0.12, 0.19, 45, 1.32, col = "#E8F5F3", border = NA)
segments(ticks, 0.2, ticks, 5.55, col = "#DCE5EB")
segments(1, 0.2, 1, 5.55, col = "#536B80", lty = 2, lwd = 1.5)
text(ticks, -0.05, ticks, cex = 0.95, col = "#44576C")
text(2, -0.57, "Injury odds ratio (log scale)", cex = 0.98)
text(0.13, 7.12, "Previous injury and current-season injury", adj = 0,
     font = 2, cex = 1.45, col = "#18334A")
text(0.13, 6.62, "At least one injury in the previous three seasons compared with none",
     adj = 0, col = "#44576C", cex = 0.95)
text(c(0.13, 12), 5.98, c("Playing position", "Odds ratio (95% CI)"),
     adj = 0, font = 2, cex = 0.91, col = "#44576C")
segments(0.13, 5.68, 44, 5.68, col = "#BCD0DC")
labels <- c("Goalkeepers", "Defenders", "Midfielders", "Forwards", "Pooled (MH)")
colours <- c(rep("#275C8D", 4), "#00736A")
weight <- c(rep(par("font"), 4), 2)
text(0.13, y, labels, adj = 0, font = weight, col = "#18334A")
text(12, y, sprintf("%.2f (%.2f - %.2f)", est[, 1], est[, 2], est[, 3]),
     adj = 0, font = weight, col = "#18334A")
segments(est[, 2], y, est[, 3], y, col = colours, lwd = 3)
points(est[, 1], y, pch = c(16, 16, 16, 16, 18), col = colours,
       cex = c(rep(1.4, 4), 2.1))
invisible(dev.off())
