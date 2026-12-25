# Q2: Model diagnostics, alternatives, and interpretation (Shajesh)
library(MASS)

# Load data and refit Terry's selected additive Poisson model
matches_data <- read.csv("ashford_matches.csv")
matches_data$home_away <- as.factor(matches_data$home_away)

goals1 <- glm(goals_scored ~ home_away + opponent_rank,
              family = poisson, data = matches_data)
summary(goals1)

# --- 1. Goodness of fit and overdispersion ---
# Deviance goodness-of-fit test
1 - pchisq(goals1$deviance, goals1$df.residual)

# Check fitted counts (chi-squared approximation is less reliable if fitted counts < 5)
range(fitted(goals1))

# Estimate dispersion parameter phi using Pearson residuals
phi <- sum(residuals(goals1, type = "pearson")^2) / goals1$df.residual
phi

# --- 2. Residuals, leverage, and influential observations ---
std_res <- rstandard(goals1, type = "deviance")
lev <- hatvalues(goals1)
cooks <- cooks.distance(goals1)

# Check thresholds: |std_res| > 2, leverage > 2p/n, Cook's D > 4/n
n <- nrow(matches_data)
p <- length(coef(goals1))
2 * p / n
4 / n

# Inspect any flagged matches (including the 8-goal match)
diag_check <- data.frame(
  match = 1:n,
  home_away = matches_data$home_away,
  opponent_rank = matches_data$opponent_rank,
  goals_scored = matches_data$goals_scored,
  fitted = round(fitted(goals1), 3),
  std_res = round(std_res, 3),
  leverage = round(lev, 3),
  cooks_d = round(cooks, 3)
)
diag_check[abs(std_res) > 2 | cooks > (4 / n) | lev > (2 * p / n), ]

# Diagnostic plots (2x2 layout, export from RStudio Plots pane)
par(mfrow = c(2, 2))

plot(fitted(goals1), std_res, pch = 16,
     xlab = "Fitted values", ylab = "Standardised deviance residuals",
     main = "Residuals vs Fitted")
abline(h = c(-2, 0, 2), lty = 2, col = c("grey", "red", "grey"))

qqnorm(std_res, pch = 16, main = "Normal Q-Q Plot")
qqline(std_res, col = "red", lty = 2)

plot(cooks, type = "h", xlab = "Match index", ylab = "Cook's distance",
     main = "Cook's Distance")
abline(h = 4 / n, lty = 2, col = "red")

plot(lev, std_res, pch = 16,
     xlab = "Leverage", ylab = "Standardised deviance residuals",
     main = "Residuals vs Leverage")
abline(h = c(-2, 0, 2), lty = 2, col = c("grey", "red", "grey"))
abline(v = 2 * p / n, lty = 2, col = "red")

par(mfrow = c(1, 1))

# --- 3. Sensitivity analysis without the 8-goal match ---
matches_no8 <- subset(matches_data, goals_scored != 8)
goals_no8 <- glm(goals_scored ~ home_away + opponent_rank,
                 family = poisson, data = matches_no8)
summary(goals_no8)
drop1(goals_no8, test = "Chisq")

# Goodness of fit and dispersion without the 8-goal match
1 - pchisq(goals_no8$deviance, goals_no8$df.residual)
sum(residuals(goals_no8, type = "pearson")^2) / goals_no8$df.residual

# --- 4. Alternative models (if overdispersion is an issue) ---
# Quasi-Poisson model
goals_qpois <- glm(goals_scored ~ home_away + opponent_rank,
                   family = quasipoisson, data = matches_data)
summary(goals_qpois)
drop1(goals_qpois, test = "F")

# Negative Binomial model
goals_nb <- glm.nb(goals_scored ~ home_away + opponent_rank, data = matches_data)
summary(goals_nb)
AIC(goals1, goals_nb)

# --- 5. Scoring-rate ratios and 95% confidence intervals ---
# Standard Poisson (full data)
exp(cbind(RR = coef(goals1), confint(goals1)))

# Quasi-Poisson (full data)
exp(cbind(RR = coef(goals_qpois), confint(goals_qpois)))

# Standard Poisson (excluding 8-goal match)
exp(cbind(RR = coef(goals_no8), confint(goals_no8)))

# 10-place difference in opponent rank (full Poisson model)
exp(10 * coef(goals1)["opponent_rank"])
exp(10 * confint(goals1)["opponent_rank", ])