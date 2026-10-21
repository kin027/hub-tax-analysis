# Install here
# install.packages("here")
library(here)
library(data.table)

# Load dplyr
library(dplyr)

# Load T-100
t100_df <- fread(here("original_data", "t100_june_2026.csv"))

# Subset records to only CLASS == "F" (Scheduled Passenger/ Cargo Service), DEPARTURES_SCHEDULED > 0, and SEATS > 0
t100_df <- t100_df %>%
  filter(CLASS == "F") %>%
  filter(DEPARTURES_SCHEDULED > 0) %>%
  filter(SEATS > 0)
