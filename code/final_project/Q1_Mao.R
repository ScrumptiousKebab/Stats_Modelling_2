# ============================================================
# MTH6134 | Q1. Player injury risk | Mao Mao
# Which player characteristics are associated with injury this season?
# From the repository root: source("code/final_project/Q1_Mao.R")
# Standard R only. The proposed logistic model is named q1_mao.
# ============================================================

# 1. Check the data and keep a common sample for all comparisons.
# Requires R >= 4.0 (deparse1).
roots <- c(".", "..", "../..")
root <- roots[file.exists(file.path(roots, "data", "league_players.csv"))][1]
if (is.na(root)) stop("Run from the repository root, code or code/final_project.")
players <- read.csv(file.path(root, "data", "league_players.csv"),
                    stringsAsFactors = FALSE)
out <- file.path(root, "outputs", "final_project", "Q1_injury")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
save_table <- function(x, name) {
  write.csv(x, file.path(out, paste0("Mao_", name, ".csv")), row.names = FALSE)
}
stopifnot(all(c("player_id", "team", "position", "injured", "prev_injuries",
                "age", "training_load", "bmi", "minutes_played") %in% names(players)),
          !anyNA(players), !anyDuplicated(players$player_id),
          all(players$injured %in% 0:1), all(players$training_load %in% 1:5),
          all(players$prev_injuries %in% 0:4), all(nzchar(players$team)))
players$position <- factor(players$position, levels = c("DEF", "FWD", "GK", "MID"))
stopifnot(!anyNA(players$position))
n <- nrow(players)
clubs <- unique(players$team)
events <- sum(players$injured)

# 2. Player characteristics overall and by injury status.
groups <- list(All = players, Uninjured = subset(players, injured == 0),
               Injured = subset(players, injured == 1))
vars <- c("age", "prev_injuries", "training_load", "bmi", "minutes_played")
descriptive <- do.call(rbind, lapply(names(groups), function(g) {
  do.call(rbind, lapply(vars, function(v) {
    x <- groups[[g]][[v]]
    data.frame(group = g, variable = v, n = length(x), mean = mean(x),
               sd = sd(x), min = min(x), q25 = quantile(x, .25, names = FALSE),
               median = median(x), q75 = quantile(x, .75, names = FALSE), max = max(x))
  }))
}))
save_table(descriptive, "summary")

# Unadjusted proportions and Wilson intervals, treating players as independent.
injury_rates <- function(v) {
  tab <- table(players[[v]], players$injured)
  total <- rowSums(tab)
  pr <- tab[, "1"] / total
  z <- qnorm(.975)
  centre <- (pr + z^2 / (2 * total)) / (1 + z^2 / total)
  half <- z * sqrt(pr * (1 - pr) / total + z^2 / (4 * total^2)) / (1 + z^2 / total)
  data.frame(variable = v, level = rownames(tab), players = total,
             injured = tab[, "1"], proportion = pr, lower = centre - half,
             upper = centre + half, row.names = NULL)
}
rates <- do.call(rbind, lapply(c("prev_injuries", "training_load", "position",
                                "age", "team"), injury_rates))
save_table(rates, "injury_rates")

# 3. Logistic regression models for one binary observation per player.
# Season minutes can be affected by injury. Keep them for a sensitivity check.
m0 <- glm(injured ~ 1, data = players, family = binomial())
m1 <- glm(injured ~ prev_injuries, data = players, family = binomial())
m2 <- glm(injured ~ prev_injuries + age + training_load, data = players,
          family = binomial(link = "logit"))
m3 <- update(m2, . ~ . + bmi + position)
m4 <- update(m3, . ~ . + minutes_played)  # Week 4 adjusted specification

# Check each extension separately. Keep the lower-order terms in the interaction.
fits <- list(Null = m0, History = m1, Additive = m2, Expanded = m3, Week4 = m4,
             PlusBMI = update(m2, . ~ . + bmi),
             PlusPosition = update(m2, . ~ . + position),
             NoHistory = update(m2, . ~ . - prev_injuries),
             NoAge = update(m2, . ~ . - age),
             NoLoad = update(m2, . ~ . - training_load),
             HistoryFactor = update(m2, . ~ . - prev_injuries + factor(prev_injuries)),
             LoadFactor = update(m2, . ~ . - training_load + factor(training_load)),
             AgeCurve = update(m2, . ~ . + I((age - 25)^2)),
             Interaction = update(m2, . ~ . + prev_injuries:training_load))
