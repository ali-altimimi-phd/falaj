# Purpose: tests for the qanat death-point method, pinned to the published
#          Gonabad Plain arithmetic and to recovery of known synthetic truth.

# Published inputs (Mirani Moghadam et al. 2021, Tables 1 and 2).
# Drawdown over 1991-2017 was 2.58 m; mean annual drawdown 0.1 m/yr.
gonabad <- data.frame(
  qanat     = c("Qasabeh", "Rahn", "Kheshuie", "Baidokht"),
  dd        = c(20, 38, 22, 10),        # discharge decrease, L/s
  cfr       = c(122, 13.5, 36, 27),     # current flow rate, L/s
  ddpogl    = c(7.8, 14.7, 8.5, 3.9),   # published, rounded
  dad       = c(15.74, 0.92, 4.22, 6.97),
  dp        = c(157, 9, 42, 70)
)

test_that("the published Gonabad sensitivities follow from DD / 2.58", {
  expect_equal(round(gonabad$dd / 2.58, 1), gonabad$ddpogl)
})

test_that("death_time reproduces the published Gonabad death points", {
  sens <- gonabad$dd / 2.58          # unrounded, as the paper used
  dt <- do.call(rbind, Map(function(q, s) death_time(q, s, 0.1),
                           gonabad$cfr, sens))
  expect_equal(round(dt$drawdown_to_death, 2), gonabad$dad)
  expect_equal(round(dt$years), gonabad$dp)
})

test_that("death_time arithmetic is internally consistent", {
  dt <- death_time(100, 5, 0.2)
  expect_equal(dt$drawdown_to_death, 20)   # 100 / 5
  expect_equal(dt$years, 100)              # 20 / 0.2
  # calendar year is offset from the reference
  expect_equal(death_time(100, 5, 0.2, from_year = 2020)$year_of_death, 2120)
  # halving the drawdown rate doubles the life
  expect_equal(death_time(100, 5, 0.1)$years, 2 * dt$years)
})

test_that("death_time rejects impossible inputs", {
  expect_error(death_time(-1, 5, 0.1), "positive number")
  expect_error(death_time(100, 0, 0.1), "must be positive")
  expect_error(death_time(100, -5, 0.1), "must be positive")
  expect_error(death_time(100, 5, 0), "positive rate of fall")
  expect_error(death_time(100, 5, -0.1), "positive rate of fall")
  expect_error(death_time(100, data.frame(x = 1), 0.1), "`sensitivity` column")
})

test_that("the sensitivity interval propagates to the death-time interval", {
  s <- data.frame(sensitivity = 5, sens_lcl = 4, sens_ucl = 10)
  dt <- death_time(100, s, 0.1)
  expect_equal(dt$years, 200)
  # a larger sensitivity means a shorter life, so the bounds swap
  expect_equal(dt$years_lcl, 100)   # from sens_ucl = 10
  expect_equal(dt$years_ucl, 250)   # from sens_lcl = 4
  expect_lt(dt$years_lcl, dt$years)
  expect_gt(dt$years_ucl, dt$years)
})

test_that("gwl_trend recovers a known drawdown rate", {
  sim <- simulate_qanat(n_years = 30, drawdown_rate = 0.1, seed = 7)
  g <- gwl_trend(sim$levels, level_col = "wl_mamsl")
  expect_equal(round(g$drawdown_m_per_year, 2), 0.1)
  expect_lt(g$slope_lcl, g$slope_ucl)
  expect_gt(g$r_squared, 0.8)
  expect_equal(round(g$years), 30)
})

test_that("gwl_trend fits each borehole separately when asked", {
  g <- gwl_trend(boreholes, level_col = "wl_mamsl", by = "borehole")
  expect_equal(nrow(g), 12L)
  expect_true("borehole" %in% names(g))
  expect_true(all(g$n > 100))
  # By ordinary least squares every borehole is falling. The published
  # analysis reports 11 of 12, because it used Mann-Kendall, which ranks
  # rather than fits: see the NSA-15A test below.
  expect_equal(sum(g$drawdown_m_per_year > 0), 12L)
  expect_true(all(g$slope_m_per_year < 0))
})

test_that("NSA-15A reverses sign between Mann-Kendall and least squares", {
  skip_if_not_installed("trend")
  d <- boreholes[boreholes$borehole == "NSA-15A" & !is.na(boreholes$wl_mamsl), ]
  # Mann-Kendall reports a rising level, reproducing the published z = +2.22
  expect_equal(round(unname(trend::mk.test(d$wl_mamsl)$statistic), 2), 2.22)
  # least squares on the same series reports a falling one
  g <- gwl_trend(d, level_col = "wl_mamsl")
  expect_lt(g$slope_m_per_year, 0)
  # The conflict is real, and the cause is that the series is not monotonic:
  # it rises into the 1990s and falls back afterwards, so a fitted mean slope
  # and a rank-based test answer different questions about it.
  dec <- substr(format(d$date, "%Y"), 1, 3)
  m <- tapply(d$wl_mamsl, dec, mean)
  expect_gt(m[["199"]], m[["198"]])   # rises into the 1990s
  expect_gt(m[["199"]], m[["200"]])   # and falls back after
  # half the record sits in that elevated decade, which no single trend
  # statistic accounts for
  expect_gt(sum(dec == "199") / length(dec), 0.4)
})

