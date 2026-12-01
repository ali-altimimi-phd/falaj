test_that("water_balance_year ranks the Daris record as documented", {
  w <- water_balance_year(boreholes, area_km2 = 32.86)
  expect_equal(w$hydro_year[1:3], c(2004L, 2005L, 2007L))
  expect_equal(round(w$change_m[1:3], 3), c(0.104, 0.110, -0.174))
  # no year closes to within 0.10 m; exactly three within 0.25 m
  expect_equal(sum(abs(w$change_m) < 0.10), 0L)
  expect_equal(sum(abs(w$change_m) < 0.25), 3L)
  # residual storage scales with specific yield and with the head change
  expect_equal(w$residual_mcm_sy0.1[1],
               round(0.1 * abs(w$change_m[1]) * 32.86, 3))
  expect_true(all(w$residual_mcm_sy0.01 < w$residual_mcm_sy0.1))
})

test_that("water_balance_year uses per-site anomalies, not raw elevations", {
  # two sites 100 m apart in elevation, the second entering late; a raw mean
  # would jump when it joins, an anomaly mean must not
  d <- rbind(
    data.frame(date = seq(as.Date("2000-10-01"), by = "month", length.out = 36),
               wl_mamsl = 500, borehole = "A"),
    data.frame(date = seq(as.Date("2002-10-01"), by = "month", length.out = 12),
               wl_mamsl = 600, borehole = "B"))
  w <- water_balance_year(d)
  expect_true(all(abs(w$change_m) < 1e-8))
})

test_that("balance_closure inverts the balance exactly", {
  # plant a known unknown and recover it
  Sy <- 0.05; dh <- 0.11; A <- 32.86; truth <- 3.2
  known_in  <- c(a = 2.334, b = 1.500, c = 0.978)
  storage   <- Sy * dh * A
  known_out <- c(out = sum(known_in) + truth - storage)
  r <- balance_closure(known_in, known_out, change_m = dh, area_km2 = A,
                       storage_yields = Sy)
  expect_equal(r$solved_mcm, round(truth, 3), tolerance = 1e-6)
  expect_equal(r$storage_mcm, round(storage, 3), tolerance = 1e-6)
})

test_that("balance_closure reproduces the wadi al-Abyadh HY2005 result", {
  r <- balance_closure(
    inflows  = c(tanuf_dam = 2.334, channel = 1.500, falaj_tanuf = 0.978),
    outflows = c(falaj_daris = 6.135, et = 1.02, throughflow = 0.39,
                 abstraction = 0.07),
    change_m = 0.110, area_km2 = 32.86,
    storage_yields = c(0.01, 0.19))
  expect_equal(round(attr(r, "intercept"), 2), 2.80)
  expect_equal(round(attr(r, "slope"), 2), 3.61)
  # the whole point: the answer barely moves across a 19-fold range of Sy
  expect_lt(diff(range(r$solved_mcm)), 0.7)
  # and it excludes the satellite-derived estimates of 6.0 and 6.3
  expect_true(all(r$solved_mcm < 5))
})

test_that("balance_closure guards its inputs and does not clamp", {
  expect_error(balance_closure(c(a = 1), c(b = NA_real_), 0.1, 32.86), "missing")
  # a bare logical NA is not a numeric vector, and is caught as that
  expect_error(balance_closure(c(a = 1), c(b = NA), 0.1, 32.86), "numeric")
  expect_error(balance_closure(c(a = 1), c(b = 2), 0.1, -1), "positive")
  # an impossible combination returns a negative term rather than hiding it
  neg <- balance_closure(c(huge = 99), c(small = 1), 0.1, 32.86,
                         storage_yields = 0.05)
  expect_lt(neg$solved_mcm, 0)
})
