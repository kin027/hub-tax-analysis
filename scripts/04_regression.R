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
