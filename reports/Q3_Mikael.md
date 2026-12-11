## Q3. Playing position, training load and season minutes

Playing time varies substantially across players, making it useful to examine whether position and training intensity explain these differences. Among 620 players across 24 clubs, mean minutes ranged from 2,108 for forwards to 3,335 for goalkeepers and increased from 2,109 at training load 1 to 2,803 at load 5.

We used multiple linear regression to model mean season minutes, with defenders as the reference group and training load centred at 3. Partial F-tests supported including position and training load (both p < 0.001). Adding their interaction (p = 0.184), treating load as categorical (p = 0.750), or jointly adding age, BMI and previous injuries (p = 0.910) did not provide sufficient evidence of improved fit. The additive model had the lowest AIC (9,707.76), although the interaction model was close (9,708.85). Club-clustered Wald tests supported the same selection decisions.

**Table [number]. Estimated differences in mean season minutes (95% club-clustered confidence intervals).**

| Comparison | Difference (minutes) | 95% CI |
|---|---:|---:|
| Forward vs defender | −622 | −750 to −493 |
| Goalkeeper vs defender | +578 | +401 to +756 |
| Midfielder vs defender | −322 | −472 to −171 |
| Training load (+1 point) | +144 | +102 to +185 |

At equal training load, goalkeepers played more minutes than defenders, while midfielders and forwards played fewer. Within a position, each additional training-load point was associated with 144 more minutes (2.4 hours). The model explained 28.0% of observed variation (adjusted R² = 27.5%), so most variation remains unexplained.

Residual plots showed no pronounced curvature, but slightly smaller residual spread at higher fitted values. Breusch–Pagan (p = 0.168) and Shapiro–Wilk (p = 0.512) tests gave no strong evidence against constant variance or normality under conventional assumptions. Allowing for club fixed effects or omitting the most influential observation produced similar training-load estimates (134 and 145 minutes). Excluding the 16 players at the observed maximum of 3,960 minutes reduced the goalkeeper contrast to 452 minutes; all were retained in the main fit. The intervals allow for within-club dependence, although inference with 24 clubs is approximate. These are associations, not causal effects, since the timing of training intensity relative to accumulated playing time is unknown.
