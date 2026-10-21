# Install here
# install.packages("here")
library(here)
library(data.table)

# Load T-100
t100_df <- fread(here("original_data", "t100_june_2026.csv"))
