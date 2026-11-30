# Purpose: Rebuild every bundled dataset in the `falaj` package from the
#          original ministry spreadsheets. Run from the package root.
# Author:  falaj package authors
# Date:    2026-11-29
#
# Source files are NOT shipped with the package. Set `source_root` to the
# directory holding the `data/external/omani_gov/` tree, then source this file.
# Every transformation applied here is recorded in DATA-PROVENANCE.md.

library(readxl)
library(dplyr)
library(lubridate)
library(purrr)
library(stringr)

source_root <- Sys.getenv(
  "FALAJ_SOURCE_ROOT",
  "C:/Users/drali/Documents/ali.altimimi.current-research/RProjects/omani_rainfall"
)
ext <- file.path(source_root, "data/external/omani_gov/wadi_alabyadh")
stopifnot(dir.exists(ext))

# ----------------------------------------------------------------
# Section: helpers
# ----------------------------------------------------------------

# Normalise spreadsheet headers to snake_case, dropping unit parentheticals
# (units are recorded in the roxygen @format block instead).
norm_names <- function(df) {
  n <- names(df)
  n <- gsub("\\(.*?\\)", "", n)
  n <- gsub("[^A-Za-z0-9]+", "_", n)
  n <- tolower(gsub("^_+|_+$", "", n))
  names(df) <- n
  df
}

as_date_col <- function(x) as.Date(x)

# ----------------------------------------------------------------
# Section: falaj Daris discharge (Gov + Habsi gap-fill)
# ----------------------------------------------------------------

read_daris <- function(path, source_label) {
  read_excel(path) |>
    norm_names() |>
    transmute(
      site_id   = as.character(site_id),
      local_id  = as.character(local_id),
      easting   = as.numeric(easting),
      northing  = as.numeric(northing),
      date      = as_date_col(start_date),
      q_m3s     = as.numeric(discharge),
      ec        = suppressWarnings(as.numeric(ec)),
      source    = source_label
    ) |>
    filter(!is.na(date), !is.na(q_m3s))
}

gov   <- read_daris(file.path(ext, "falaj/falaj_daris_discharge.xlsx"), "Gov")
habsi <- read_daris(file.path(ext, "falaj/falaj_daris_discharge_habsi.xlsx"), "Habsi")

# Precedence rule: a government observation always wins; Habsi supplies only
# dates the government record does not cover (chiefly the 1987-1989 gap).
gov_u   <- gov   |> distinct(date, .keep_all = TRUE)
habsi_u <- habsi |> distinct(date, .keep_all = TRUE) |> filter(!date %in% gov_u$date)

daris_q <- bind_rows(gov_u, habsi_u) |>
  arrange(date) |>
  mutate(q_ls = q_m3s * 1000) |>
  select(site_id, local_id, easting, northing, date, q_m3s, q_ls, ec, source)

# ----------------------------------------------------------------
# Section: wadi flash-flood discharge
# ----------------------------------------------------------------

read_flood <- function(path) {
  read_excel(path) |>
    norm_names() |>
    transmute(
      site_id    = as.character(site_id),
      local_id   = str_squish(as.character(local_id)),
      easting    = as.numeric(easting),
      northing   = as.numeric(northing),
      elevation  = as.numeric(elevation),
      date       = as_date_col(start_date),
      flood_m3d  = as.numeric(discharge)
    ) |>
    filter(!is.na(date)) |>
    arrange(date)
}

abyadh_flood <- read_flood(file.path(ext, "flood/wadi_alabyadh_flooding.xlsx"))
tanuf_flood  <- read_flood(file.path(ext, "flood/wadi_tanuf_flooding.xlsx"))

# ----------------------------------------------------------------
# Section: rainfall
# ----------------------------------------------------------------

