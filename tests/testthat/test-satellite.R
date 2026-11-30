test_that("read_power parses the Data Access Viewer format", {
  f <- tempfile(fileext = ".csv")
  writeLines(c("LON,LAT,YEAR,MM,DD,DOY,YYYYMMDD,PRECTOTCORR,T2M_MAX",
               "57.52,23.02,1981,1,1,1,1981-01-01,0.04,26.38",
               "57.52,23.02,1981,1,2,2,1981-01-02,-999,26.28",
               "57.52,23.02,1981,1,3,3,1981-01-03,5.49,27.14"), f)
  x <- read_power(f)
  expect_equal(nrow(x), 3L)
  expect_s3_class(x$date, "Date")
  expect_equal(names(x)[1:3], c("date", "lon", "lat"))
  expect_true(all(c("prectotcorr", "t2m_max") %in% names(x)))
  expect_true(is.na(x$prectotcorr[2]))            # -999 becomes NA
  expect_equal(x$prectotcorr[c(1, 3)], c(0.04, 5.49))
  expect_equal(attr(x, "power_lon"), 57.52)
})

test_that("read_power skips an API header block and keeps original names", {
  f <- tempfile(fileext = ".csv")
  writeLines(c("-BEGIN HEADER-", "NASA/POWER", "some preamble", "-END HEADER-",
               "YEAR,MO,DY,PRECTOTCORR",
               "1981,1,1,0.04", "1981,1,2,0.00"), f)
  x <- read_power(f, lower_names = FALSE)
  expect_equal(nrow(x), 2L)
  expect_equal(x$date, as.Date(c("1981-01-01", "1981-01-02")))
  expect_true("PRECTOTCORR" %in% names(x))
  expect_error(read_power(tempfile()), "File not found")
})

test_that("grid_resolution_check catches the real Sayq/Mudayfy collision", {
  lon <- c(57.5201574952112, 57.6472568745075)
  lat <- c(23.0179370755472, 23.0671498860810)
  # NASA POWER precipitation is on a half-degree grid: both points, 14.1 km
  # apart and 1,386 m different in elevation, land in one cell
  expect_warning(
    r <- grid_resolution_check(lon, lat, 0.5, c("Mudayfy", "Sayq")),
    "same 0.5-degree cell")
  expect_true(all(r$shares_cell))
  expect_equal(length(unique(r$cell)), 1L)
  # CHIRPS at 0.05 degrees separates them, and says nothing
  expect_silent(r2 <- grid_resolution_check(lon, lat, 0.05,
                                            c("Mudayfy", "Sayq")))
  expect_false(any(r2$shares_cell))
  expect_equal(length(unique(r2$cell)), 2L)
})

test_that("grid_resolution_check validates its arguments", {
  expect_error(grid_resolution_check(1:3, 1:2), "same length")
  expect_error(grid_resolution_check(1, 1, resolution = 0), "positive number")
  expect_equal(grid_resolution_check(1, 1, warn = FALSE)$label, "point1")
})

test_that("gauge_satellite_bias recovers a known ratio", {
  days <- seq(as.Date("2001-01-01"), as.Date("2005-12-31"), by = "day")
  set.seed(42)
  g <- data.frame(date = days, rain_mm = rgamma(length(days), 0.1, 0.05))
  s <- data.frame(date = days, rain_mm = g$rain_mm * 0.4)   # exactly 0.4x
  r <- gauge_satellite_bias(g, s, by = "day")
  expect_s3_class(r, "falaj_sat_bias")
  expect_equal(r$summary$ratio, 0.4)
  expect_equal(r$summary$pearson, 1)
  expect_equal(r$summary$n, length(days))
  expect_lt(r$summary$bias, 0)
  m <- gauge_satellite_bias(g, s, by = "month")
  expect_equal(m$summary$ratio, 0.4)
  expect_equal(m$summary$n, 60L)
})

test_that("detection skill counts hits, misses and false alarms correctly", {
  d <- as.Date("2001-01-01") + 0:9
  #            gauge wet on days 1-4 ; product wet on days 3-6
  g <- data.frame(date = d, rain_mm = c(5, 5, 5, 5, 0, 0, 0, 0, 0, 0))
  s <- data.frame(date = d, rain_mm = c(0, 0, 5, 5, 5, 5, 0, 0, 0, 0))
  r <- gauge_satellite_bias(g, s, by = "day", thresholds = 1)
  det <- r$detection
  expect_equal(det$hits, 2); expect_equal(det$misses, 2)
  expect_equal(det$false_alarms, 2)
  expect_equal(det$pod, 0.5); expect_equal(det$far, 0.5)
  expect_equal(det$gauge_days, 4); expect_equal(det$sat_days, 4)
})

test_that("monthly aggregation drops partly observed gauge months", {
  # months observed on only three days must not be compared as if complete
  full <- c(as.Date("2001-01-01") + 0:30, as.Date("2001-03-01") + 0:30,
            as.Date("2001-05-01") + 0:30, as.Date("2001-07-01") + 0:30)
  part <- c(as.Date("2001-02-01") + 0:2, as.Date("2001-04-01") + 0:2)
  d  <- sort(c(full, part))
  g  <- data.frame(date = d, rain_mm = rep(1, length(d)))
  sd <- seq(as.Date("2001-01-01"), as.Date("2001-12-31"), by = "day")
  s  <- data.frame(date = sd, rain_mm = rep(1, length(sd)))
  r <- gauge_satellite_bias(g, s, by = "month", min_days = 25)
  expect_equal(r$summary$n, 4L)            # only the four full months survive
  # an already-monthly gauge is not penalised
  mg <- data.frame(date = seq(as.Date("2001-01-01"), as.Date("2001-12-01"),
                              by = "month"), rain_mm = rep(10, 12))
  ms <- data.frame(date = seq(as.Date("2001-01-01"), as.Date("2001-12-31"),
                              by = "day"), rain_mm = rep(1, 365))
  r2 <- gauge_satellite_bias(mg, ms, by = "month")
  expect_equal(r2$summary$n, 12L)
})

test_that("gauge_satellite_bias validates and prints", {
  g <- data.frame(date = as.Date("2001-01-01") + 0:9, rain_mm = 1:10)
  s <- data.frame(date = as.Date("2001-01-01") + 0:9, rain_mm = 1:10)
  expect_error(gauge_satellite_bias(g, s, gauge_col = "nope"), "Column not found")
  expect_error(gauge_satellite_bias(g[1:2, ], s[1:2, ]), "Fewer than 3")
  expect_output(print(gauge_satellite_bias(g, s)), "detection skill")
  # the shape-not-size note fires when correlation is high and ratio is not 1
  s2 <- data.frame(date = s$date, rain_mm = s$rain_mm * 0.4)
  expect_output(print(gauge_satellite_bias(g, s2, by = "day")),
                "shape of this series")
})
