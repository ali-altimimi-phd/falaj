# ----------------------------------------------------------------
# Satellite and reanalysis rainfall
#
# What is here, and what is deliberately not, follows a test rather than an
# intention. NASA POWER daily rainfall was compared against all three gauges
# this package carries before any of this was written; the result is in the
# project's satellite_verdict.md and is summarised on each help page below.
#
# The short version: POWER reproduces long-run rainfall VOLUME at the wadi
# floor to within a few percent, tracks month-to-month variation at the
# mountain station well (r = 0.87), and fails at everything else that matters
# for a falaj. It cannot resolve the orographic gradient, it cannot detect the
# heavy days that generate recharge, and a bias correction fitted on one
# period does not transfer to the next.
#
# So this file offers ingest and diagnostics. It does NOT offer a bias
# correction or a gap-filling function, because the test did not support them
# for this catchment. Run gauge_satellite_bias() on your own data and decide
# for yourself.
# ----------------------------------------------------------------

#' Read a NASA POWER daily export
#'
#' Reads the CSV that the POWER Data Access Viewer or the POWER API produces,
#' with or without the `-BEGIN HEADER-` block, and returns a tidy data frame.
#' The POWER missing-value code `-999` is converted to `NA`.
#'
#' This function does not reach the network. Download the export yourself and
#' point at the file: a package that silently calls an API is a package whose
#' examples break when the API changes, and whose results cannot be
#' reproduced from the file you kept.
#'
#' @param path Path to the CSV.
#' @param lower_names Lower-case the parameter columns. `TRUE` by default, so
#'   `PRECTOTCORR` becomes `prectotcorr`.
#'
#' @return A data frame with `date`, `lon`, `lat` and one column per POWER
#'   parameter. Attributes `power_lon` and `power_lat` carry the requested
#'   point.
#' @seealso [gauge_satellite_bias()], [grid_resolution_check()]
#' @export
#' @examples
#' f <- tempfile(fileext = ".csv")
#' writeLines(c("LON,LAT,YEAR,MM,DD,DOY,YYYYMMDD,PRECTOTCORR",
#'              "57.52,23.02,1981,1,1,1,1981-01-01,0.04",
#'              "57.52,23.02,1981,1,2,2,1981-01-02,-999"), f)
#' read_power(f)
read_power <- function(path, lower_names = TRUE) {
  if (!file.exists(path)) stop("File not found: ", path, call. = FALSE)
  lines <- readLines(path, warn = FALSE)
  hdr <- grep("^\\s*(LON|YEAR|PARAMETER)\\b", lines)
  skip <- if (length(hdr)) hdr[1] - 1L else 0L
  x <- utils::read.csv(path, skip = skip, stringsAsFactors = FALSE,
                       check.names = FALSE)
  names(x) <- trimws(names(x))

  if ("YYYYMMDD" %in% names(x)) {
    x$date <- as.Date(as.character(x$YYYYMMDD), format = "%Y-%m-%d")
    if (anyNA(x$date)) {
      x$date <- as.Date(as.character(x$YYYYMMDD), format = "%Y%m%d")
    }
  } else if (all(c("YEAR", "DOY") %in% names(x))) {
    x$date <- as.Date(x$DOY - 1, origin = paste0(x$YEAR, "-01-01"))
  } else if (all(c("YEAR", "MO", "DY") %in% names(x))) {
    x$date <- as.Date(sprintf("%04d-%02d-%02d", x$YEAR, x$MO, x$DY))
  } else {
    stop("No recognisable date columns. Expected YYYYMMDD, or YEAR with DOY, ",
         "or YEAR/MO/DY.", call. = FALSE)
  }

  lon <- if ("LON" %in% names(x)) x$LON[1] else NA_real_
  lat <- if ("LAT" %in% names(x)) x$LAT[1] else NA_real_
  drop <- c("YEAR", "MM", "MO", "DD", "DY", "DOY", "YYYYMMDD", "LON", "LAT")
  params <- setdiff(names(x), c(drop, "date"))
  for (p in params) {
    v <- suppressWarnings(as.numeric(x[[p]]))
    v[!is.na(v) & v <= -999] <- NA_real_
    x[[p]] <- v
  }
  out <- x[, c("date", params), drop = FALSE]
  if (lower_names) names(out) <- c("date", tolower(params))
  out$lon <- lon; out$lat <- lat
  out <- out[order(out$date), c("date", "lon", "lat", setdiff(names(out),
                                 c("date", "lon", "lat")))]
  rownames(out) <- NULL
  attr(out, "power_lon") <- lon
  attr(out, "power_lat") <- lat
  out
}

