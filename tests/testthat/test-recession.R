test_that("recession_segments finds falling limbs and includes the peak", {
  d <- data.frame(date = as.Date("2000-01-01") + seq(0, 90, by = 10),
                  q_ls = c(100, 80, 60, 50, 70, 60, 40, 30, 90, 70))
  s <- recession_segments(d, min_n = 3)
  expect_equal(nrow(s), 2L)
  # first limb: the 100 peak plus three falls
  expect_equal(s$q_start[1], 100)
  expect_equal(s$q_end[1], 50)
  expect_equal(s$n[1], 4L)
  # second limb starts at the 70 peak
  expect_equal(s$q_start[2], 70)
  expect_equal(s$q_end[2], 30)
  expect_true(all(s$q_end < s$q_start))
  expect_true(all(s$drop_frac > 0 & s$drop_frac < 1))
})

test_that("recession_segments filters honour their thresholds", {
  d <- data.frame(date = as.Date("2000-01-01") + seq(0, 90, by = 10),
                  q_ls = c(100, 80, 60, 50, 70, 60, 40, 30, 90, 70))
  expect_equal(nrow(recession_segments(d, min_n = 5)), 0L)
  expect_true(all(recession_segments(d, min_n = 3, min_span = 25)$span_days >= 25))
  expect_true(all(recession_segments(d, min_n = 3, min_drop = 0.5)$drop_frac >= 0.5))
  expect_equal(attr(recession_segments(d, min_n = 99L - 96L), "n_obs"), 10L)
})

test_that("recession_segments validates its inputs", {
  d <- data.frame(date = as.Date("2000-01-01") + 0:5, q_ls = c(5, 4, 3, 2, 1, 0.5))
  expect_error(recession_segments(d, q = "nope"), "not found")
  expect_error(recession_segments(d, min_n = 2), "at least 3")
  expect_error(recession_segments(data.frame(date = 1:6, q_ls = 6:1)), "class Date")
  bad <- d; bad$q_ls[3] <- 0
  expect_error(recession_segments(bad), "strictly positive")
})

test_that("a known exponential recession returns its own kappa", {
  kappa <- 60
  dates <- as.Date("2000-01-01") + seq(0, 180, by = 15)
  q     <- 500 * exp(-as.numeric(dates - dates[1]) / kappa)
  r     <- recession_constant(data.frame(date = dates, q_ls = q), min_n = 3)
  expect_equal(nrow(r$segments), 1L)
  expect_equal(r$segments$kappa_days, kappa, tolerance = 1e-8)
  expect_equal(r$segments$r2, 1, tolerance = 1e-8)
  expect_equal(r$segments$half_life_days, kappa * log(2), tolerance = 1e-8)
  expect_true(r$segments$resolved)
  expect_equal(r$coverage, 1)
})

test_that("Parks & Smith eq.6 round-trips through aquifer_from_recession", {
  S <- 0.05; Tr <- 400; R <- 1200
  kappa <- 4 * R^2 * S / (pi^2 * Tr)
  got <- aquifer_from_recession(kappa, half_width = R, transmissivity = Tr)
  expect_equal(got$storage, S, tolerance = 1e-10)
  back <- aquifer_from_recession(kappa, half_width = R, storage = S)
  expect_equal(back$transmissivity, Tr, tolerance = 1e-10)
  expect_equal(got$s_over_t, S / Tr, tolerance = 1e-10)
})

test_that("kappa follows the sensitivities Parks & Smith report", {
  # conclusion (2): kappa increases with storage coefficient and wadi width,
  # and decreases with increasing permeability (transmissivity).
  k <- function(R, S, Tr) 4 * R^2 * S / (pi^2 * Tr)
  expect_true(k(1000, 0.10, 400) > k(1000, 0.05, 400))          # storage
  expect_true(k(1200, 0.05, 400) > k(800, 0.05, 400))           # wadi width
  expect_true(k(1200, 0.05, 400) > k(1200, 0.05, 800))          # transmissivity
  # their Fig. 9: contours of kappa are straight and parallel in S-K space,
  # i.e. kappa depends on S and T only through the ratio S/T
  expect_equal(k(1000, 0.05, 400), k(1000, 0.10, 800), tolerance = 1e-12)
  # Fig. 8b widths, same aquifer: kappa scales as R^2
  w <- c(450, 800, 1200)
  expect_equal(k(w, 0.05, 400) / k(w[1], 0.05, 400), (w / w[1])^2,
               tolerance = 1e-12)
  # eq. 6 has no falaj-gradient term, which is their other stated finding:
  # gradient changes the flow magnitude but not the rate of recession
  expect_false(any(grepl("gradient|slope",
                         names(formals(aquifer_from_recession)))))
})

test_that("aquifer_from_recession vectorises over half_width and guards itself", {
  out <- aquifer_from_recession(243, half_width = c(500, 1000, 2000),
                                transmissivity = 400)
  expect_equal(nrow(out), 3L)
  expect_true(all(diff(out$storage) < 0))     # wider wadi, less storage needed
  expect_error(aquifer_from_recession(243, 1000, storage = 0.1,
                                      transmissivity = 400), "at most one")
  expect_error(aquifer_from_recession(-1, 1000), "must be positive")
  expect_warning(aquifer_from_recession(243, half_width = 300,
                                        transmissivity = 400), "porosity")
})

test_that("contributing_length inverts the eq.6 peak coefficient", {
  L <- 1500; R <- 1000; Tr <- 400; a <- 0.01
  q0 <- a * pi * Tr * L^2 / (2 * R)
  expect_equal(contributing_length(q0, R, Tr, a), L, tolerance = 1e-10)
  # longer falaj for the same aquifer means a larger peak
  expect_true(contributing_length(2 * q0, R, Tr, a) >
              contributing_length(q0, R, Tr, a))
  expect_error(contributing_length(-1, R, Tr, a), "positive")
})

test_that("the falaj Daris record gives the documented recession result", {
  r <- recession_constant(daris_q, min_n = 3)
  expect_s3_class(r, "falaj_recession")
  expect_equal(nrow(r$segments), 62L)
  expect_equal(stats::median(r$segments$kappa_days), 122.9, tolerance = 0.1)
  expect_equal(stats::median(r$segments$n), 4)
  expect_equal(sum(r$segments$resolved), 27L)
  expect_equal(r$coverage, 0.64, tolerance = 0.01)
  # the headline: the observed recession is far too slow to be reconciled
  # with the 1992 pumping-test storage coefficient of 0.01 at any wadi
  # half-width Parks & Smith regard as plausible (they tested 450-1200 m)
  inv <- suppressWarnings(
    aquifer_from_recession(stats::median(r$segments$kappa_days),
                           half_width = c(450, 1200, 2000),
                           transmissivity = 400))
  expect_true(all(inv$storage > 0.03))
  expect_true(inv$storage[1] > 0.35)      # implausible porosity at 450 m
  expect_true(inv$storage[2] > 8 * 0.01)  # 8x the published value at 1200 m
  expect_output(print(r), "Parks & Smith 1983")
})