stopifnot(all(vapply(fits, function(m) m$converged && nobs(m) == n &&
                       m$rank == length(coef(m)) && all(is.finite(coef(m))), logical(1))))
models <- data.frame(model = names(fits),
                     formula = sapply(fits, function(m) deparse1(formula(m), width.cutoff = 300)),
                     n = n, parameters = sapply(fits, function(m) m$rank),
                     deviance = sapply(fits, deviance), AIC = sapply(fits, AIC),
                     row.names = NULL)
models$delta_AIC <- models$AIC - min(models$AIC)
save_table(models, "models")

# 4. Nested likelihood-ratio tests. H0: the smaller model suffices.
# Use changes in deviance here, not a chi-squared test on residual deviance.
compare <- function(small, large) {
  a <- fits[[small]]
  b <- fits[[large]]
  stopifnot(identical(rownames(model.frame(a)), rownames(model.frame(b))),
            qr(cbind(model.matrix(b), model.matrix(a)))$rank == b$rank)
  G2 <- deviance(a) - deviance(b)
  df <- df.residual(a) - df.residual(b)
  data.frame(smaller = small, larger = large, G2 = G2, df = df,
             p_value = pchisq(G2, df, lower.tail = FALSE))
}
tests <- rbind(compare("Null", "History"), compare("History", "Additive"),
               compare("Additive", "Expanded"), compare("Expanded", "Week4"),
               compare("PlusBMI", "Expanded"), compare("PlusPosition", "Expanded"),
               compare("NoHistory", "Additive"), compare("NoAge", "Additive"),
               compare("NoLoad", "Additive"), compare("Additive", "HistoryFactor"),
               compare("Additive", "LoadFactor"), compare("Additive", "AgeCurve"),
               compare("Additive", "Interaction"))
save_table(tests, "LRT")
q1_mao <- m2  # Proposed main-effects model, subject to the joint diagnostic review.

# 5. Check the near tie in AIC by leaving out each whole club in turn.
# These fixed specifications share exactly the same held-out players.
log_loss <- function(fit, test) {
  p <- predict(fit, newdata = test, type = "response")
  -mean(dbinom(test$injured, 1, p, log = TRUE))
}
by_club <- do.call(rbind, lapply(clubs, function(club) {
  train <- players[players$team != club, ]
  test <- players[players$team == club, ]
  a <- glm(formula(m2), family = binomial(), data = train)
  b <- glm(formula(fits$Interaction), family = binomial(), data = train)
  stopifnot(a$converged, b$converged)
  data.frame(held_out = club, players = nrow(test), injured = sum(test$injured),
             loss_additive = log_loss(a, test), loss_interaction = log_loss(b, test),
             history_slope = unname(coef(a)[2]), age_slope = unname(coef(a)[3]),
             load_slope = unname(coef(a)[4]))
}))
stopifnot(sum(by_club$players) == n, sum(by_club$injured) == events)
save_table(by_club, "by_club")
loss_a <- with(by_club, weighted.mean(loss_additive, players))
loss_b <- with(by_club, weighted.mean(loss_interaction, players))

# 6. Share estimates for model reconciliation. Allow for within-club dependence
# as a sensitivity check using club-summed scores and a CR1 adjustment.
X <- model.matrix(q1_mao)
G <- length(clubs)
k <- ncol(X)
scores <- rowsum(X * (players$injured - fitted(q1_mao)), players$team)
bread <- vcov(q1_mao)
adjustment <- G / (G - 1) * (n - 1) / (n - k)
Vclub <- adjustment * bread %*% crossprod(scores) %*% bread
club_se <- sqrt(diag(Vclub))
beta <- coef(q1_mao)
critical <- qt(.975, df = G - 1)
estimates <- data.frame(term = names(beta), additive = beta,
                        expanded = coef(m3)[names(beta)], week4 = coef(m4)[names(beta)],
                        model_se = sqrt(diag(bread)), club_se = club_se,
                        lower_logit = beta - critical * club_se,
                        upper_logit = beta + critical * club_se, row.names = NULL)
