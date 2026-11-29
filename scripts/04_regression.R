# ---- LOAD LIBRARIES ----

library(here)
library(dplyr)

# ---- LOAD RDS FILES ----

final_data_df <- readRDS(here("processed_data", "final_data.rds"))

# ---- RUN REGRESSION ----

# Choose

# Procedure: t test for slope
# H_0: beta_1 = 0
# H_A: beta_1 =/= 0

# Check

# Linear outcome in the predictors (Residuals vs. Fitted): Red line pretty much
# sits on 0.0 (except for at the end, but no concerning pattern there). Yes

# Independent errors (structural check): Same route may appear up to 3 times,
# once per purchase window group, so not strictly independent. Proceed with
# caution

# Normally distributed errors (Q-Q Residuals): Points almost perfectly hug
# diagonal line, n = 2708, so CLT applies. Yes

# Equal SD (Scale-Location): Red line is roughly horizontal and cloud of points
# does not form a pattern. Yes

# Random sample: DB1C is a 40% random sample of tickets. Yes

# Calculate

m <- lm(
  log_median_fare ~ max_dl_departing_seat_share +
    purchase_window_group +
    non_stop_miles +
    dl_load_factor +
    dl_route_seat_share +
    total_departing_seats_origin +
    total_departing_seats_dest,
  data = final_data_df
)
results <- summary(m)
ci <- confint(m, level = 0.95)

# Extract specific values
max_dl_departing_seat_share_est <-
  results$coefficients["max_dl_departing_seat_share", "Estimate"]

max_dl_departing_seat_share_p_value <-
  results$coefficients["max_dl_departing_seat_share", "Pr(>|t|)"]

max_dl_departing_seat_share_95_ci <- ci["max_dl_departing_seat_share", ]

intercept_est <- results$coefficients["(Intercept)", "Estimate"]

intercept_p_value <-
  results$coefficients["(Intercept)", "Pr(>|t|)"]

intercept_95_ci <- ci["(Intercept)", ]

# Conclude

# We are 95% confident that the true slope between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route, holding all other variables constant, is captured in the interval from 0.546 to 0.676.

# We are 95% confident that the true intercept between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route, holding all other variables constant, is captured in the interval from 4.85 to 5.08.

# Assuming there is no linear relation between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route and the natural log of median fares, there is a 1.82 * 10^-71 probability of getting a sample slope of 0.6109 or more purely by chance. Since p-value =1.82 * 10^-71 < 0.05 = alpha, we reject H_0. There is convincing evidence of a positive linear relation between maximum Delta market share and the natural log of median fares, i.e. that Delta charges a hub tax, when all other variables are held constant.
