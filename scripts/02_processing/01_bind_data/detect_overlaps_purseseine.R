################################################################################
# Check and export overlapping cells - Purse seine
################################################################################
#
# Emily Rodriguez
# ecr108@miami.edu
#
# This script defines overlapping cells between any two or more RFMOs at the monthly,
# yearly, and yearly flag level and exports an .rds file of overlaps to be
# used in cleaning bound scripts.
#
################################################################################

# Load packages ----------------------------------------------------------------
library(tidyverse)

# Load data --------------------------------------------------------------------
yearly <- readRDS("data/processed/01_bound/allrfmo_year_1deg_purseseine.rds")
monthly <- readRDS("data/processed/01_bound/allrfmo_month_1deg_purseseine.rds")
yearly_flag <- readRDS("data/processed/01_bound/allrfmo_year_1deg_purseseine_flag.rds")


# Find overlaps ----------------------------------------------------------------
# Detect yearly overlaps
yearly_overlap <- yearly |>
  group_by(lat, lon, year) |>
  filter(n_distinct(rfmo) >= 2) |>   # keep only cells reported by more than one RFMO
  ungroup()

# Detect monthly overlaps
monthly_overlap <- monthly |>
  group_by(lat, lon, year, month) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Detect overlaps in yearly flag data
yearly_flag_overlap <- yearly_flag |>
  group_by(lat, lon, year) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Save cells -------------------------------------------------------------------
yearly_overlap_cells <- yearly_overlap |>
  distinct(lat, lon, year)

monthly_overlap_cells <- monthly_overlap |>
  distinct(lat, lon, year, month)

yearly_flag_overlap_cells <- yearly_flag_overlap |>
  distinct(lat, lon, year)

# EXPORT #######################################################################

saveRDS(yearly_overlap_cells, "data/processed/01_bound/yearly_overlap_cells_purseseine.rds")
saveRDS(monthly_overlap_cells,"data/processed/01_bound/monthly_overlap_cells_purseseine.rds")
saveRDS(yearly_flag_overlap_cells,"data/processed/01_bound/yearly_flag_overlap_cells_purseseine.rds")

