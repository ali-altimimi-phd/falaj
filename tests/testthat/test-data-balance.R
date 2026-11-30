test_that("water_balance reproduces both published totals", {
  d <- water_balance
  hab <- d[d$study == "al-Habsi 1994", ]
  expect_equal(sum(hab$volume_mcm[hab$direction == "inflow"]),  12.8824, tolerance = 1e-9)
  expect_equal(sum(hab$volume_mcm[hab$direction == "outflow"]), 18.0955, tolerance = 1e-9)
  raw <- d[d$study == "al-Rawahi 2024", ]
  expect_equal(sum(raw$volume_mcm[raw$direction == "inflow"]),   7.54, tolerance = 1e-9)
  expect_equal(sum(raw$volume_mcm[raw$direction == "outflow"]),  8.95, tolerance = 1e-9)
  # her published net balance
  expect_equal(sum(raw$volume_mcm[raw$direction == "inflow"]) -
               sum(raw$volume_mcm[raw$direction == "outflow"]), -1.41, tolerance = 1e-9)
})

test_that("water_balance covers both studies on the same schema", {
  expect_setequal(unique(water_balance$study), c("al-Habsi 1994", "al-Rawahi 2024"))
  tab <- table(water_balance$component, water_balance$study)
  expect_true(all(tab == 1))
  expect_setequal(unique(water_balance$direction), c("inflow", "outflow"))
})

test_that("daris_annual reproduces al-Rawahi Table 63 summary statistics", {
  v <- daris_annual$volume_mcm
  expect_equal(length(v), 37L)
  expect_equal(min(v),            2.30,  tolerance = 1e-9)
  expect_equal(unname(quantile(v, 0.25, type = 7)), 4.92, tolerance = 1e-9)
  expect_equal(median(v),         7.465, tolerance = 1e-9)
  # Table 63 prints the third quartile as 10.94; it computes to 10.945
  expect_equal(unname(quantile(v, 0.75, type = 7)), 10.94, tolerance = 1e-3)
  expect_equal(max(v),           28.95,  tolerance = 1e-9)
  expect_equal(round(mean(v), 2), 8.94,  tolerance = 1e-9)
})

test_that("daris_annual median agrees with the gauged record", {
  # 7.465 MCM/yr expressed as L/s, against the median of the 446 gaugings
  ls_from_volume <- median(daris_annual$volume_mcm) * 1e6 / (365.25 * 86400) * 1000
  expect_equal(ls_from_volume, median(daris_q$q_ls), tolerance = 0.05)
})

test_that("abyadh_flood_annual matches the daily record", {
  d  <- abyadh_flood
  y  <- as.integer(format(d$date, "%Y")); m <- as.integer(format(d$date, "%m"))
  hy <- ifelse(m >= 10, y + 1L, y)          # hydrological year labelled by end year
  ag <- tapply(d$flood_m3d, hy, sum, na.rm = TRUE) / 1e6
  common <- intersect(names(ag), as.character(abyadh_flood_annual$hydro_year))
  pub <- abyadh_flood_annual$volume_mcm[match(common, abyadh_flood_annual$hydro_year)]
  expect_gt(cor(pub, as.numeric(ag[common])), 0.95)
  expect_equal(sum(pub), sum(as.numeric(ag[common])), tolerance = 0.01)  # within 1%
})

test_that("abyadh_flood_annual records the two flood-free years", {
  zero <- abyadh_flood_annual$hydro_year[abyadh_flood_annual$volume_mcm == 0]
  expect_true(all(c(1991, 2018) %in% zero))
})

test_that("borehole_recession covers the twelve boreholes and matches boreholes", {
  expect_equal(nrow(borehole_recession), 12L)
  expect_setequal(borehole_recession$borehole, unique(boreholes$borehole))
  # TF-3 is the only borehole that rose
  expect_equal(borehole_recession$borehole[borehole_recession$recession_m > 0], "TF-3")
  expect_equal(borehole_recession$rate_m_per_yr,
               round(-borehole_recession$recession_m / 27, 3))
})
