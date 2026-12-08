matches_data <- read.csv("ashford_matches.csv")

head(matches_data)
names(matches_data)

# Assign Wins/Losses/Draws
matches_data$result <- ifelse(
  matches_data$goals_scored > matches_data$goals_conceded, "Win",
  ifelse(matches_data$goals_scored < matches_data$goals_conceded,
         "Loss", "Draw")
)

# Tell R that these categories have an order
matches_data$result <- ordered(
  matches_data$result,
  levels = c("Loss", "Draw", "Win")
)

# Make Away the reference category
matches_data$home_away <- factor(
  matches_data$home_away,
  levels = c("Away", "Home")
)

# Compare results at home and away
table(matches_data$home_away, matches_data$result)

# Fit proportional odds model
library(MASS)

polr1 <- polr(
  result ~ home_away + opponent_rank,
  data = matches_data,
  Hess = TRUE
)

summary(polr1)

# Both coefficients are positive, suggesting better results at home and against opponents with a larger rank number—that is, teams finishing lower in the leagu
# exponentiate coefficients
exp(coef(polr1))

# add interaction
polr2 <- polr(
  result ~ home_away * opponent_rank,
  data = matches_data,
  Hess = TRUE
)

# Compare the additive and interaction models
anova(polr1, polr2, test = "Chisq")
AIC(polr1, polr2)
#Interaction not significant (p = 0.600); retained the additive model due to lower AIC (90.87 vs 92.60)
# check proportional odds assumption
# Loss versus Draw/Win
split1 <- glm(
  I(result == "Loss") ~ home_away + opponent_rank,
  family = binomial,
  data = matches_data
)

# Loss/Draw versus Win
split2 <- glm(
  I(result != "Win") ~ home_away + opponent_rank,
  family = binomial,
  data = matches_data
)
# Coefficients had consistent directions across thresholds, but differed in magnitude, particularly for opponent rank. The proportional odds assumption is therefore treated cautiously.
# Compare Home and Away against different opponent ranks
new_matches <- expand.grid(
  home_away = c("Away", "Home"),
  opponent_rank = c(5, 12, 20)
)

# Predicted probabilities of Loss, Draw and Win
probs <- predict(polr1, newdata = new_matches, type = "probs")

cbind(new_matches, round(probs, 3))

# Compare the coefficients
rbind(coef(split1), coef(split2))
