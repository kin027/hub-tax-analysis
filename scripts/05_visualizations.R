# ---- LOAD LIBRARIES ----

library(here)
library(dplyr)
library(ggplot2)

# ---- LOAD RDS FILES ----

final_data_df <- readRDS(here("processed_data", "final_data.rds"))

# ---- CALCULATE ----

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
plot(m)

# ---- Exploratory Plot ----

ggplot(data = final_data_df, mapping = aes(
  x = max_dl_departing_seat_share,
  y = log_median_fare,
  color = purchase_window_group,
), ) +
  geom_point(
    alpha = 0.50,
    shape = 1
  ) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(labels = scales::percent_format(accuracy = 1)) +
  labs(
    x = "Max. Endpoint Seat Share for Delta",
    y = "Log Median Fare (ln USD)", color = "Purchase Window"
  ) +
  theme_classic()