#' Do two points fall in the same satellite grid cell?
#'
#' Gridded rainfall products return the value of the cell a point falls in, not
#' a value interpolated to the point. Two stations inside one cell therefore
#' receive **identical** series, and nothing in the returned file says so.
#'
#' This is not hypothetical. The POWER extracts held for this project, one
#' requested at Sayq (1,986 m) and one at Mudayfy (600 m), 14.1 km apart, are
#' identical in every data column on all 16,436 days, because POWER's
#' half-degree cell contains both. Sayq receives 3.6 times the rainfall of the
#' Nizwa gauge. Treating those two files as independent evidence uses the same
#' numbers twice.
#'
#' @param lon,lat Numeric vectors of requested point coordinates.
#' @param resolution Grid spacing in degrees. 0.5 for NASA POWER
#'   precipitation, 0.05 for CHIRPS, 0.1 for GPM IMERG.
#' @param labels Optional names for the points.
#' @param warn Emit a warning when any two points share a cell.
#'
#' @return A data frame of the points with their cell indices and a `cell`
#'   label, invisibly if there is nothing to report.
#' @seealso [read_power()]
#' @export
#' @examples
#' # The two points this project requested from NASA POWER
#' grid_resolution_check(lon = c(57.5202, 57.6473), lat = c(23.0179, 23.0671),
#'                       resolution = 0.5, labels = c("Mudayfy", "Sayq"))
#'
#' # CHIRPS, at 0.05 degrees, would separate them
#' grid_resolution_check(lon = c(57.5202, 57.6473), lat = c(23.0179, 23.0671),
#'                       resolution = 0.05, labels = c("Mudayfy", "Sayq"))
grid_resolution_check <- function(lon, lat, resolution = 0.5, labels = NULL,
                                  warn = TRUE) {
  if (length(lon) != length(lat)) {
    stop("`lon` and `lat` must be the same length.", call. = FALSE)
  }
  if (!is.numeric(resolution) || length(resolution) != 1L || resolution <= 0) {
    stop("`resolution` must be a single positive number of degrees.",
         call. = FALSE)
  }
  if (is.null(labels)) labels <- paste0("point", seq_along(lon))
  ix <- floor(lon / resolution); iy <- floor(lat / resolution)
  cell <- paste(ix, iy, sep = "_")
  out <- data.frame(label = labels, lon = lon, lat = lat,
                    cell_x = ix, cell_y = iy, cell = cell,
                    stringsAsFactors = FALSE)
  dup <- cell[duplicated(cell)]
  out$shares_cell <- cell %in% dup
  if (warn && length(dup)) {
    for (d in unique(dup)) {
      who <- labels[cell == d]
      warning("These points fall in the same ", resolution,
              "-degree cell and will return identical series: ",
              paste(who, collapse = ", "), call. = FALSE)
    }
  }
  out
}

