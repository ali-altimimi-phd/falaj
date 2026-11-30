# data-raw/make_datasets_wq.R
# Water-quality datasets transcribed from published tables.
#   Satyanarayana et al. (2017) Table 1  -> wq_nizwa
#   Al-Kalbani et al. (2016) Tables 1, 4, 6; Appendix III
#                                        -> wq_jabal_akhdar, wq_standards, iwqi_ratings
# Values are transcribed verbatim. Internal inconsistencies in the sources are
# preserved and documented in R/data.R, not corrected here.
# Run from the package root, then re-run roxygen2::roxygenise().

# ---- wq_nizwa : Satyanarayana et al. (2017) Table 1 ------------------------
wq_nizwa <- data.frame(
  falaj  = rep(c("Daris", "Al-Khatmayn", "Al-Muyassar"), each = 3),
  sample = rep(1:3, times = 3),
  tds        = c(342, 346, 350, 310, 322, 315, 417, 413, 416),
  ca         = c( 57,  60,  62,  60,  62,  63,  59,  59,  57),
  alkalinity = c(170, 172, 174, 157, 168, 165, 213, 207, 208),
  cl         = c( 50,  50,  50,  30,  31,  28,  43,  43,  45),
  so4        = c( 35,  35,  36,  56,  53,  54,  45,  45,  46),
  no3        = c( 21,  21,  22,   9,  10,  10,  41,  41,  41),
  hardness   = c(274, 283, 287, 251, 257, 287, 316, 316, 315),
  stringsAsFactors = FALSE)

# ---- wq_jabal_akhdar : Al-Kalbani et al. (2016) Tables 1 and 6 -------------
wq_jabal_akhdar <- data.frame(
  code    = paste0("F", 1:9),
  falaj   = c("Masirat Al Jawamid", "Masirat Ar Rawajih", "Al Azizi", "Qatam",
              "Al Awar", "Al Kabari", "As Sawjrah", "Wadi Bani Habib",
              "Al Khamirah Al Sufla"),
  village = c("Masirat Al Jawamid", "Masirat Ar Rawajih", "Sayq", "Sayq",
              "Al Ayn", "Ash Shirayjah", "As Sawjrah", "Wadi Bani Habib", "Sayq"),
  type    = c(rep("Ayni", 8), "Ghayli"),
  length_m   = c(153, 1979, 428, 331, 140, 1077, 22, 833, 128),
  northing   = c(2558682, 2548880, 2552062, 2552199, 2551912, 2552208,
                 2558641, 2552346, 2550653),
  easting    = c(554283, 570600, 564891, 564435, 567800, 568992,
                 568788, 562507, 565729),
  altitude_m = c(1420, 1212, 1942, 1914, 1970, 1941, 1863, 1935, 1864),
  n_demand_areas = c(1, 4, 3, 4, 4, 1, 2, 9, 4),
  demand_area_m2 = c(21147, 39208, 118690, 2984, 62630, 272564, 12541, 6512, 9457),
  annual_demand_m3 = c(41583, 76802, 234740, 5889, 123348, 539879, 24723,
                       12839, 18611),
  na_pct_class = c(rep("Excellent", 8), "Good"),
  rsc_class    = rep("Good", 9),
  ssp_class    = c(rep("Excellent", 8), "Good"),
  ki_class     = rep("Suitable", 9),
  mh_class     = c(rep("Suitable", 7), "Unsuitable", "Unsuitable"),
  stringsAsFactors = FALSE)

# ---- wq_standards : Al-Kalbani et al. (2016) Table 4 -----------------------
# Where the source gives a range ("160-1600", "<=250-600") the UPPER bound is
# taken, because that is the permissible limit. NA means the source records
# "NG", no guideline recommended. pH is deliberately absent: it is a two-sided
# band, not a ceiling, so it cannot enter a Ci/Si ratio.
nm <- c("ec", "tds", "hardness", "na", "ca", "mg", "f", "cl", "no3", "so4",
        "turbidity", "coliforms", "ecoli")
wq_standards <- list(
  omani_8_2006 = stats::setNames(
    c(1600, 1000, 500, 400, 200, 150, 1.5, 600, 50, 400, 5, 10, 0), nm),
  who_2011 = stats::setNames(
    c(2000, 1000, 500, 200, NA, NA, 1.5, 250, 50, 400, NA, 10, 0), nm),
  md_145_1993 = stats::setNames(
    c(2000, 1500, NA, 200, NA, 150, 1.0, 650, 50, 400, NA, 200, NA), nm),
  # Satyanarayana et al. (2017) do not name their standard, but every limit
  # back-calculates exactly from their published Wi = 1/Si column and they are
  # the Indian IS 10500 desirable limits. Recorded under that name, with the
  # column names of wq_nizwa, so that dwqi() reproduces their Table 7.
  is_10500_desirable = c(tds = 500, ca = 75, alkalinity = 200, cl = 250,
                         so4 = 200, no3 = 45, hardness = 300))

# ---- iwqi_ratings : Al-Kalbani et al. (2016) Appendix III ------------------
iwqi_ratings <- data.frame(
  element = c("al","as","be","cd","cr","co","cu","f","fe","pb","li","mn",
              "mo","ni","se","v","zn"),
  name = c("Aluminium","Arsenic","Beryllium","Cadmium","Chromium","Cobalt",
           "Copper","Fluoride","Iron","Lead","Lithium","Manganese",
           "Molybdenum","Nickel","Selenium","Vanadium","Zinc"),
  lower = c(5.0, 0.1, 0.1, 0.01, 0.1, 0.05, 0.2, 1.0, 5.0, 5.0, 2.5, 0.2,
            0.01, 0.2, 0.01, 0.1, 2.0),
  upper = c(20.0, 2.0, 0.5, 0.05, 1.0, 5.0, 5.0, 15.0, 20.0, 10.0, 5.0, 10.0,
            0.05, 2.0, 0.02, 1.0, 10.0),
  stringsAsFactors = FALSE)

# ---- defect fix: boreholes$ec ---------------------------------------------
# The source files record electrical conductivity as 0 in all 4,808 rows.
# Zero is being used to mean "not measured". Left as a number it reads as a
# measurement, so it becomes NA here; the defect itself is recorded in
# DATA-PROVENANCE.md rather than hidden.
load("data/boreholes.rda")
stopifnot(all(boreholes$ec == 0 | is.na(boreholes$ec)))
boreholes$ec <- NA_real_
save(boreholes, file = "data/boreholes.rda", compress = "xz")

for (nm_ in c("wq_nizwa", "wq_jabal_akhdar", "wq_standards", "iwqi_ratings")) {
  save(list = nm_, file = file.path("data", paste0(nm_, ".rda")), compress = "xz")
}
cat("datasets written:", length(list.files("data")), "\n")
