## Q3. Playing position, training load and season minutes

Among 620 players across 24 clubs, average season minutes ranged from 2,108 for forwards to 3,335 for goalkeepers. Mean minutes also increased across training-load scores, from 2,109 at level 1 to 2,803 at level 5. These unadjusted patterns motivated a multiple linear regression of season minutes on playing position and training load.

Minutes played is quantitative, so linear regression models its conditional mean in the original units. Position was treated as a four-level factor, with defenders as the reference group. Training load (scored 1–5) was entered as a numerical predictor centred at 3. We compared this additive specification with an interaction, a categorical treatment of training load and a model adding age, BMI and previous injuries.

**Table Q3.1. Estimated differences in mean season minutes (95% club-clustered confidence intervals).**

| Comparison | Difference (minutes) | 95% CI |
|---|---:|---:|
| Forward vs defender | −622 | −750 to −493 |
| Goalkeeper vs defender | +578 | +401 to +756 |
| Midfielder vs defender | −322 | −472 to −171 |
| Training load (+1 point) | +144 | +102 to +185 |

The additive model explained 28.0% of the variation (adjusted R² = 27.5%). Position alone explained 23.9%; adding training load increased R² by 4.1 percentage points. Conventional partial F-tests supported both predictors (position: F(3, 615) = 66.87; training load: F(1, 615) = 34.99; both p < 0.001). The interaction (F(3, 612) = 1.62, p = 0.184), categorical training load (F(3, 612) = 0.40, p = 0.750) and additional player characteristics (F(3, 612) = 0.18, p = 0.910) did not provide sufficient evidence of improved fit. The additive model also had the lowest AIC (9,707.76; interaction model 9,708.85). Club-clustered Wald tests supported the same decisions.

At the same training-load score, goalkeepers played an estimated 578 more minutes than defenders, while forwards and midfielders played fewer. Within a position, a one-point higher training-load score was associated with 144 additional minutes. These are adjusted associations, not causal effects.

Residual plots showed no pronounced curvature, although the scale-location plot suggested somewhat lower residual spread at higher fitted values. The Shapiro–Wilk test (p = 0.512) and studentized Breusch–Pagan test (p = 0.168) gave no strong evidence against normality or constant variance; neither test proves the assumptions hold. The largest Cook's distance was 0.0277 (row 531), and 28 observations exceeded the 4/n screening threshold. Removing the most influential observation changed the training-load estimate only slightly (145 minutes). Adding club fixed effects gave an estimate of 134 minutes.

Sixteen players had the maximum observed 3,960 minutes, including 12 goalkeepers. Excluding these observations reduced the goalkeeper contrast to 452 minutes, so the size of this contrast is sensitive to players at the upper boundary. All observations were retained in the primary model. Club-clustered intervals use a CR1 correction and a t reference with 23 degrees of freedom; inference remains approximate with 24 clubs. The results are limited by the 28.0% of variation explained and the unknown timing of training load relative to accumulated playing time.
