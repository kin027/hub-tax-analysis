# ---- LOAD LIBRARIES ----

library(here)
library(dplyr)

# ---- LOAD RDS FILES ----

db1c_prepped_df <- readRDS(here("processed_data", "db1c_prepped.rds"))

t100_route_metrics_df <- readRDS(here(
  "processed_data",
  "t100_route_metrics.rds"
))

t100_airport_metrics_df <- readRDS(here(
  "processed_data",
  "t100_airport_metrics.rds"
))

# ---- JOIN DATA ----

final_data_df <- db1c_prepped_df %>%
  # Join route metrics with DB1C on origin and dest
  inner_join(t100_route_metrics_df, by = c("origin", "dest")) %>%
  # Join airport metrics with DB1C on origin
  inner_join(t100_airport_metrics_df, by = "origin") %>%
  rename(
    total_departing_seats_origin = total_departing_seats,
    dl_departing_seat_share_origin = dl_departing_seat_share
  ) %>%
  # Join airport metrics with DB1C on dest
  inner_join(t100_airport_metrics_df, by = c("dest" = "origin")) %>%
  rename(
    total_departing_seats_dest = total_departing_seats,
    dl_departing_seat_share_dest = dl_departing_seat_share
  ) %>%
  # Take maximum of origin and dest Delta seat share
  mutate(max_dl_departing_seat_share = pmax(
    dl_departing_seat_share_origin,
    dl_departing_seat_share_dest
  )) %>%
  # Drop individual departing seat share columns
  select(-dl_departing_seat_share_origin, -dl_departing_seat_share_dest)

# Save final_data_df into a .rds file in processed_data folder
saveRDS(final_data_df, file = here(
  "processed_data",
  "final_data.rds"
))