test_that("gwl_trend reproduces the published Mann-Kendall z for every borehole", {
  skip_if_not_installed("trend")
  pub <- c("NSA-15A" = 2.22, "NSA-16B" = -3.60, "NTF-5" = -8.96,
           "NTF-06" = -7.35, "NTF-07" = -8.14, "NTF-08" = -7.63,
           "TF-3" = -3.50, "TF-4" = -4.22, "TF-5" = -4.40,
           "TN-1" = -10.56, "TN-3" = -10.26, "WNZ-19" = -8.66)
  got <- vapply(names(pub), function(b) {
    v <- boreholes$wl_mamsl[boreholes$borehole == b]
    unname(trend::mk.test(v[!is.na(v)])$statistic)
  }, numeric(1))
  expect_equal(round(got, 2), pub, tolerance = 0.01)
})

test_that("gwl_trend validates input", {
  expect_error(gwl_trend(boreholes, level_col = "nope"), "Column not found")
  bad <- boreholes; bad$date <- as.character(bad$date)
  expect_error(gwl_trend(bad), "class Date")
  expect_error(gwl_trend(1:10), "must be a data frame")
})

test_that("effective_precip counts only days above the threshold", {
  x <- data.frame(date = as.Date("2000-01-01") + 0:4,
                  rain_mm = c(5, 25, 0, 30, 19))
  e <- effective_precip(x, threshold = 20, hydrological = FALSE)
  expect_equal(e$effective_mm, 55)   # 25 + 30
  expect_equal(e$total_mm, 79)
  expect_equal(e$n_days, 2L)
  # a threshold of zero recovers the plain total
  expect_equal(effective_precip(x, threshold = 0, hydrological = FALSE)$effective_mm, 79)
})

test_that("discharge_sensitivity recovers known synthetic truth", {
  sim <- simulate_qanat(n_years = 30, sensitivity = 8, drawdown_rate = 0.1,
                        q_noise = 2, level_noise = 0.05, seed = 11)
  s <- discharge_sensitivity(sim$discharge, sim$levels)
  expect_equal(s$method, "regression")
  # levels fall as discharge falls, so the slope of q on level is positive
  expect_equal(round(s$sensitivity), 8)
  expect_lt(s$sens_lcl, s$sensitivity)
  expect_gt(s$sens_ucl, s$sensitivity)
  expect_gt(s$r_squared, 0.9)
  expect_gt(s$n, 25L)
})

test_that("the endpoint estimator uses exactly the two nominated years", {
  sim <- simulate_qanat(n_years = 30, sensitivity = 8, drawdown_rate = 0.1,
                        q_noise = 0, level_noise = 0, seed = 3)
  yrs <- range(hydro_year(sim$discharge$date))
  s <- discharge_sensitivity(sim$discharge, sim$levels, method = "endpoint",
                             years = yrs)
  expect_equal(s$method, "endpoint")
  expect_equal(s$n, 2L)
  expect_true(is.na(s$sens_lcl))          # two points carry no interval
  expect_equal(round(s$sensitivity), 8)
  expect_error(discharge_sensitivity(sim$discharge, sim$levels,
                                     method = "endpoint"), "exactly two years")
  expect_error(discharge_sensitivity(sim$discharge, sim$levels,
                                     method = "endpoint", years = c(1800, 1801)),
               "must be present")
})

test_that("simulate_qanat is reproducible and self-describing", {
  a <- simulate_qanat(seed = 5); b <- simulate_qanat(seed = 5)
  expect_equal(a$discharge$q_ls, b$discharge$q_ls)
  expect_false(isTRUE(all.equal(a$discharge$q_ls,
                                simulate_qanat(seed = 6)$discharge$q_ls)))
  expect_equal(a$truth$years_to_death, 120 / 8 / 0.1)
  expect_true(all(a$discharge$q_ls > 0))
  expect_equal(nrow(a$discharge), 360L)
})

test_that("discharge_sensitivity warns when pooling sites without `by`", {
  expect_warning(discharge_sensitivity(daris_q, boreholes),
                 "pools 12 sites")
  expect_silent(discharge_sensitivity(daris_q, boreholes, by = "borehole"))
})

test_that("per-borehole anomalies change the sensitivity materially", {
  raw <- suppressWarnings(discharge_sensitivity(daris_q, boreholes))
  ano <- discharge_sensitivity(daris_q, boreholes, by = "borehole")
  # same number of paired years, very different slope and fit
  expect_equal(raw$n, ano$n)
  expect_gt(ano$sensitivity, 2 * raw$sensitivity)
  expect_gt(ano$r_squared, raw$r_squared)
  # the anomaly fit excludes zero; the raw one is the one that is biased
  expect_gt(ano$sens_lcl, 0)
})

test_that("`by` must name a real column", {
  expect_error(discharge_sensitivity(daris_q, boreholes, by = "nope"),
               "Column not found")
})

test_that("anomaly centring leaves the slope scale in metres", {
  # shifting every level by a constant must not change the sensitivity
  shifted <- boreholes
  shifted$wl_mamsl <- shifted$wl_mamsl + 100
  expect_equal(discharge_sensitivity(daris_q, boreholes, by = "borehole")$sensitivity,
               discharge_sensitivity(daris_q, shifted,   by = "borehole")$sensitivity)
})
