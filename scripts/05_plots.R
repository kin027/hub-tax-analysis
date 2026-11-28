#Load libraries
library(here)
library(dplyr)
library(ggplot2)
library(scales)

#Load RDS Files
final_data_df <- readRDS(here("processed_data", "final_data.rds"))
t100_airport_metrics_df <- readRDS(here("processed_data", "t100_airport_metrics.rds"))

# Refit the regression from 04_regression.R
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

hubs <- c("ATL", "DTW", "MSP", "SLC")


#PLOT 1: Delta Seat Share at 20 Busiest Airports
plot_share <- t100_airport_metrics_df %>%
  mutate(seat_rank = rank(-total_departing_seats)) %>%
  filter(seat_rank <= 20 | origin %in% hubs) %>%
  mutate(hub = ifelse(origin %in% hubs, "Delta hub", "Other airport")) %>%
  ggplot(aes(
    x = reorder(origin, dl_departing_seat_share),
    y = dl_departing_seat_share,
    fill = hub
  )) +
  geom_col() +
  coord_flip() +
  scale_y_continuous(labels = percent) +
  scale_fill_manual(values = c("Delta hub" = "#C8102E", "Other airport" = "grey65")) +
  labs(
    x = NULL, y = "Delta's Share of Departing Seats", fill = NULL,
    title = "Delta Dominates its Four Hubs",
    subtitle = "The 20 busiest airports that Delta serves plus all four Delta hubs, June 2026 (T-100)"
  ) +
  theme_minimal(base_size = 13)
ggsave(here("figures", "01_delta_seat_share.png"), plot_share,
       width = 8, height = 6, dpi = 300)


#PLOT 2: Raw relationship, Fare vs Delta Share
plot_raw <- ggplot(final_data_df, aes(
  x = max_dl_departing_seat_share,
  y = median_fare
)) +
  geom_point(alpha = 0.25) +
  geom_smooth(method = "lm", se = TRUE, color = "#C8102E") +
  scale_x_continuous(labels = percent) +
  scale_y_log10(labels = label_dollar(accuracy = 1)) +
  labs(
    x = "Delta's Departing Seat Share (highest one of the two endpoints)",
    y = "Median Fare (log scale)",
    title = "Fares Rise with Delta's Dominance",
    subtitle = "Raw relationship before controls. Each point is a route and purchase window"
  ) +
  theme_minimal(base_size = 13)
ggsave(here("figures", "02_fare_vs_share_raw.png"), plot_raw,
       width = 8, height = 5, dpi = 300)


#PLOT 3: Predicted fare with all controls held constant
new_data <- data.frame(
  max_dl_departing_seat_share = seq(
    round(min(final_data_df$max_dl_departing_seat_share), 2),
    round(max(final_data_df$max_dl_departing_seat_share), 2),
    by = 0.01
  ),
  purchase_window_group = factor("22-90 days",
                                 levels = levels(final_data_df$purchase_window_group)),
  non_stop_miles = median(final_data_df$non_stop_miles),
  dl_load_factor = median(final_data_df$dl_load_factor),
  dl_route_seat_share = median(final_data_df$dl_route_seat_share),
  total_departing_seats_origin = median(final_data_df$total_departing_seats_origin),
  total_departing_seats_dest = median(final_data_df$total_departing_seats_dest)
)
pred <- predict(m, newdata = new_data, interval = "confidence")
pred_df <- cbind(new_data, exp(pred))
plot_pred <- ggplot(pred_df, aes(x = max_dl_departing_seat_share, y = fit)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), fill = "#C8102E", alpha = 0.2) +
  geom_line(color = "#C8102E", linewidth = 1.2) +
  geom_point(
    data = pred_df %>% filter(round(max_dl_departing_seat_share, 2) %in% c(0.20, 0.74)),
    color = "#C8102E", size = 3
  ) +
  geom_text(
    data = pred_df %>% filter(round(max_dl_departing_seat_share, 2) %in% c(0.20, 0.74)),
    aes(label = dollar(fit, accuracy = 1)),
    vjust = -1.2, size = 4.5
  ) +
  scale_x_continuous(labels = percent) +
  scale_y_continuous(labels = dollar) +
  labs(
    x = "Delta's Departing Seat Share (highest one of the two endpoints)",
    y = "Predicted Median Fare",
    title = "The Hub Tax: Predicted Fare as Delta's Dominance Rises",
    subtitle = "Other variables held at their medians. Booked 22-90 days ahead, shaded at 95% CI"
  ) +
  theme_minimal(base_size = 13)
ggsave(here("figures", "03_predicted_fare.png"), plot_pred,
       width = 8, height = 5, dpi = 300)
# Dollar figures rounding
pred_df %>%
  filter(round(max_dl_departing_seat_share, 2) %in% c(0.20, 0.74)) %>%
  select(max_dl_departing_seat_share, fit, lwr, upr) %>%
  print()


#PLOT 4: Fares by Purchase Window
plot_window <- ggplot(final_data_df, aes(
  x = purchase_window_group,
  y = median_fare
)) +
  geom_boxplot(fill = "grey85", outlier.alpha = 0.3) +
  scale_x_discrete(labels = c("91+ days", "22–90 days", "21 days or fewer")) +
  scale_y_continuous(labels = dollar) +
  labs(
    x = "Days Purchased Before Departure",
    y = "Median Fare",
    title = "Booking Closer to Departure Costs More",
    subtitle = "Controlled for in regression"
  ) +
  theme_minimal(base_size = 13)
ggsave(here("figures", "04_fare_by_purchase_window.png"), plot_window,
       width = 8, height = 5, dpi = 300)


#PLOT 5: Regression Diagnostics
# Full charts: Residual vs Fitted, Q-Q Residuals, Scale-Location, Residuals vs Leverage
png(here("figures", "05_regression_diagnostics.png"),
    width = 10, height = 8, units = "in", res = 300)
par(mfrow = c(2, 2))
plot(m)
dev.off()