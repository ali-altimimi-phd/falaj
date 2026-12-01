# data-raw/make_datasets_rawahi.R
# Datasets transcribed from the two water-balance studies of the wadi
# al-Abyadh alluvial aquifer:
#   al-Habsi, S.N. (1994) "Falaj Daris: the maximum utilisation of the
#     available groundwater in the Wadi Al-Abyadh Catchment in the Nizwa
#     Region, Sultanate of Oman". Unpublished MS thesis, University of
#     Wales, Cardiff. Figure 4.6, p. 87.
#   al-Rawahi, Z.H. (2023)  PhD dissertation, George Mason University. Tables 61, 62, 71, 74, 75.
# Values are transcribed verbatim from the sources; the only derived column is
# borehole_recession$rate_m_per_yr. Internal inconsistencies in the sources are
# preserved and documented in R/data.R, not corrected here.
# Run from the package root, then re-run roxygen2::roxygenise().

# ---- water_balance: both studies on a common schema -----------------------
water_balance <- data.frame(
  study     = c(rep("al-Habsi 1994", 8), rep("al-Rawahi 2023", 8)),
  period    = c(rep("calendar 1992", 8), rep("median annual, HY1993-2019", 8)),
  component = rep(c("mountain_front_recharge","falaj_tanuf_discharge",
                    "tanuf_dam_infiltration","channel_recharge",
                    "falaj_daris_discharge","tanuf_cultivation_et",
                    "groundwater_throughflow","nmwc_abstraction"), 2),
  direction = rep(c(rep("inflow", 4), rep("outflow", 4)), 2),
  volume_mcm = c(3.8474, 2.1524, 5.9920, 0.8906, 15.2936, 1.9240, 0.8049, 0.0730,
                 3.40,   1.72,   1.57,   0.85,    7.47,    1.02,   0.39,   0.07),
  stringsAsFactors = FALSE)
water_balance$label <- c("Baseflow from Limestone","Falaj Tanuf","Capture by Dam",
  "Recharge Through Wadi Channel","Falaj Daris","ETo Upper Tanuf Cultivation",
  "Groundwater Throughflow","Mineral Water Factory",
  "Mountain front recharge","Falaj Tanuf volume","Tanuf recharge dam infiltration",
  "Channel recharge","Falaj Daris discharge","ET at Tanuf village",
  "Falaj Daris leakage","National Mineral Water Co.")
water_balance$source <- c(rep("al-Habsi (1994) Figure 4.6, p. 87", 8),
                          rep("al-Rawahi (2023) Tables 74-75, pp. 241-242", 8))

agg <- aggregate(volume_mcm ~ study + direction, water_balance, sum)
bal <- reshape(agg, idvar="study", timevar="direction", direction="wide")
names(bal) <- c("study","inflow_mcm","outflow_mcm")
bal$balance_mcm <- round(bal$inflow_mcm - bal$outflow_mcm, 4)
bal$inflow_mcm <- round(bal$inflow_mcm,4); bal$outflow_mcm <- round(bal$outflow_mcm,4)
print(bal)

# ---- mountain-front recharge sensitivity ----------------------------------
mfr <- data.frame(
  method = c("Eckhardt baseflow separation, HY1983-2019 median",
             "Falaj Daris volume in 1991 (no gauged WFF)",
             "Dry-period median Q50, POWER rain < 10 mm",
             "Dry-period median Q50, CHIRPS rain < 10 mm"),
  mfr_mcm = c(3.4, 3.8, 6.0, 6.3))
base_in  <- bal$inflow_mcm [bal$study=="al-Rawahi 2023"]
base_out <- bal$outflow_mcm[bal$study=="al-Rawahi 2023"]
mfr$inflow_mcm  <- round(base_in - 3.40 + mfr$mfr_mcm, 2)
mfr$balance_mcm <- round(mfr$inflow_mcm - base_out, 2)
mfr$sign <- ifelse(mfr$balance_mcm < 0, "depleting", "recharging")
print(mfr)

# ---- al-Rawahi's three independent storage-change estimates ---------------
storage <- data.frame(
  method = c("Water table fluctuation, median annual",
             "Water table fluctuation, 1993-2019 cumulative",
             "Water balance equation, median annual"),
  value_mcm_per_yr = c(0.52, -0.11, -1.41),
  basis = c("12 boreholes, Thiessen polygons on 32.86 km2",
            "-2.98 MCM over 27 years",
            "inflow 7.54 - outflow 8.95"),
  source = c("al-Rawahi (2023) p. 270 item 41","al-Rawahi (2023) p. 207 and p. 270 item 42",
             "al-Rawahi (2023) p. 241 and p. 271 item 49"))
print(storage)

# ---- annual series --------------------------------------------------------
daris_annual <- data.frame(hydro_year=1983:2019, volume_mcm=c(20.46,7.465,4.43,5.905,
 11.455,11.57,6.595,10.57,4.92,10.945,7.345,2.3,12.38,13.49,26.81,28.95,13.235,4.32,
 4.44,4.98,4.39,3.66,6.135,7.17,8.59,4.325,4.1,9.24,8.49,7.86,7.90,9.515,10.14,12.24,
 5.08,3.26,5.98))
abyadh_flood_annual <- data.frame(hydro_year=1984:2019, volume_mcm=c(0,1.386,4.002,
 8.391,11.078,1.285,10.121,0,20.837,0.398,4.933,12.301,1.738,25.718,5.619,0.468,2.629,
 0.093,1.229,1.999,0.584,3.736,3.416,7.037,0.515,1.391,4.164,5.913,2.143,9.737,1.843,
 3.388,1.699,1.026,0,2.092))
borehole_recession <- data.frame(
  borehole=c("TF-3","NSA-15A","TF-5","NTF-5","WNZ-19","NTF-07","NTF-08","NTF-06",
             "NSA-16B","TF-4","TN-3","TN-1"),
  recession_m=c(0.3,-0.86,-4.99,-6.65,-6.71,-7.71,-7.85,-10.96,-11.07,-11.41,-12.98,-17.64))
borehole_recession$rate_m_per_yr <- round(-borehole_recession$recession_m/27, 3)

# Paths are relative to the PACKAGE ROOT, matching the header note above and
# make_datasets_wq.R. (They previously read file.path("falaj","data",...),
# which only resolved when the script was run one level above the package.)
for (nm in c("water_balance","daris_annual","abyadh_flood_annual","borehole_recession")) {
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), compress = "xz")
}
cat("datasets written:", length(list.files("data")), "\n")
cat("\nmean Daris annual vol (Table 62) =", round(mean(daris_annual$volume_mcm),3),
    " median =", round(median(daris_annual$volume_mcm),3), "\n")