#' Compare a gauge record against a gridded rainfall product
#'
#' Reports every diagnostic needed to decide whether a satellite or reanalysis
#' series can be used in place of a gauge, and deliberately stops there. No
#' correction is applied and none is offered.
#'
#' @section Why there is no bias_correct():
#' A mean-ratio, linear-scaling and quantile-mapping correction were all fitted
#' on NASA POWER against the Sayq gauge over 1979-1995 and tested on the
#' held-out 1996-2005. Every one overshot. The mean-ratio factor turned a 53%
#' under-estimate into a 43% over-estimate, annual totals running 137 mm/yr
#' high on an observed mean of 316 mm; quantile mapping was worse than applying
#' no correction at all. A single factor cannot hold across ordinary and
#' extreme years. Correcting the product was therefore not shipped for this
#' catchment, and anyone who wants to try on another should begin by running
#' this function on a calibration period and testing on a period held back.
#'
#' @section Interpreting the result:
#' A high correlation with a bad ratio means the product knows the *shape* of
#' the series and not its *size*, which is enough for ranking years wet or dry
#' and not enough for a water balance. A good ratio with poor detection skill
#' means it reproduces long-run volume while getting individual events wrong,
#' which is enough for a climatology and not enough for antecedent-recharge
#' covariates.
#'
#' @param gauge A data frame with a date column and a rainfall column.
#' @param satellite A data frame with a date column and a rainfall column, for
#'   example the output of [read_power()].
#' @param by Aggregation step: `"day"`, `"month"` or `"year"`.
#' @param gauge_col,sat_col Rainfall column names, in the same units.
#' @param date_col Date column name in both.
#' @param thresholds Rainfall thresholds, in the data's units, at which to
#'   report detection skill. Used only when `by = "day"`.
#' @param min_days For `by = "month"` or `"year"`, the minimum number of gauge
#'   days a period must have before it is counted. A partly observed period
#'   totals low and would otherwise read as a dry one. Ignored when the gauge
#'   record is already monthly.
#'
#' @return A list of class `falaj_sat_bias` with `summary` (one row: n, means,
#'   bias, ratio, RMSE, Pearson, Spearman) and, for `by = "day"`, `detection`
#'   (one row per threshold: hits, misses, false alarms, probability of
#'   detection, false alarm ratio).
#' @references The test behind this function is documented in the project's
#'   `satellite_verdict.md`.
#' @seealso [read_power()], [grid_resolution_check()]
#' @export
#' @examples
#' set.seed(1)
#' days <- seq(as.Date("2000-01-01"), as.Date("2004-12-31"), by = "day")
#' g <- data.frame(date = days, rain_mm = rgamma(length(days), 0.08, 0.05))
#' s <- data.frame(date = days, rain_mm = g$rain_mm * 0.4 +
#'                   rgamma(length(days), 0.05, 0.08))
#' gauge_satellite_bias(g, s, by = "month")
gauge_satellite_bias <- function(gauge, satellite, by = c("day", "month", "year"),
                                 gauge_col = "rain_mm", sat_col = "rain_mm",
                                 date_col = "date",
                                 thresholds = c(0.1, 10, 20),
                                 min_days = NULL) {
  by <- match.arg(by)
  for (nm in c(date_col, gauge_col)) {
    if (!nm %in% names(gauge)) stop("Column not found in `gauge`: ", nm, call. = FALSE)
  }
  for (nm in c(date_col, sat_col)) {
    if (!nm %in% names(satellite)) stop("Column not found in `satellite`: ", nm, call. = FALSE)
  }
  g <- data.frame(date = as.Date(gauge[[date_col]]),
                  g = as.numeric(gauge[[gauge_col]]))
  s <- data.frame(date = as.Date(satellite[[date_col]]),
                  s = as.numeric(satellite[[sat_col]]))
  g <- g[!is.na(g$g) & !is.na(g$date), , drop = FALSE]
  s <- s[!is.na(s$s) & !is.na(s$date), , drop = FALSE]

  if (by == "day") {
    j <- merge(g, s, by = "date")
  } else {
    fmt <- if (by == "month") "%Y-%m" else "%Y"
    gk <- format(g$date, fmt); sk <- format(s$date, fmt)
    gn <- tapply(g$g, gk, length)
    ga <- tapply(g$g, gk, sum); sa <- tapply(s$s, sk, sum)
    if (is.null(min_days)) {
      # if the gauge is already aggregated there is one row per period
      min_days <- if (stats::median(gn) <= 1) 1 else
        if (by == "month") 25 else 350
    }
    keep <- names(gn)[gn >= min_days]
    k <- intersect(keep, names(sa))
    j <- data.frame(date = k, g = as.numeric(ga[k]), s = as.numeric(sa[k]),
                    stringsAsFactors = FALSE)
  }
  if (nrow(j) < 3L) stop("Fewer than 3 paired periods.", call. = FALSE)

  summ <- data.frame(
    by = by, n = nrow(j),
    gauge_mean = mean(j$g), sat_mean = mean(j$s),
    bias = mean(j$s) - mean(j$g),
    ratio = sum(j$s) / sum(j$g),
    rmse = sqrt(mean((j$s - j$g)^2)),
    pearson = stats::cor(j$g, j$s),
    spearman = stats::cor(j$g, j$s, method = "spearman"),
    stringsAsFactors = FALSE)

  det <- NULL
  if (by == "day") {
    det <- do.call(rbind, lapply(thresholds, function(th) {
      gw <- j$g >= th; sw <- j$s >= th
      hit <- sum(gw & sw); miss <- sum(gw & !sw); fa <- sum(!gw & sw)
      data.frame(threshold = th, gauge_days = sum(gw), sat_days = sum(sw),
                 hits = hit, misses = miss, false_alarms = fa,
                 pod = if (hit + miss > 0) hit / (hit + miss) else NA_real_,
                 far = if (hit + fa > 0) fa / (hit + fa) else NA_real_)
    }))
    rownames(det) <- NULL
  }
  structure(list(summary = summ, detection = det, paired = j),
            class = "falaj_sat_bias")
}

#' @export
print.falaj_sat_bias <- function(x, ...) {
  s <- x$summary
  cat("Gauge against gridded product, by ", s$by, "\n", sep = "")
  cat("  n = ", s$n, " | gauge mean ", format(round(s$gauge_mean, 2)),
      " | product mean ", format(round(s$sat_mean, 2)), "\n", sep = "")
  cat("  bias ", sprintf("%+.3f", s$bias), " | ratio ", sprintf("%.3f", s$ratio),
      " | RMSE ", sprintf("%.2f", s$rmse), "\n", sep = "")
  cat("  Pearson ", sprintf("%.3f", s$pearson), " | Spearman ",
      sprintf("%.3f", s$spearman), "\n", sep = "")
  if (!is.null(x$detection)) {
    cat("\n  detection skill\n")
    print(format(x$detection, digits = 3), row.names = FALSE)
  }
  if (abs(log(s$ratio)) > log(1.25) && s$pearson > 0.7) {
    cat("\n  Note: the correlation is high but the ratio is not near 1. The\n",
        "  product knows the shape of this series, not its size.\n", sep = "")
  }
  invisible(x)
}
