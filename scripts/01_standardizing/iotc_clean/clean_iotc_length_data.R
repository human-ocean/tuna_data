################################################################################
# Clean IOTC length data
################################################################################
#
# Emily Rodriguez
# ecr108@miami.edu
#
# This R script cleans length data from the IOTC. The script produces two
# datasets: one for longline data and one for purse seine data.
#
################################################################################

# SET UP #######################################################################

## Load packages ---------------------------------------------------------------
library(tidyverse)

## Load data -------------------------------------------------------------------
bet_length_raw <- read_csv("data/raw/iotc/length_data/IOTC-2026-WPTT28-DATA06-BET-1965-2025/IOTC-2026-WPTT28-DATA06-BET-1965-2025-MELTED-FORMAT.csv")
skj_length_raw <- read_csv("data/raw/iotc/length_data/IOTC-2026-WPTT28DP-DATA05-SKJ-1982-2024/IOTC-2026-WPTT28(DP)-DATA05-SKJ-1982-2024-MELTED-FORMAT.csv")
yft_length_raw <- read_csv("data/raw/iotc/length_data/IOTC-2025-WPTT27-DATA06_SF_YFT/IOTC-2025-WPTT27-DATA06_SF_YFT.csv")

# Combine datasets

common_cols <- c(
  "FLEET_CODE",
  "YEAR",
  "MONTH_START",
  "MONTH_END",
  "FISHING_GROUND_CODE",
  "GEAR_CODE",
  "SCHOOL_TYPE_CODE",
  "SPECIES_CODE",
  "RAISE_CODE",
  "CLASS_LOW",
  "CLASS_HIGH",
  "FISH_COUNT"
)

iotc_length_raw <- bind_rows(
  bet_length_raw |> select(all_of(common_cols)),
  skj_length_raw |> select(all_of(common_cols)),
  yft_length_raw |> select(all_of(common_cols))
)

## Build function to decode and center lat/lon variables -----------------------
#     - IOTC uses the `FISHING_GROUND_CODE` variable to denote the location of reporting
#     - Instead of combining two separate datasets, we decode this variable following the IOTC
#       7-digit CWP code. The first number of the code is the grid resolution, followed by hemisphere,
#       followed by the southern/norther latitude boundary and the western longitude boundary
#       of the cell. These describe the starting boundaries of the cell, not cell centers.

## Build function to decode and center lat/lon variables -----------------------
#     - IOTC uses the `FISHING_GROUND_CODE` variable to denote the location of reporting.
#     - Instead of combining two separate datasets, we decode this variable
#       following the IOTC 7-digit CWP code: [1] grid resolution, [2] quadrant/hemisphere,
#       [3-4] starting latitude (southern boundary in N hemisphere; northern
#       boundary in S hemisphere), and [5-7] western ongitude boundary. These
#       represent the cell corner closest to (0°, 0°), not cell centers.



### 5° grid → offset = 2.5°

decode_and_center <- function(x, offset = 2.5) {
  lat_start <- as.numeric(substr(x, 3, 4))
  lon_start <- as.numeric(substr(x, 5, 7))

  lat <- ifelse(
    substr(x, 2, 2) == "1",
    lat_start + offset,
    -(lat_start + offset)
  )

  lon <- lon_start + offset

  tibble(lat = lat, lon = lon)
}

## Clean data ------------------------------------------------------------------

tuna_species <- c("ALB", "BET", "SKJ", "YFT")
gear_lookup <- c(
  LL = "longline",
  PS = "purse_seine"
)

iotc_tuna_length <- iotc_length_raw |>
  filter(
    str_detect(
      FISHING_GROUND_CODE, "^6[12][0-9]{5}$"), # 5 degree cells only
      SPECIES_CODE %in% tuna_species,
      GEAR_CODE %in% c("LL", "PS")
  ) |>
  mutate(
    rfmo = "iotc",

    # temporal
    year = as.integer(YEAR),
    month = if_else(
      MONTH_START == MONTH_END,
      as.integer(MONTH_START),
      NA_integer_
    ),

    # spatial
    lat = decode_and_center(FISHING_GROUND_CODE)$lat,
    lon = decode_and_center(FISHING_GROUND_CODE)$lon,

    # categorical
    species = SPECIES_CODE,
    gear = recode(GEAR_CODE, !!!gear_lookup, .default = NA_character_),

    # length data (cm)
    length_bin_low = as.numeric(CLASS_LOW),
    length_bin_high = as.numeric(CLASS_HIGH),
    length_interval = length_bin_high - length_bin_low,
    fish_count = as.numeric(FISH_COUNT)
  ) |>
  select(
    rfmo, lon, lat,
    year, month, gear,
    species,
    length_bin_low, length_bin_high,
    length_interval, fish_count
  )

# EXPORT #######################################################################

# Split data by gear type
iotc_tuna_length |>
  filter(!is.na(gear)) |>
  group_split(gear) |>
  walk(function(df) {

    gear_name <- unique(df$gear)

    saveRDS(
      df |> select(-gear),
      file.path("data/processed/iotc", paste0("iotc_length_", gear_name, ".rds"))
    )
  })
