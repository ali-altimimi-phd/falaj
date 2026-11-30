test_that("sen_slope_index recovers a known slope", {
  expect_equal(sen_slope_index(seq(0, 100, by = 2)), 2)
  expect_equal(sen_slope_index(100 - 3 * (1:50)), -3)
  expect_error(sen_slope_index(c(1, 2)), "at least 3")
  expect_equal(sen_slope_index(c(1, NA, 3, 5, 7)), 2)   # NAs dropped
})

test_that("mk_hamed_rao reproduces the falaj Daris result", {
  r <- mk_hamed_rao(daris_q$q_ls)
  expect_equal(r$n, 446L)
  expect_equal(round(r$lag1, 3), 0.757)
  expect_equal(r$n_signif_lags, 69)
  expect_equal(round(r$variance_inflation, 2), 5.68)
  expect_equal(round(r$z_naive, 3), -3.635)      # the published z
  expect_equal(round(r$z_corrected, 3), -1.525)
  # the published decline does not survive the correction
  expect_lt(r$p_naive, 0.001)
  expect_gt(r$p_corrected, 0.05)
})

test_that("mk_hamed_rao is centred on 1 for independent data", {
  # The factor is unbiased but noisy: at a 5% threshold about one lag in
  # twenty is retained by chance, so a single series proves nothing. Test the
  # distribution, not one draw.
  v <- vapply(1:30, function(s) {
    set.seed(s); mk_hamed_rao(stats::rnorm(400))$variance_inflation
  }, numeric(1))
  expect_lt(abs(stats::median(v) - 1), 0.15)
  expect_lt(abs(mean(v) - 1), 0.15)
  expect_true(all(v > 0))
})

test_that("an unusable variance factor is NA, not a manufactured z", {
  # a factor at or below zero cannot be a variance
  set.seed(11)
  y <- rep(c(1, 10), length.out = 60) + stats::rnorm(60, sd = 0.1)
  r <- suppressWarnings(mk_hamed_rao(y))
  if (r$variance_inflation <= 0) {
    expect_true(is.na(r$z_corrected))
    expect_true(is.na(r$p_corrected))
  } else {
    expect_true(is.finite(r$z_corrected))
  }
  expect_true(is.finite(r$z_naive))
})

test_that("mk_hamed_rao inflates the variance of a correlated series", {
  set.seed(7)
  y <- as.numeric(stats::arima.sim(list(ar = 0.8), 400))
  r <- mk_hamed_rao(y)
  expect_gt(r$variance_inflation, 1.5)
  expect_lt(abs(r$z_corrected), abs(r$z_naive))
  expect_error(mk_hamed_rao(1:5), "at least 10")
})

test_that("block_bootstrap_slope returns an interval around the estimate", {
  skip_if_not_installed("boot")
  set.seed(3)
  y <- 100 - 0.5 * (1:200) + as.numeric(stats::arima.sim(list(ar = 0.7), 200)) * 5
  r <- block_bootstrap_slope(y, block = 12, R = 300, seed = 1)
  expect_equal(r$type, "confidence interval")
  expect_equal(r$slope, sen_slope_index(y))
  expect_lt(r$lcl, r$slope)        # the interval brackets the estimate
  expect_gt(r$ucl, r$slope)
  expect_lt(r$ucl, 0)              # a real decline is detected
})

test_that("the null distribution is wider-centred and not an interval", {
  skip_if_not_installed("boot")
  set.seed(3)
  y <- 100 - 0.5 * (1:200) + as.numeric(stats::arima.sim(list(ar = 0.7), 200)) * 5
  ci <- block_bootstrap_slope(y, block = 12, R = 300, seed = 1)
  nd <- block_bootstrap_slope(y, block = 12, R = 300, seed = 1, null = TRUE)
  expect_equal(nd$type, "null distribution")
  # the null distribution is centred near zero, the interval is not
  expect_lt(abs((nd$lcl + nd$ucl) / 2), abs((ci$lcl + ci$ucl) / 2))
  expect_error(block_bootstrap_slope(1:10, block = 12), "three blocks")
})

test_that("changepoint_test finds a step and reports both segments", {
  set.seed(1)
  y <- c(rnorm(60, 100, 8), rnorm(60, 62, 8))
  r <- changepoint_test(y)
  expect_equal(r$n, 120L)
  expect_true(abs(r$index - 60) <= 3)          # the step is where it was put
  expect_lt(r$p_value, 1e-6)
  expect_lt(r$pct_change, -30)
  expect_gt(r$mk_p_before, 0.05)               # no trend inside either segment
  expect_gt(r$mk_p_after,  0.05)
})

test_that("changepoint_test reproduces the falaj Daris step", {
  r <- changepoint_test(daris_q$q_ls, daris_q$date)
  expect_equal(as.Date(r$changepoint), as.Date("1999-09-28"))
  expect_lt(r$p_value, 1e-10)
  expect_equal(r$median_before, 321.5)
  expect_equal(r$median_after, 199)
  expect_equal(round(r$pct_change, 1), -38.1)
  # discharge RISES on both sides of the drop
  expect_gt(r$mk_z_before, 0)
  expect_gt(r$mk_z_after, 0)
})

test_that("changepoint_test reproduces the falaj Tanuf step", {
  r <- changepoint_test(tanuf_q$q_ls, tanuf_q$date)
  expect_equal(as.Date(r$changepoint), as.Date("2001-10-02"))
  expect_lt(r$p_value, 1e-6)
  expect_equal(round(r$pct_change, 1), -39.8)
})

test_that("changepoint_test validates its arguments", {
  expect_error(changepoint_test(rnorm(30), dates = Sys.Date() + 1:5),
               "same length")
  expect_error(changepoint_test(rnorm(10)), "too short")
})

test_that("electrical conductivity steps before discharge does", {
  e <- daris_q[!is.na(daris_q$ec), ]
  e <- e[order(e$date), ]
  r <- changepoint_test(e$ec, e$date)
  expect_equal(as.Date(r$changepoint), as.Date("1999-05-26"))
  expect_gt(r$pct_change, 0)        # conductivity rises as discharge falls
  # and unlike discharge, the conductivity trend survives correction
  expect_lt(mk_hamed_rao(e$ec)$p_corrected, 0.05)
})
