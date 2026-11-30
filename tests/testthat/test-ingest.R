# Purpose: contract tests for the discharge ingest, validation and alignment.

test_that("bundled daris_q reproduces the published record", {
  expect_equal(nrow(daris_q), 446L)
  expect_equal(sum(daris_q$source == "Gov"), 405L)
  expect_equal(sum(daris_q$source == "Habsi"), 41L)
  expect_equal(min(daris_q$date), as.Date("1982-03-02"))
  expect_equal(max(daris_q$date), as.Date("2020-07-07"))
  # published summary statistics, in L/s
  expect_equal(min(daris_q$q_ls), 29)
  expect_equal(max(daris_q$q_ls), 2160)
  expect_equal(unname(stats::median(daris_q$q_ls)), 238.5)
  expect_equal(round(mean(daris_q$q_ls), 1), 298.4)
})

test_that("the unit contract holds", {
  expect_equal(daris_q$q_ls, daris_q$q_m3s * 1000)
  expect_silent(validate_discharge(daris_q))
  expect_identical(validate_discharge(daris_q), daris_q)
})

test_that("validate_discharge rejects broken tables", {
  bad <- daris_q
  bad$q_ls <- bad$q_ls * 2
  expect_error(validate_discharge(bad), "unit contract")

  dup <- rbind(daris_q[1, ], daris_q[1, ])
  expect_error(validate_discharge(dup), "Duplicated date")

  zero <- daris_q[1:3, ]; zero$q_m3s[2] <- 0; zero$q_ls[2] <- 0
  expect_error(validate_discharge(zero), "non-positive")

  big <- daris_q[1:3, ]; big$q_m3s[1] <- 500; big$q_ls[1] <- 5e5
  expect_error(validate_discharge(big), "sanity bound")

  chr <- daris_q[1:3, ]; chr$date <- as.character(chr$date)
  expect_error(validate_discharge(chr), "must be of class Date")

  expect_error(validate_discharge(daris_q[, c("date", "q_m3s")]),
               "Missing required column")
})

test_that("daily_axis spans inclusively and rejects bad input", {
  expect_equal(nrow(daily_axis("2001-01-01", "2001-12-31")), 365L)
  expect_equal(nrow(daily_axis("2000-01-01", "2000-12-31")), 366L)  # leap
  expect_equal(nrow(daily_axis("2001-01-01", "2001-01-01")), 1L)
  expect_error(daily_axis("2001-12-31", "2001-01-01"), "must not precede")
  expect_error(daily_axis("not a date", "2001-01-01"), "valid dates")
})

test_that("alignment preserves every observation and flags gaps", {
  a <- align_to_daily_axis(daris_q)
  expect_equal(sum(a$is_observed), nrow(daris_q))
  expect_equal(sum(!is.na(a$q_ls)), nrow(daris_q))
  # axis is complete and contiguous
  expect_equal(nrow(a),
               as.integer(max(daris_q$date) - min(daris_q$date)) + 1L)
  expect_true(all(diff(a$date) == 1))
  # no observation falls outside the default axis
  expect_true(all(daris_q$date %in% a$date))
  # alignment must not invent values
  expect_equal(sum(a$is_observed), sum(!is.na(a$q_m3s)))
})

test_that("alignment honours explicit bounds", {
  a <- align_to_daily_axis(daris_q, from = "1979-01-01", to = "2025-12-31")
  expect_equal(min(a$date), as.Date("1979-01-01"))
  expect_equal(max(a$date), as.Date("2025-12-31"))
  expect_equal(sum(a$is_observed), nrow(daris_q))
})

test_that("align_to_daily_axis rejects malformed input", {
  expect_error(align_to_daily_axis(data.frame(x = 1)), "`date` column")
  expect_error(align_to_daily_axis(data.frame(date = "2001-01-01", v = 1)),
               "must be of class Date")
  expect_error(align_to_daily_axis(daris_q, observed_col = "nope"),
               "not found")
})

test_that("the Habsi gap-fill lands where the ministry record is silent", {
  habsi <- daris_q$date[daris_q$source == "Habsi"]
  gov   <- daris_q$date[daris_q$source == "Gov"]
  expect_length(intersect(habsi, gov), 0L)
  # the ministry record is empty across 1987-1988; the gap-fill is not
  expect_equal(sum(format(gov, "%Y") %in% c("1987", "1988")), 0L)
  expect_gt(sum(format(habsi, "%Y") %in% c("1987", "1988")), 0L)
})
