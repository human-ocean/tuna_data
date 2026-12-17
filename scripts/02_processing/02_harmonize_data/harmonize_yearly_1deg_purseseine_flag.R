################################################################################
# Harmonize purse seine yearly, 1x1 degree flag data
################################################################################
#
# Emily Rodriguez
# ecr108@miami.edu
#
# This script harmonizes purse seine tuna data from the bound dataset (IATTC,
# ICCAT, IOTC, and WCPFC) to resolve overlapping cells between any two or more
# RFMOs. The RFMO with higher `effort_day` reported was kept. If the
# reporting was the same, `effort_set` was considered next. If tied, the record
# is kept following the priority order WCPFC > IATTC > IOTC > ICCAT. Data points
# that fall on land are also removed.
#
# The output is the final harmonized yearly, flag-level, 1x1 degree purse
# seine dataset.
#
#
################################################################################

# SET UP #######################################################################

# Load packages ----------------------------------------------------------------
library(tidyverse)
library(sf)
library(rnaturalearth)

# RFMO priority for breaking ties in overlapping cells ------------------------
# Used only when effort_day and effort_set cannot distinguish overlapping records
rfmo_priority <- c("wcpfc", "iattc", "iotc", "iccat")

# Load data --------------------------------------------------------------------

yearly_flag_bound <- readRDS("data/processed/01_bound/allrfmo_year_1deg_purseseine_flag.rds")
yearly_overlap_cells <- readRDS("data/processed/01_bound/yearly_flag_overlap_cells_purseseine.rds")

# Load spatial data ------------------------------------------------------------

countries <- ne_countries(
  scale = "medium",
  returnclass = "sf"
)

# PROCESSING ###################################################################

# Harmonize --------------------------------------------------------------------

yearly_flag <- yearly_flag_bound |>

  # Mark overlapping cells
  left_join(yearly_overlap_cells |> mutate(overlap = TRUE),
            by = c("lat", "lon", "year")) |>
  group_by(lat, lon, year, flag) |>

  # Rank by highest fishing days, then sets, then RFMO priority
  arrange(
    desc(effort_day),
    desc(effort_set),
    match(rfmo, rfmo_priority),
    .by_group = TRUE
  ) |>
  # Keep:
  #   - all non-overlap rows
  #   - the RFMO with highest fishing days
  #   - if days tie, the RFMO with highest sets
  #   - if both tie, the highest priority RFMO (WCPFC first)
  filter(is.na(overlap) | row_number() == 1) |>

  ungroup() |>
  select(-overlap)

# Remove points that fall on land ----------------------------------------------

yearly_flag_final <- yearly_flag |>
  st_as_sf(
    coords = c("lon", "lat"),
    crs = 4326,
    remove = FALSE
  ) |>
  filter(
    lengths(st_within(geometry, countries)) == 0
  ) |>
  st_drop_geometry()

# EXPORT #######################################################################
saveRDS(yearly_flag_final, "data/output/allrfmo_year_1deg_purseseine_flag.rds")

