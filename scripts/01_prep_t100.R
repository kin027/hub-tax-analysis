# ---- LOAD LIBRARIES ----

# Use here to get file directory
library(here)

# Use readxl to read an Excel file
library(readxl)

# Use dplyr to subset and clean the data
library(dplyr)

# Use janitor to rename columns with clean_names
library(janitor)

# ---- LOAD T-100 DATA ----

# Load T-100
t100_df <- read_excel(here(
  "raw_data",
  "T_T100D_SEGMENT_ALL_CARRIER_JUN_2026.xlsx"
)) %>%
  clean_names()

# Subset data to only CLASS == "F" (Scheduled Passenger/ Cargo Service),
# DEPARTURES_SCHEDULED > 0, and SEATS > 0
t100_df <- t100_df %>%
  filter(class == "F") %>%
  filter(departures_scheduled > 0) %>%
  filter(seats > 0)

# ---- CLEAN DATA ----

# ---- PREP DATA ----

# Create lookup df for route metrics (DL load factor, DL route seat share)
t100_route_metrics_df <- t100_df %>%
  group_by(origin, dest, unique_carrier) %>%
  # Sum up passengers and seat counts by carrier
  summarize(
    passengers = sum(passengers, na.rm = TRUE),
    seats = sum(seats, na.rm = TRUE),
    .groups = "drop_last"
  ) %>%
  # Calculate carrier load factor and route-wide seat share (still grouped by
  # origin, dest so sum(seats) totals all carriers)
  mutate(
    load_factor = passengers / seats, total_route_seats = sum(seats),
    route_seat_share = seats / total_route_seats
  ) %>%
  # Subset to Delta
  filter(unique_carrier == "DL") %>%
  # Remove remaining origin, dest grouping metadata
  ungroup() %>%
  # Keep only the join keys and final route metrics
  select(origin, dest,
    dl_load_factor = load_factor,
    dl_route_seat_share = route_seat_share
  )

# Save t100_route_metrics_df into a .rds file in processed_data folder
saveRDS(t100_route_metrics_df, file = here(
  "processed_data",
  "t100_route_metrics.rds"
))

# Create lookup df for airport metrics (departing seats, DL departing
# seat share)
t100_airport_metrics_df <- t100_df %>%
  group_by(origin, unique_carrier) %>%
  # Sum up seat counts by carrier
  summarize(
    departing_seats = sum(seats, na.rm = TRUE),
    .groups = "drop_last"
  ) %>%
  # Calculate total departing seats (still grouped by origin so
  # sum(desparting_seats) totals all carriers)
  mutate(total_departing_seats = sum(departing_seats)) %>%
  # Subset to Delta
  filter(unique_carrier == "DL") %>%
  # Calculate Delta departing seat share
  mutate(dl_departing_seat_share = departing_seats / total_departing_seats) %>%
  # Remove origin grouping metadata
  ungroup() %>%
  # Keep only the join key and final airport metrics
  select(origin, total_departing_seats, dl_departing_seat_share)

# Save t100_airport_metrics_df into a .rds file in processed_data folder
saveRDS(t100_airport_metrics_df, file = here(
  "processed_data",
  "t100_airport_metrics.rds"
))
