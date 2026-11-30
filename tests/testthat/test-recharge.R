# Purpose: tests for antecedent-recharge windows and channel recharge.
#
# The first block is a regression test against a specific defect: the original
# project code summed the ENTIRE driver series for every window and every row,
# because a dplyr data mask resolved the window bounds against the driver
# frame's own date column rather than the observation's. Every assertion here
# about windows differing from one another, and about a window total being less
# than the record total, fails against that implementation.

make_src <- function(n = 400, seed = 1) {
  set.seed(seed)
  data.frame(date = seq(as.Date("2000-01-01"), by = "day", length.out = n),
             rain_mm = round(stats::runif(n, 0, 10), 2))
}

test_that("windows are distinct and bounded by the record total", {
  src <- make_src()
  obs <- data.frame(date = as.Date(c("2000-02-01", "2000-06-15", "2000-12-20")))
  out <- antecedent_recharge(obs, src, "rain_mm",
                             windows = c(3, 10, 21, 30, 45), coverage = FALSE)
  cols <- paste0("rain_mm_", c(3, 10, 21, 30, 45), "d")
  expect_true(all(cols %in% names(out)))

  total <- sum(src$rain_mm)
  for (cc in cols) expect_true(all(out[[cc]] < total))

  # windows must be nested and strictly increasing for a strictly positive series
  for (i in seq_len(nrow(out))) {
    v <- unlist(out[i, cols])
    expect_false(length(unique(v)) == 1L)
    expect_equal(unname(v), unname(sort(v)))
  }
  # and rows must differ from one another
  expect_gt(length(unique(out$rain_mm_30d)), 1L)
})

test_that("window totals equal hand-computed sums", {
  src <- data.frame(date = seq(as.Date("2020-01-01"), by = "day", length.out = 20),
                    v = 1:20)
  obs <- data.frame(date = as.Date("2020-01-10"))
  out <- antecedent_recharge(obs, src, "v", windows = c(1, 3, 10), coverage = FALSE)
  # day 10 has value 10; window 3 covers days 8,9,10 = 27; window 10 = sum(1:10)
  expect_equal(out$v_1d, 10)
  expect_equal(out$v_3d, 27)
  expect_equal(out$v_10d, 55)
})

test_that("a window reaching past the record start is truncated, not wrapped", {
  src <- data.frame(date = seq(as.Date("2020-01-01"), by = "day", length.out = 20),
                    v = 1)
  obs <- data.frame(date = as.Date("2020-01-03"))
  out <- antecedent_recharge(obs, src, "v", windows = 10, coverage = TRUE)
  expect_equal(out$v_10d, 3)          # only 3 days of record exist
  expect_equal(out$v_10d_cov, 0.3)    # and coverage says so
})

test_that("coverage flags partially reported windows", {
  src <- data.frame(date = as.Date(c("2020-01-01", "2020-01-05", "2020-01-10")),
                    v = c(1, 1, 1))
  obs <- data.frame(date = as.Date("2020-01-10"))
  out <- antecedent_recharge(obs, src, "v", windows = 10)
  expect_equal(out$v_10d, 3)
  expect_equal(out$v_10d_cov, 0.3)
})

test_that("antecedent_recharge validates its inputs", {
  src <- make_src()
  obs <- data.frame(date = as.Date("2000-02-01"))
  expect_error(antecedent_recharge(obs, src, "nope"), "not found")
  expect_error(antecedent_recharge(data.frame(x = 1), src, "rain_mm"), "data frame with")
  expect_error(antecedent_recharge(obs, src, "rain_mm", windows = c(0, 5)), "positive whole")
  dup <- rbind(src[1, ], src[1, ])
  expect_error(antecedent_recharge(obs, dup, "rain_mm"), "duplicated dates")
  chr <- obs; chr$date <- as.character(chr$date)
  expect_error(antecedent_recharge(chr, src, "rain_mm"), "class Date")
})

test_that("interval totals partition the driver series without overlap", {
  src <- data.frame(date = seq(as.Date("2020-01-01"), by = "day", length.out = 100),
                    v = 1)
  obs <- data.frame(date = as.Date(c("2020-01-10", "2020-02-10", "2020-03-10")))
  out <- interval_total(obs, src, "v")
  expect_true(is.na(out$v_interval[1]))        # nothing precedes the first row
  expect_equal(out$v_interval[2], 31)          # 11 Jan - 10 Feb inclusive
  expect_equal(out$v_interval[3], 29)          # 11 Feb - 10 Mar inclusive (leap)
  # consecutive intervals must not double count
  expect_equal(sum(out$v_interval, na.rm = TRUE),
               as.numeric(max(obs$date) - min(obs$date)))
  expect_error(interval_total(obs[c(2, 1, 3), , drop = FALSE], src, "v"),
               "sorted by date")
  # a vector reaching the function instead of a frame must say so clearly
  expect_error(interval_total(obs$date, src, "v"), "data frame with")
})

test_that("days_since_event measures from the preceding event only", {
  src <- data.frame(date = as.Date(c("2010-02-25", "2010-03-10")), flood = c(5, 7))
  obs <- as.Date(c("2010-01-01", "2010-03-01", "2010-03-20"))
  expect_equal(days_since_event(obs, src, "flood"), c(NA, 4L, 10L))
  # threshold excludes sub-threshold days
  src2 <- data.frame(date = as.Date(c("2010-03-01", "2010-03-10")), flood = c(1, 7))
  expect_equal(days_since_event(as.Date("2010-03-05"), src2, "flood", threshold = 5),
               NA_integer_)
})

test_that("transmission_loss differences the reach and flags non-closure", {
  up <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 10, 5, 0, 0))
  dn <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 7, 3, 0, 0))
  tl <- transmission_loss(up, dn, "q")
  expect_equal(tl$loss, c(0, 3, 2, 0, 0))

  # ungauged inflow makes downstream exceed upstream: not a loss, so NA
  dn2 <- dn; dn2$q[2] <- 14
  expect_true(is.na(transmission_loss(up, dn2, "q")$loss[2]))
  expect_equal(transmission_loss(up, dn2, "q", negative_to_na = FALSE)$loss[2], -4)

  # only dates present in both gauges are returned
  expect_equal(nrow(transmission_loss(up, dn[1:3, ], "q")), 3L)
})

test_that("channel_recharge scales loss and guards the fraction", {
  expect_equal(channel_recharge(c(100, 200)), c(75, 150))
  expect_equal(channel_recharge(100, fraction = 0.5), 50)
  expect_true(is.na(channel_recharge(NA_real_)))
  expect_error(channel_recharge(100, fraction = 1.4), "between 0 and 1")
  expect_error(channel_recharge(100, fraction = NA), "between 0 and 1")

  df <- data.frame(loss = c(100, 200))
  expect_equal(channel_recharge(df)$recharge, c(75, 150))
  expect_error(channel_recharge(data.frame(x = 1)), "`loss` column")
})

test_that("cmb_recharge implements the classical balance", {
  # recharge = rainfall * Cl_rain / Cl_gw
  expect_equal(cmb_recharge(300, 5, 150), 10)
  expect_equal(cmb_recharge(c(200, 400), 5, 100), c(10, 20))
  expect_error(cmb_recharge(300, 5, 0), "must be positive")
  expect_error(cmb_recharge(-1, 5, 100), "non-negative")
})
