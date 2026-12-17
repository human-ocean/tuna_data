################################################################################
# Check and export overlapping cells - Longline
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

yearly_ll <- readRDS("data/processed/01_bound/allrfmo_year_5deg_longline.rds")
monthly_ll <- readRDS("data/processed/01_bound/allrfmo_month_5deg_longline.rds")
yearly_flag_ll <- readRDS("data/processed/01_bound/allrfmo_year_5deg_longline_flag.rds")
monthly_flag_ll <- readRDS("data/processed/01_bound/allrfmo_month_5deg_longline_flag.rds")

# Find overlaps ----------------------------------------------------------------
# Detect yearly overlaps (no flag)
yearly_ll_overlap <- yearly_ll |>
  group_by(lat, lon, year) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Detect monthly overlaps (no flag)
monthly_ll_overlap <- monthly_ll |>
  group_by(lat, lon, year, month) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Detect overlaps in yearly flag data
yearly_flag_ll_overlap <- yearly_flag_ll |>
  group_by(lat, lon, year) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Detect overlaps in monthly flag data
monthly_flag_ll_overlap <- monthly_flag_ll |>
  group_by(lat, lon, year, month) |>
  filter(n_distinct(rfmo) >= 2) |>
  ungroup()

# Save overlap cells -----------------------------------------------------------
yearly_ll_overlap_cells <- yearly_ll_overlap |>
  distinct(lat, lon, year)

monthly_ll_overlap_cells <- monthly_ll_overlap |>
  distinct(lat, lon, year, month)

yearly_flag_ll_overlap_cells <- yearly_flag_ll_overlap |>
  distinct(lat, lon, year)

monthly_flag_ll_overlap_cells <- monthly_flag_ll_overlap |>
  distinct(lat, lon, year, month)

# EXPORT #######################################################################

saveRDS(
  yearly_ll_overlap_cells,
  "data/processed/01_bound/yearly_overlap_cells_longline.rds"
)

saveRDS(
  monthly_ll_overlap_cells,
  "data/processed/01_bound/monthly_overlap_cells_longline.rds"
)

saveRDS(
  yearly_flag_ll_overlap_cells,
  "data/processed/01_bound/yearly_flag_overlap_cells_longline.rds"
)

saveRDS(
  monthly_flag_ll_overlap_cells,
  "data/processed/01_bound/monthly_flag_overlap_cells_longline.rds"
)

