# ---- LOAD LIBRARIES ----

library(here)
library(dplyr)
library(ggplot2)
library(scales)

# ---- LOAD RDS FILES ----

final_data_df <- readRDS(here("processed_data", "final_data.rds"))
t100_airport_metrics_df <- readRDS(here(
  "processed_data",
  "t100_airport_metrics.rds"
))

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

# ---- Delta's fares rise with hub concentration ----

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

# ---- Bar chart of seat shares ----

delta_hubs_df <- t100_airport_metrics_df %>%
  filter(origin == "ATL" | origin == "DTW" | origin == "MSP" | origin == "SLC" |
    origin == "SEA" | origin == "JFK" | origin == "LGA" |
    origin == "BOS" | origin == "LAX") %>%
  select(-total_departing_seats) %>%
  arrange(desc(dl_departing_seat_share)) %>%
  mutate(origin = factor(origin, levels = origin))

ggplot(data = delta_hubs_df, mapping = aes(y = origin, x = dl_departing_seat_share)) +
  geom_bar(fill = "#C01933", stat = "identity") +
  geom_text(
    aes(label = percent(dl_departing_seat_share, accuracy = 0.01)),
    hjust = -0.15
  ) +
  labs(
    x = "Delta Mainline Departing Seat Share",
    y = "Delta Hub"
  ) +
  scale_x_continuous(
    limits = c(0, 1),
    labels = percent_format(accuracy = 1),
    expand = c(0, 0)
  ) +
  theme_classic() +
  theme(plot.margin = margin(t = 10, r = 25, b = 10, l = 10))
