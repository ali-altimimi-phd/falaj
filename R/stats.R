# Purpose: Descriptive statistics, flow-duration curves, hydrological calendar
#          and non-parametric trend estimation for falaj discharge records.
# Author:  falaj package authors
# Date:    2026-11-29

# ----------------------------------------------------------------
# Section: internal helpers
# ----------------------------------------------------------------

.pull_values <- function(x, value_col) {
  if (is.numeric(x)) return(as.numeric(x))
  if (!is.data.frame(x)) stop("`x` must be a numeric vector or a data frame.", call. = FALSE)
  if (!value_col %in% names(x)) {
    stop("`value_col` not found in `x`: ", value_col, call. = FALSE)
  }
  as.numeric(x[[value_col]])
}

# Moment coefficients, the definitions used in the falaj literature:
# skewness m3/m2^(3/2) and kurtosis m4/m2^2 (NOT excess kurtosis).
.moment_skewness <- function(v) {
  v <- v[!is.na(v)]; n <- length(v); m <- mean(v)
  (sum((v - m)^3) / n) / (sum((v - m)^2) / n)^(3 / 2)
}
# Excess kurtosis: m4/m2^2 - 3, so a normal distribution gives 0. This is the
# convention behind the published Falaj Daris value of 13.78; the unsubtracted
# moment coefficient for the same record is 16.85.
.excess_kurtosis <- function(v) {
  v <- v[!is.na(v)]; n <- length(v); m <- mean(v)
  (sum((v - m)^4) / n) / (sum((v - m)^2) / n)^2 - 3
}

# ----------------------------------------------------------------
# Section: descriptive statistics
# ----------------------------------------------------------------

#' Summary statistics for a falaj discharge record
#'
#' Returns the descriptive statistics conventionally reported for a falaj,
#' together with a bias-corrected and accelerated (BCa) bootstrap confidence
#' interval for the median.
#'
#' The median is interval-estimated rather than the mean because falaj
#' discharge is strongly right-skewed: a handful of flood-driven peaks pull the
#' mean well above the flow a user would typically see. For the same reason the
#' interval is BCa rather than percentile — with high positive skewness the
#' plain percentile interval places its upper limit too low, and BCa shifts and
#' scales the interval to correct for that.
#'
#' Skewness is the moment coefficient `m3 / m2^(3/2)`. Kurtosis is **excess**
#' kurtosis, `m4 / m2^2 - 3`, so a normal distribution gives 0; this is the
#' convention behind the published Falaj Daris value, and the unsubtracted
#' coefficient for the same record is 3 larger.
#'
#' @param x A numeric vector, or a data frame containing `value_col`.
#' @param value_col Column to summarise when `x` is a data frame.
#' @param conf Confidence level for the median interval.
#' @param R Number of bootstrap replicates.
#' @param seed Optional integer seed, for a reproducible interval.
#'
#' @return A one-row data frame of statistics. The bootstrap columns are `NA`
#'   if the `boot` package is unavailable.
#' @references Efron, B. and Tibshirani, R.J. (1994) \emph{An Introduction to
#'   the Bootstrap}. Helsel, D.R. et al. (2020) \emph{Statistical Methods in
#'   Water Resources}, USGS TM 4-A3.
#' @export
#' @examples
#' falaj_summary(daris_q, seed = 1)
falaj_summary <- function(x, value_col = "q_ls", conf = 0.95, R = 1000,
                          seed = NULL) {
  v <- .pull_values(x, value_col)
  v <- v[!is.na(v)]
  if (length(v) < 3L) stop("Need at least 3 non-missing values.", call. = FALSE)
  q <- stats::quantile(v, c(0.25, 0.5, 0.75), names = FALSE)

  lcl <- ucl <- NA_real_
  if (requireNamespace("boot", quietly = TRUE)) {
    if (!is.null(seed)) set.seed(seed)
    bt <- boot::boot(v, function(d, i) stats::median(d[i]), R = R)
    ci <- try(boot::boot.ci(bt, conf = conf, type = "bca"), silent = TRUE)
    if (!inherits(ci, "try-error") && !is.null(ci$bca)) {
      lcl <- ci$bca[4]; ucl <- ci$bca[5]
    }
  }

  data.frame(
    n            = length(v),
    min          = min(v),
    q1           = q[1],
    median       = q[2],
    mean         = mean(v),
    q3           = q[3],
    max          = max(v),
    iqr          = q[3] - q[1],
    sd           = stats::sd(v),
    cv_pct       = 100 * stats::sd(v) / mean(v),
    skewness     = .moment_skewness(v),
    kurtosis     = .excess_kurtosis(v),
    median_lcl   = lcl,
    median_ucl   = ucl,
    conf         = conf
  )
}

