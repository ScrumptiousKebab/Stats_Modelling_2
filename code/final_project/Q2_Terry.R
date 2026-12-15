# Q2: How are home advantage and opponent strength associated with the number of goals Ashford United scores
# reading in and checking data
matches_data <- read.csv("ashford_matches.csv")
players_data <- read.csv("league_players.csv")
head(matches_data)
str(matches_data)
summary(matches_data)

# EXPLORING DATA
#table of home and away matches
table(matches_data$home_away)
#23 matches each

# check for missing values
colSums(is.na(matches_data))

# mean goals scored at home and away
aggregate(goals_scored ~ home_away, data = matches_data, FUN = mean)

# median goals scored at home and away
aggregate(goals_scored ~ home_away, data = matches_data, FUN = median)

# variance of goals scored at home and away
aggregate(goals_scored ~ home_away, data = matches_data, FUN = var)

# frequency of each goal count, split by home/away
table(matches_data$goals_scored, matches_data$home_away)

# goals scored against opponent rank, showing home and away
plot(matches_data$opponent_rank, matches_data$goals_scored,
     col = ifelse(matches_data$home_away == "Home", "blue", "red"),
     pch = ifelse(matches_data$home_away == "Home", 16, 1),
     xlab = "Opponent rank (1 = highest placed)",
     ylab = "Goals scored",
     main = "Goals scored by opponent rank and venue")

legend("topleft",
       legend = c("Home", "Away"),
       col = c("blue", "red"),
       pch = c(16, 1))

# record a win as 1, otherwise 0
matches_data$win <- ifelse(
  matches_data$goals_scored > matches_data$goals_conceded, 1, 0
)

# total wins at home and away
aggregate(win ~ home_away, data = matches_data, FUN = sum)

#FITTING MODEL
# convert home/away to a factor to compare Home against Away (reference category)
matches_data$home_away <- as.factor(matches_data$home_away)

#fit initial model using Poisson regression
goals1 <- glm(goals_scored ~ home_away + opponent_rank,
              family = poisson, data = matches_data)
summary(goals1)
# exponentiate to get rate ratios
exp(coef(goals1))

#fit model with added interaction between venue and opponent rank
goals2 <- glm(goals_scored ~ home_away * opponent_rank,
              family = poisson, data = matches_data)

summary(goals2)

# p value of interaction is high, test wether interaction can be removed
drop1(goals2, test = "Chisq")
# p value of 0.55 - means we can get rid of interaction and retain additive model
# now test wether we can drop explanatory variables from additive model
drop1(goals1, test = "Chisq")
#keep both explanatory variables