read_rain_monthly <- function(path, station, elevation_m) {
  read_excel(path) |>
    norm_names() |>
    transmute(
      station   = station,
      elevation = elevation_m,
      date      = as_date_col(date),
      rain_mm   = as.numeric(rain_amount)
    ) |>
    filter(!is.na(date)) |>
    arrange(date)
}

rain_sayq  <- read_rain_monthly(file.path(ext, "rain/monthly/sayq_rain_monthly.xlsx"),
                                "Sayq", 1986)
rain_nizwa <- read_rain_monthly(file.path(ext, "rain/monthly/nizwa_rain_monthly.xlsx"),
                                "Nizwa", NA_real_)

rain_mudayfy <- read_excel(file.path(ext, "rain/daily/mudayfy_rain_daily.xlsx")) |>
  norm_names() |>
  transmute(
    site_id   = as.character(site_id),
    station   = str_squish(as.character(local_id)),
    elevation = as.numeric(elevation),
    date      = as_date_col(start_date),
    rain_mm   = as.numeric(rainfall)
  ) |>
  filter(!is.na(date)) |>
  arrange(date)

# ----------------------------------------------------------------
# Section: borehole water levels (12 sites)
# ----------------------------------------------------------------

well_files <- list.files(file.path(ext, "wells"), pattern = "\\.xls$", full.names = TRUE)

# The file stem and the internal Local_id disagree for one site: NSA-16B.xls
# carries Local_id "NTF-16B". Published work refers to it as NSA-16B, so the
# file stem is taken as canonical and the internal label is retained alongside
# it so the conflict stays visible rather than being silently resolved.
read_well <- function(path) {
  read_excel(path) |>
    norm_names() |>
    transmute(
      site_id       = as.character(site_id),
      borehole      = tools::file_path_sans_ext(basename(path)),
      local_id      = str_squish(as.character(local_id)),
      easting       = as.numeric(easting),
      northing      = as.numeric(northing),
      elevation     = as.numeric(elevation),
      date          = as_date_col(start_date),
      water_level_m = as.numeric(water_level_meter),
      wl_mamsl      = as.numeric(wlamsl),
      ec            = suppressWarnings(as.numeric(ec))
    ) |>
    filter(!is.na(date))
}

boreholes <- map_dfr(well_files, read_well) |> arrange(borehole, date)

# ----------------------------------------------------------------
# Section: site register
# ----------------------------------------------------------------

sites <- bind_rows(
  daris_q      |> distinct(site_id, name = local_id, easting, northing) |>
                  mutate(type = "falaj", elevation = NA_real_),
  abyadh_flood |> distinct(site_id, name = local_id, easting, northing, elevation) |>
                  mutate(type = "wadi gauge"),
  tanuf_flood  |> distinct(site_id, name = local_id, easting, northing, elevation) |>
                  mutate(type = "wadi gauge"),
  rain_mudayfy |> distinct(site_id, name = station, elevation) |>
                  mutate(type = "rain gauge", easting = NA_real_, northing = NA_real_),
  boreholes    |> distinct(site_id, name = borehole, easting, northing) |>
                  mutate(type = "borehole", elevation = NA_real_)
) |>
  select(site_id, name, type, easting, northing, elevation) |>
  arrange(type, name)

# ----------------------------------------------------------------
# Section: write
# ----------------------------------------------------------------

pkg_root <- Sys.getenv("FALAJ_PKG_ROOT", ".")
dir.create(file.path(pkg_root, "data"), showWarnings = FALSE)
for (nm in c("daris_q", "abyadh_flood", "tanuf_flood", "rain_sayq", "rain_nizwa",
             "rain_mudayfy", "boreholes", "sites")) {
  save(list = nm, file = file.path(pkg_root, "data", paste0(nm, ".rda")),
       compress = "xz", version = 3)
}

message("daris_q rows: ", nrow(daris_q),
        " (Gov ", sum(daris_q$source == "Gov"),
        ", Habsi ", sum(daris_q$source == "Habsi"), ")")
