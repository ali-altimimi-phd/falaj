# Purpose: regression tests pinning the package's statistics to the values
#          published for Falaj Daris by Al-Rawahi and Houser (2024).

test_that("falaj_summary reproduces the published descriptive statistics", {
  s <- falaj_summary(daris_q, seed = 42)
  expect_equal(s$n, 446L)
  expect_equal(s$min, 29)
  expect_equal(s$q1, 121)
  expect_equal(s$median, 238.5)
  expect_equal(s$q3, 350)
  expect_equal(s$max, 2160)
  expect_equal(s$iqr, 229)
  expect_equal(round(s$mean), 298)
  expect_equal(round(s$sd), 278)
  expect_equal(round(s$cv_pct, 1), 93.2)
  expect_equal(round(s$skewness, 2), 3.05)   # published 3.04
  expect_equal(round(s$kurtosis, 1), 13.9)   # published 13.78, excess kurtosis
})

test_that("kurtosis is excess, not the raw moment coefficient", {
  # a normal sample must give ~0, not ~3
  set.seed(1)
  s <- falaj_summary(stats::rnorm(5000), value_col = NULL, R = 600, seed = 2)
  expect_lt(abs(s$kurtosis), 0.5)
  expect_lt(abs(s$skewness), 0.2)
})

test_that("the median interval brackets the median and respects conf", {
  s <- falaj_summary(daris_q, seed = 42)
  skip_if_not_installed("boot")
  expect_lt(s$median_lcl, s$median)
  expect_gt(s$median_ucl, s$median)
  wide <- falaj_summary(daris_q, conf = 0.99, seed = 42)
  expect_lte(wide$median_lcl, s$median_lcl)
  expect_gte(wide$median_ucl, s$median_ucl)
})

test_that("falaj_summary validates input", {
  expect_error(falaj_summary(daris_q, value_col = "nope"), "not found")
  expect_error(falaj_summary(c(1, 2)), "at least 3")
  expect_error(falaj_summary("x"), "numeric vector or a data frame")
})

test_that("flow_duration uses the Weibull plotting position", {
  fdc <- flow_duration(daris_q)
  expect_s3_class(fdc, "falaj_fdc")
  expect_equal(nrow(fdc), 446L)
  # descending values, ascending exceedance
  expect_false(is.unsorted(rev(fdc$value)))
  expect_false(is.unsorted(fdc$exceedance))
  expect_equal(fdc$exceedance[1], 1 / 447)
  expect_equal(fdc$exceedance[446], 446 / 447)
  # Q50 is the median; Q95 differs from the published 50 only by convention
  expect_equal(round(fdc_quantile(fdc, 0.5), 1), 238.5)
  expect_equal(round(fdc_quantile(fdc, 0.95), 1), 51.7)
  expect_error(fdc_quantile(fdc, 1.5), "between 0 and 1")
  expect_error(fdc_quantile(daris_q, 0.5), "flow_duration")
})

test_that("hydro_year starts in November and labels by the closing year", {
  d <- as.Date(c("1995-10-31", "1995-11-01", "1996-03-01", "1996-10-31"))
  expect_equal(hydro_year(d), c(1995L, 1996L, 1996L, 1996L))
  # an October origin shifts the boundary
  expect_equal(hydro_year(as.Date("1995-10-31"), origin_month = 10), 1996L)
  expect_error(hydro_year(as.Date("1995-01-01"), origin_month = 13), "between 1 and 12")
  expect_error(hydro_year("1995-01-01"), "class Date")
  # the record spans 39 hydrological years
  expect_equal(length(unique(hydro_year(daris_q$date))), 39L)
})

test_that("hydro_season covers every month exactly once", {
  s <- hydro_season(daris_q$date)
  expect_s3_class(s, "factor")
  expect_false(any(is.na(s)))
  expect_equal(levels(s),
               c("Winter", "Interpluvial1", "Khareef", "Interpluvial2"))
  expect_equal(sum(table(s)), 446L)
  # every calendar month maps somewhere
  allm <- hydro_season(as.Date(sprintf("2001-%02d-15", 1:12)))
  expect_false(any(is.na(allm)))
  # a calendar that drops or repeats a month is rejected
  expect_error(hydro_season(daris_q$date,
                            seasons = list(A = 1:6, B = 6:12)),
               "exactly once")
})

test_that("falaj_trend reproduces the published trend", {
  skip_if_not_installed("trend")
  tr <- falaj_trend(daris_q)
  expect_equal(tr$n, 446L)
  expect_equal(round(tr$tau, 3), -0.115)
  expect_equal(round(tr$z, 2), -3.63)
  expect_lt(tr$p_value, 0.001)
  # Theil-Sen slope, published as -2.6 L/s with a 95% CI of [-4, -1]
  expect_equal(round(tr$slope_per_year, 1), -2.5)
  expect_equal(round(tr$slope_lcl), -4)
  expect_equal(round(tr$slope_ucl), -1)
})

test_that("the slope carries an explicit time denominator", {
  skip_if_not_installed("trend")
  tr <- falaj_trend(daris_q)
  # the record spans ~38.3 years, so the total change is ~38x the annual slope
  expect_equal(round(tr$years, 1), 38.3)
  expect_equal(round(tr$total_change, 1), round(tr$slope_per_year * tr$years, 1))
  # the published "226,000 L/day" is this annual slope re-expressed as a daily
  # volume, NOT the decline over the record
  expect_equal(round(abs(tr$slope_per_year) * 86400, -3), 219000)
  # the decline over the whole record is far larger than one year's slope
  expect_lt(tr$total_change, -90)
})

test_that("falaj_trend validates input", {
  expect_error(falaj_trend(daris_q$q_ls), "must be a data frame")
  expect_error(falaj_trend(daris_q, date_col = "nope"), "not found")
  bad <- daris_q; bad$date <- as.character(bad$date)
  expect_error(falaj_trend(bad), "class Date")
  expect_error(falaj_trend(daris_q[1:3, ]), "at least 4")
})
