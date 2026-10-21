# Install here
# install.packages("here")
library(here)
library(data.table)

# Load necessary columns in DB1C
load_cols <- c("MktCoupons", "SchFlMo", "Origin", "Destination", "PurchaseWindowGroup", "NonStopMiles", "MktAmt", "MktCarrier")

db1c_df <- fread(here("original_data", "db1c_june_2026.csv"), select = load_cols)

#
