test_that("detect_flow_from_sm separates a planted signal", {
  set.seed(42)
  dates <- seq(as.Date("2016-01-01"), by = 3, length.out = 300)
  wet   <- sort(sample(seq_along(dates), 15))
  sm    <- data.frame(date = dates, ssm = 2.2 + stats::rnorm(300, 0, 0.08))
  sm$ssm[wet] <- sm$ssm[wet] + 2
  ev <- data.frame(date = seq(min(dates), max(dates), by = "day"))
  ev$flood_m3d <- 0
  ev$flood_m3d[ev$date %in% dates[wet]] <- 5000

  r <- detect_flow_from_sm(sm, ev)
  expect_s3_class(r, "falaj_sm_flood")
  expect_gt(r$auc, 0.9)
  expect_lt(r$auc_p, 1e-5)
  expect_equal(sum(r$intervals$event), length(wet))
  expect_gt(r$contingency$POD, 0.8)
  expect_gt(r$contingency$PSS, 0.8)
  expect_output(print(r), "soil moisture")
})

test_that("pure noise gives no detection", {
  set.seed(7)
  dates <- seq(as.Date("2016-01-01"), by = 3, length.out = 300)
  sm <- data.frame(date = dates, ssm = stats::rnorm(300, 2.2, 0.08))
  ev <- data.frame(date = seq(min(dates), max(dates), by = "day"))
  ev$flood_m3d <- 0
  ev$flood_m3d[sample(nrow(ev), 20)] <- 5000
  r <- detect_flow_from_sm(sm, ev)
  expect_gt(r$auc_p, 0.05)          # no significant separation
  expect_lt(abs(r$auc - 0.5), 0.25)
})

test_that("detect_flow_from_sm validates its inputs", {
  sm <- data.frame(date = seq(as.Date("2016-01-01"), by = 3, length.out = 20), ssm = 1:20)
  ev <- data.frame(date = seq(as.Date("2016-01-01"), by = "day", length.out = 60),
                   flood_m3d = 0)
  expect_error(detect_flow_from_sm(sm, ev, sm_col = "nope"), "not found")
  expect_error(detect_flow_from_sm(sm, ev), "three intervals")
  bad <- sm; bad$date <- as.integer(bad$date)
  expect_error(detect_flow_from_sm(bad, ev), "class Date")
})