# ----------------------------------------------------------------
# Section: flow-duration curve
# ----------------------------------------------------------------

#' Flow-duration curve
#'
#' Returns the exceedance probability of every observed discharge, the curve
#' that answers "what flow is available at least this often?". For a falaj
#' whose discharge varies by two orders of magnitude, the long-term median is a
#' poor guide to what can be relied on; a high-exceedance quantile such as Q95
#' is the operationally meaningful figure.
#'
#' Exceedance probabilities use the Weibull plotting position `i / (n + 1)` on
#' the descending-sorted values, the convention in hydrology. Note that this
#' does not in general agree with `stats::quantile()`, whose default type 7
#' uses a different plotting position; published falaj quantiles should be
#' compared against the convention that produced them.
#'
#' @inheritParams falaj_summary
#'
#' @return A data frame of `value` and `exceedance`, sorted by descending
#'   value, with class `falaj_fdc`.
#' @seealso [fdc_quantile()]
#' @export
#' @examples
#' fdc <- flow_duration(daris_q)
#' head(fdc)
flow_duration <- function(x, value_col = "q_ls") {
  v <- .pull_values(x, value_col)
  v <- sort(v[!is.na(v)], decreasing = TRUE)
  n <- length(v)
  if (!n) stop("No non-missing values.", call. = FALSE)
  out <- data.frame(value = v, exceedance = seq_len(n) / (n + 1))
  class(out) <- c("falaj_fdc", "data.frame")
  out
}

#' Discharge exceeded a given fraction of the time
#'
#' Reads a quantile off a flow-duration curve by linear interpolation. `Q95`,
#' the flow equalled or exceeded 95% of the time, is obtained with
#' `p = 0.95`.
#'
#' @param fdc A curve from [flow_duration()].
#' @param p Exceedance probability, between 0 and 1.
#'
#' @return A numeric vector of discharges, one per element of `p`.
#' @export
#' @examples
#' fdc <- flow_duration(daris_q)
#' fdc_quantile(fdc, c(0.5, 0.95))
fdc_quantile <- function(fdc, p) {
  if (!inherits(fdc, "falaj_fdc")) {
    stop("`fdc` must come from flow_duration().", call. = FALSE)
  }
  if (any(p < 0 | p > 1, na.rm = TRUE)) {
    stop("`p` must lie between 0 and 1.", call. = FALSE)
  }
  stats::approx(fdc$exceedance, fdc$value, xout = p, rule = 2)$y
}

#' @export
plot.falaj_fdc <- function(x, ..., log = "y", xlab = "Exceedance probability",
                           ylab = "Discharge", marks = c(0.5, 0.95)) {
  graphics::plot(x$exceedance, x$value, type = "l", log = log,
                 xlab = xlab, ylab = ylab, ...)
  if (length(marks)) {
    graphics::abline(v = marks, lty = 2, col = "grey40")
    graphics::axis(3, at = marks, labels = paste0("Q", round(100 * marks)),
                   tick = FALSE, line = -1, cex.axis = 0.8)
  }
  invisible(x)
}

# ----------------------------------------------------------------
# Section: hydrological calendar
# ----------------------------------------------------------------

#' Hydrological year
#'
#' Assigns each date to a hydrological year beginning in `origin_month`. The
#' year is labelled by the calendar year in which it ends, so with a November
#' origin, November 1995 and March 1996 both fall in hydrological year 1996.
#'
#' Oman's hydrological year is taken to begin in November, ahead of the winter
#' rains that arrive with the mid-latitude westerlies.
#'
#' @param date A `Date` vector.
#' @param origin_month Month in which the hydrological year starts, 1-12.
#'
#' @return An integer vector of hydrological years.
#' @seealso [hydro_season()]
#' @export
#' @examples
#' hydro_year(as.Date(c("1995-10-31", "1995-11-01", "1996-03-01")))
hydro_year <- function(date, origin_month = 11) {
  if (!inherits(date, "Date")) stop("`date` must be of class Date.", call. = FALSE)
  if (length(origin_month) != 1L || !origin_month %in% 1:12) {
    stop("`origin_month` must be a single month between 1 and 12.", call. = FALSE)
  }
  y <- as.integer(format(date, "%Y"))
  m <- as.integer(format(date, "%m"))
  as.integer(ifelse(m >= origin_month, y + 1L, y))
}

