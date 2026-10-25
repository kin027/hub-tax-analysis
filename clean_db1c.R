# --- LOAD LIBRARIES ---

# Use here to get file directory
library(here)

# Use data.table for more efficient file loading
library(data.table)

# Use tidyr to drop rows with any value being NA
library(tidyr)

# Use dplyr to subset and clean the data
library(dplyr)

# Use ggplot2 to create the visualizations
library(ggplot2)

# --- LOAD DB1C DATA ---

# Load data
db1c_df <- fread(here("raw_data", "DB1C.MARKET.202606.16SEP2026.csv"), select = c("MktCoupons", "SchFlMonth", "Origin", "Dest", "OpCarrier", "Passengers", "MktAmount", "PurchaseWindowGroup", "NonStopMiles"))

# Subset data
db1c_df <- db1c_df %>%
  filter(SchFlMonth == 6) %>%
  filter(OpCarrier == "DL") %>%
  filter(MktCoupons == 1)

# --- CLEAN DATA ---

# Drop rows with any value being NA
# Eliminate outlier fares (e.g. award tickets)
# Convert PurchaseWindowGroup to factor variable
db1c_df <- db1c_df %>%
  drop_na() %>%
  filter(MktAmount >= 20 & MktAmount <= 2000) %>%
  mutate(
    PurchaseWindowGroup = factor(
      PurchaseWindowGroup,
      levels = c("21AP", "2290", "91UP"),
      labels = c("≤21 days", "22-90 days", "≥91 days")
    )
  )

# --- INITIAL EXPLORATION ---

# Create initial boxplot
ggplot(data = db1c_df, mapping = aes(x = MktAmount)) +
  geom_boxplot() +
  labs(x = "Market Amount") +
  theme_classic() +
  theme(
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank()
  )

summary(db1c_df$MktAmount)
1.5 * IQR(db1c_df$MktAmount) + quantile(db1c_df$MktAmount, 0.75)