# SEs and 95% limits are for the additive coefficients on the logit scale only.
save_table(estimates, "coefficients")

report <- c("Q1 | Mao Mao | Player injury risk",
            sprintf("%d players, %d clubs, %d players injured (%.2f%%), %d missing values.",
                    n, G, events, 100 * events / n, sum(is.na(players))),
            "Outcome: injured = 1. Previous injuries are counted over the three prior seasons.",
            "Proposed formula: injured ~ prev_injuries + age + training_load",
            "Link: logit. Raw units, no centring. Candidate fits are stored in fits.",
            "", "Model comparisons on the same players",
            capture.output(print(models[, -2], row.names = FALSE, digits = 6)),
            "", "Nested tests (usual independence assumption, exploratory p-values)",
            capture.output(print(tests, row.names = FALSE, digits = 5)),
            "", "Log loss per held-out player, leaving out one club at a time (lower is better)",
            sprintf("Additive %.6f | Interaction %.6f", loss_a, loss_b),
            "", "Logit estimates. SEs and club-adjusted 95% limits refer to Additive only.",
            capture.output(print(estimates, row.names = FALSE, digits = 5, width = 115)),
            "CR1, t with G-1 df. Intervals are approximate and conditional on this model.")
writeLines(trimws(report, "right"), file.path(out, "Mao_results.txt"))
cat(report, sep = "\n")

# 7. Figure 1. Use the same percentage scale and show every denominator.
png(file.path(out, "Mao_exploration.png"), width = 2300, height = 888,
    res = 180, pointsize = 13, bg = "white")
par(mar = rep(0, 4), family = "sans", col = "#18344C")
plot.new()
plot.window(c(0, 100), c(0, 10), xaxs = "i", yaxs = "i")
if (strwidth("A", units = "inches") == 0 || grepl("wasm", R.version$platform))
  par(family = "HersheySans", font = 2, cex = 1.13)

panel <- function(v, title, key, offset, colour) {
  d <- rates[rates$variable == v, ]
  y <- seq(6.8, 2.4, length.out = nrow(d))
  x <- function(p) offset + 15.2 + 38 * p
  grid <- c(0, .2, .4, .6)
  text(offset + 1, 9.1, title, adj = 0, font = 2, cex = 1.25, col = colour)
  text(offset + c(2.7, 9.5, 45.1), 8.05, c(key, "Injured / n", "Rate"),
       cex = .88, col = "#475D71")
  segments(offset + 1, 7.52, offset + 48, 7.52, col = "#ADC1CE", lwd = 1.5)
  segments(x(grid), 1.88, x(grid), 7.34, col = "#DDE6EB", lwd = 1.5)
  segments(x(events/n), 1.88, x(events/n), 7.34, col = "#717D8C", lty = 2, lwd = 1.8)
  text(x(grid), 1.42, paste0(round(100 * grid), "%"), cex = .86, col = "#415973")
  text(offset + 2.7, y, d$level)
  text(offset + 9.5, y, paste0(d$injured, "/", d$players), cex = .94)
  segments(x(d$lower), y, x(d$upper), y, col = colour, lwd = 3)
  points(x(d$proportion), y, col = colour, pch = 16, cex = 1.32)
  text(offset + 45.1, y, sprintf("%.1f%%", d$proportion * 100), font = 2)
}
panel("prev_injuries", "A   Injuries in the prior three seasons", "Count", 1, "#1B5686")
panel("training_load", "B   Weekly training load", "Score", 51, "#00746D")
segments(50.3, 1.22, 50.3, 9.52, col = "#CFDCE4")
text(2, .48, sprintf("Current-season injury   |   Observed rates and 95%% Wilson intervals. The dashed line marks the overall rate (%.1f%%).",
                    100 * events / n), adj = 0, col = "#455C71", cex = .9)
invisible(dev.off())