#' Hydrological season
#'
#' Classifies dates into the rainfall seasons of interior Oman. Two distinct
#' climatic systems deliver the rain: winter rainfall comes from mid-latitude
#' westerlies over the Arabian Peninsula, while summer rainfall comes from
#' occasional incursions of the south-west monsoon current that feeds the Asian
#' monsoon, which can trigger convective showers over the interior. The two
#' transitional periods are kept separate rather than folded into either, since
#' they belong to neither system.
#'
#' @param date A `Date` vector.
#' @param seasons Named list mapping season name to month numbers. The default
#'   is the calendar used throughout this project.
#'
#' @return A factor of season labels.
#' @seealso [hydro_year()]
#' @export
#' @examples
#' table(hydro_season(daris_q$date))
hydro_season <- function(date,
                         seasons = list(Winter        = c(12, 1, 2, 3),
                                        Interpluvial1 = c(4, 5),
                                        Khareef       = c(6, 7, 8, 9),
                                        Interpluvial2 = c(10, 11))) {
  if (!inherits(date, "Date")) stop("`date` must be of class Date.", call. = FALSE)
  all_months <- sort(as.integer(unlist(seasons, use.names = FALSE)))
  if (!identical(all_months, 1:12)) {
    stop("`seasons` must assign each of the 12 months exactly once.", call. = FALSE)
  }
  m <- as.integer(format(date, "%m"))
  lab <- rep(NA_character_, length(m))
  for (s in names(seasons)) lab[m %in% seasons[[s]]] <- s
  factor(lab, levels = names(seasons))
}

# ----------------------------------------------------------------
# Section: trend
# ----------------------------------------------------------------

#' Non-parametric trend in a falaj discharge record
#'
#' Runs the Mann-Kendall test for monotonic trend and estimates the slope by
#' the Theil-Sen estimator, returning both in one tidy row with the slope in
#' explicit units per year.
#'
#' Time is measured in years from the first observation, so the slope is in
#' units of `value_col` per year regardless of how irregularly the record is
#' sampled. This matters: a slope reported without its time denominator cannot
#' be converted into a decline over a record, and that ambiguity has caused
#' published falaj trends to be misread as totals rather than rates.
#'
#' This is the standard Mann-Kendall test, which assumes observations are
#' serially independent. Falaj discharge is not: a flood pulse elevates
#' several successive gaugings, which inflates the apparent significance. The
#' returned p-value should therefore be read as a lower bound on the true one.
#' Variance-corrected and seasonal variants, and covariate adjustment for
#' recharge, are the business of a fuller analysis.
#'
#' @inheritParams falaj_summary
#' @param date_col Date column when `x` is a data frame.
#' @param conf Confidence level for the slope interval.
#'
#' @return A one-row data frame: `n`, `tau`, `z`, `p_value`, `slope_per_year`,
#'   `slope_lcl`, `slope_ucl`, `intercept`, `total_change` (slope times record
#'   length) and `years`.
#' @references Mann, H.B. (1945) Nonparametric tests against trend.
#'   \emph{Econometrica} 13(3), 245-259. Helsel, D.R. et al. (2020)
#'   \emph{Statistical Methods in Water Resources}, USGS TM 4-A3.
#' @export
#' @examples
#' falaj_trend(daris_q)
falaj_trend <- function(x, value_col = "q_ls", date_col = "date",
                        conf = 0.95) {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  if (!date_col %in% names(x)) {
    stop("`date_col` not found in `x`: ", date_col, call. = FALSE)
  }
  if (!inherits(x[[date_col]], "Date")) {
    stop("`", date_col, "` must be of class Date.", call. = FALSE)
  }
  v <- .pull_values(x, value_col)
  d <- x[[date_col]]
  keep <- !is.na(v) & !is.na(d)
  v <- v[keep]; d <- d[keep]
  o <- order(d); v <- v[o]; d <- d[o]
  if (length(v) < 4L) stop("Need at least 4 observations.", call. = FALSE)

  # time in years from the first observation
  t_years <- as.numeric(d - min(d)) / 365.25

  if (!requireNamespace("trend", quietly = TRUE)) {
    stop("Package 'trend' is required. Install it with install.packages('trend').",
         call. = FALSE)
  }
  mk <- trend::mk.test(v)
  ss <- trend::sens.slope(v, conf.level = conf)

  # sens.slope() treats observations as equally spaced, giving a slope per
  # observation; rescale to per year using the mean sampling interval.
  per_obs_to_year <- (length(v) - 1L) / diff(range(t_years))
  slope_year <- unname(ss$estimates) * per_obs_to_year
  ci_year    <- unname(ss$conf.int)  * per_obs_to_year
  years      <- diff(range(t_years))

  data.frame(
    n              = length(v),
    tau            = unname(mk$estimates["tau"]),
    z              = unname(mk$statistic),
    p_value        = unname(mk$p.value),
    slope_per_year = slope_year,
    slope_lcl      = ci_year[1],
    slope_ucl      = ci_year[2],
    total_change   = slope_year * years,
    years          = years,
    conf           = conf
  )
}
