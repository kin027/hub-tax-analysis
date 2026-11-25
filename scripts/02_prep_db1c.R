# ---- LOAD LIBRARIES ----

# Use here to get file directory
library(here)

# Use data.table for more efficient file loading
library(data.table)

# Use dplyr to subset and clean the data
library(dplyr)

# Use janitor to rename columns with clean_names
library(janitor)

# ---- LOAD DB1C DATA ----

# Load data
db1c_df <- fread(here("raw_data", "DB1C.MARKET.202606.16SEP2026.csv"), select = c("MktCoupons", "SchFlMonth", "Origin", "Dest", "OpCarrier", "Passengers", "MktAmount", "PurchaseWindowGroup", "NonStopMiles")) %>%
  clean_names()

# Subset data
db1c_df <- db1c_df %>%
  filter(sch_fl_month == 6) %>%
  filter(mkt_coupons == 1) %>%
  filter(passengers == 1) %>%
  filter(op_carrier == "DL") %>%
  select(-sch_fl_month, -mkt_coupons, -passengers)

# ---- CLEAN DATA ----

# Drop rows with any value being NA
# Eliminate outlier fares (e.g. award tickets)
# Convert PurchaseWindowGroup to factor variable
db1c_df <- db1c_df %>%
  filter(rowSums(is.na(db1c_df)) == 0) %>%
  filter(mkt_amount >= 20 & mkt_amount <= 2000) %>%
  mutate(purchase_window_group = factor(
    purchase_window_group,
    levels = c("91UP", "2290", "21AP"),
    labels = c(">=91 days", "22-90 days", "<=21 days")
  ))

# ---- PREP DATA ----

# Group by route
db1c_prepped_df <- db1c_df %>%
  group_by(origin, dest, purchase_window_group, non_stop_miles) %>%
  # Summarize each route by fare info
  summarize(
    median_fare = median(mkt_amount, na.rm = TRUE),
    log_median_fare = log(median(mkt_amount, na.rm = TRUE)),
    records_count = n(),
    .groups = "drop"
  ) %>%
  # Keep only rows with at least 10 records to mitigate wild single ticket noise
  filter(records_count >= 10) %>%
  # Drop records_count column
  select(-records_count)

# Save db1c_prepped_df into a .rds file in processed_data folder
saveRDS(db1c_prepped_df, file = here(
  "processed_data",
  "db1c_prepped.rds"
))
