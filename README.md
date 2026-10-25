# Hub Tax Analysis

## Overview



### Key Insights



## Getting Started

<details>
<summary>Setup and execution instructions</summary>
</details>

## Libraries Used

- tidyr (to clean the data)

- dplyr (to manipulate the data)

- ggplot2 (to create the data visualizations)

## Data Sources

We downloaded data from the Bureau of Transportation Statistics (BTS), a part of the U.S. Department of Transportation. Airlines report their traffic data to the BTS each month.

- [BTS Airline Origin and Destination Survey (DB1C) Market table](https://www.bts.gov/topics/airlines-and-airports/origin-and-destination-survey-data-market)
  - Provides detailed ticket information from a 40% random sample of all U.S. domestic flown airline tickets (typically selected by ticket numbers ending in 0, 2, 7, or 9)
  - Released monthly with a 75-day lag to ensure data quality
  - We used data for June 2026

- [BTS Air Carrier Statistics (Form 41 Traffic) T-100 Domestic Segment (All Carriers) table](https://www.transtats.bts.gov/DatabaseInfo.asp?QO_VQ=EEE)
  - Identifies airport pairs connected with a nonstop flight
  - Released monthly with a 2-3 month lag to ensure data quality
  - We included the DepScheduled, Seats, Origin, Dest, Year, Month, and Class columns and used data for June 2026

## Limitations