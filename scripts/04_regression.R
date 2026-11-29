# ---- LOAD LIBRARIES ----

library(here)
library(dplyr)

# ---- LOAD RDS FILES ----

final_data_df <- readRDS(here("processed_data", "final_data.rds"))

# ---- RUN REGRESSION ----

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
PCT_CHANGE <- 0.01

beta_1_est <-
  (exp(results$coefficients["max_dl_departing_seat_share", "Estimate"] *
    PCT_CHANGE) - 1) * 100

beta_1_p_value <-
  results$coefficients["max_dl_departing_seat_share", "Pr(>|t|)"]

beta_1_95_ci <- (exp(ci["max_dl_departing_seat_share", ] * PCT_CHANGE) - 1) *
  100

intercept_est <- exp(results$coefficients["(Intercept)", "Estimate"])

intercept_95_ci <- exp(ci["(Intercept)", ])

# Conclude

# We are 95% confident that the true slope between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route, holding all other variables constant, is captured in the interval from 0.546 to 0.676.

# We are 95% confident that the true intercept between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route, holding all other variables constant, is captured in the interval from 4.85 to 5.08.

# Assuming there is no linear relation between the natural log of median fares and the maximum departing seat share of Delta at either endpoint of any route and the natural log of median fares, there is a 1.82 * 10^-71 probability of getting a sample slope of 0.6109 or more purely by chance. Since p-value =1.82 * 10^-71 < 0.05 = alpha, we reject H_0. There is convincing evidence of a positive linear relation between maximum Delta market share and the natural log of median fares, i.e. that Delta charges a hub tax, when all other variables are held constant.
