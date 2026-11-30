# Purpose: Qanat death-point estimation after Mirani Moghadam et al. (2021),
#          with a regression alternative to the published two-endpoint
#          estimator, and a synthetic generator for tests and examples.
# Author:  falaj package authors
# Date:    2026-11-29

# ----------------------------------------------------------------
# Section: water-table drawdown
# ----------------------------------------------------------------

#' Water-table drawdown rate
#'
#' Fits water level against time by ordinary least squares and returns the
#' drawdown rate in metres per year. A falling regional water table is the
#' mechanism by which a qanat dies: as the table drops below the floor of the
#' tunnel, the water-bearing section shortens and discharge falls.
#'
#' Supplying `by` fits one trend per borehole, which is usually what you want
#' before pooling: boreholes that disagree in sign are a sign that a single
#' basin-wide rate is not a meaningful summary.
#'
#' Ordinary least squares assumes independent errors. Water levels measured
#' weeks apart in the same borehole are strongly autocorrelated, so the
#' standard error and the interval returned here are optimistic. They describe
#' the fit, not the uncertainty in the physical drawdown rate.
#'
#' A fitted slope and a rank-based trend test can disagree, and in the bundled
#' [boreholes] data one of them does. Least squares finds every one of the
#' twelve boreholes falling, whereas Mann-Kendall finds NSA-15A rising
#' (z = +2.22, as published). Neither is wrong; the series simply is not
#' monotonic. Its decade means rise from 568 m in the 1980s to 574 m in the
#' 1990s and fall back to 567 m in the 2000s, and half of all its observations
#' were taken during that elevated decade. A fitted mean slope and a rank
#' test summarise such a record differently, and neither summarises it well.
#' Where the two disagree, plot the series before quoting either.
#'
#' @param x A data frame of water-level observations.
#' @param date_col Date column.
#' @param level_col Water-level column, in metres above a fixed datum. Levels
#'   must increase upward, so that a falling table gives a negative slope.
#' @param by Optional grouping column, typically borehole identity.
#' @param conf Confidence level for the slope interval.
#'
#' @return A data frame with one row per group (or a single row): `n`,
#'   `slope_m_per_year`, `slope_lcl`, `slope_ucl`, `r_squared`, `years`.
#'   `drawdown_m_per_year` is the positive rate of fall, i.e. `-slope`.
#' @references Mirani Moghadam, H., Karami, G.H., Bagheri, R. and Barati, R.
#'   (2021) Death time estimation of water heritages in Gonabad Plain, Iran.
#'   \emph{Environmental Earth Sciences} 80, 127.
#' @seealso [discharge_sensitivity()], [death_time()]
#' @export
#' @examples
#' gwl_trend(boreholes, level_col = "wl_mamsl", by = "borehole")
gwl_trend <- function(x, date_col = "date", level_col = "wl_mamsl",
                      by = NULL, conf = 0.95) {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  for (cc in c(date_col, level_col, by)) {
    if (!cc %in% names(x)) stop("Column not found in `x`: ", cc, call. = FALSE)
  }
  if (!inherits(x[[date_col]], "Date")) {
    stop("`", date_col, "` must be of class Date.", call. = FALSE)
  }

  fit_one <- function(d) {
    d <- d[!is.na(d[[level_col]]) & !is.na(d[[date_col]]), , drop = FALSE]
    if (nrow(d) < 3L) {
      return(data.frame(n = nrow(d), slope_m_per_year = NA_real_,
                        slope_lcl = NA_real_, slope_ucl = NA_real_,
                        r_squared = NA_real_, years = NA_real_))
    }
    t_years <- as.numeric(d[[date_col]] - min(d[[date_col]])) / 365.25
    m  <- stats::lm(d[[level_col]] ~ t_years)
    ci <- stats::confint(m, "t_years", level = conf)
    data.frame(n = nrow(d),
               slope_m_per_year = unname(stats::coef(m)[2]),
               slope_lcl = ci[1], slope_ucl = ci[2],
               r_squared = summary(m)$r.squared,
               years = diff(range(t_years)))
  }

  if (is.null(by)) {
    out <- fit_one(x)
  } else {
    gs  <- split(x, x[[by]])
    out <- do.call(rbind, lapply(names(gs), function(g) {
      cbind(stats::setNames(data.frame(g, stringsAsFactors = FALSE), by),
            fit_one(gs[[g]]))
    }))
  }
  out$drawdown_m_per_year <- -out$slope_m_per_year
  rownames(out) <- NULL
  out
}

# ----------------------------------------------------------------
# Section: effective precipitation
# ----------------------------------------------------------------

#' Annual effective precipitation
#'
#' Sums, per year, only those daily rainfall totals exceeding a threshold.
#' Light rain in an arid catchment wets the soil and evaporates; only the
#' larger falls generate the runoff that recharges an alluvial aquifer, so a
#' thresholded total is a better index of recharge-producing rain than the
#' annual total.
#'
#' The purpose is to find pairs of years whose recharge input was comparable,
#' so that a change in discharge between them can be attributed to the falling
#' water table rather than to the weather. The 20 mm default is the threshold
#' used by Mirani Moghadam et al. (2021) in the Gonabad Plain.
#'
#' @param x A data frame of daily rainfall.
#' @param date_col Date column.
#' @param rain_col Daily rainfall column, in millimetres.
#' @param threshold Daily totals strictly above this count toward the sum.
#' @param hydrological Logical; group by hydrological year ([hydro_year()])
#'   rather than calendar year.
#'
#' @return A data frame of `year`, `effective_mm`, `total_mm` and `n_days`
#'   (the number of days exceeding the threshold).
#' @references Mirani Moghadam, H. et al. (2021), \emph{Environmental Earth
#'   Sciences} 80, 127.
#' @export
#' @examples
#' head(effective_precip(rain_mudayfy))
effective_precip <- function(x, date_col = "date", rain_col = "rain_mm",
                             threshold = 20, hydrological = TRUE) {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  for (cc in c(date_col, rain_col)) {
    if (!cc %in% names(x)) stop("Column not found in `x`: ", cc, call. = FALSE)
  }
  if (!inherits(x[[date_col]], "Date")) {
    stop("`", date_col, "` must be of class Date.", call. = FALSE)
  }
  d <- x[!is.na(x[[rain_col]]), , drop = FALSE]
  yr <- if (hydrological) hydro_year(d[[date_col]]) else
    as.integer(format(d[[date_col]], "%Y"))
  r  <- as.numeric(d[[rain_col]])
  eff <- ifelse(r > threshold, r, 0)
  agg <- data.frame(
    year          = sort(unique(yr)),
    effective_mm  = as.numeric(tapply(eff, yr, sum)[order(unique(yr))]),
    total_mm      = as.numeric(tapply(r,   yr, sum)[order(unique(yr))]),
    n_days        = as.integer(tapply(r > threshold, yr, sum)[order(unique(yr))])
  )
  rownames(agg) <- NULL
  agg
}

# ----------------------------------------------------------------
# Section: discharge sensitivity to drawdown
# ----------------------------------------------------------------

#' Discharge lost per metre of water-table drawdown
#'
#' Estimates how much discharge a qanat loses for each metre the water table
#' falls. This is the quantity that converts a drawdown rate into a death
#' time.
#'
#' Two estimators are offered. `"endpoint"` reproduces the published method:
#' the discharge difference between two nominated years is divided by the
#' drawdown between them, with the years chosen to have comparable effective
#' precipitation so that rainfall is held roughly constant. It rests on two
#' numbers and therefore has no sampling uncertainty to report, and it inherits
#' whatever was peculiar about those two years. `"regression"` instead
#' regresses period-mean discharge on period-mean water level across the whole
#' record, which uses every year and yields a standard error and confidence
#' interval. Where both can be computed, report both: a large disagreement
#' means the endpoint pair was not representative.
#'
#' @param discharge A data frame of discharge observations.
#' @param levels A data frame of water-level observations.
#' @param method `"regression"` or `"endpoint"`.
#' @param q_col,level_col Value columns in `discharge` and `levels`.
#' @param date_col Date column in both.
#' @param by Optional column in `levels` identifying the monitoring site. When
#'   given, each site's levels are converted to anomalies about that site's own
#'   mean before the annual average is taken. **Supply this whenever `levels`
#'   pools more than one borehole.** Averaging raw elevations across boreholes
#'   that sit at different ground levels and enter the record in different
#'   years makes the annual mean move when the panel changes rather than when
#'   the water table does, and the resulting sensitivity is biased. For the
#'   twelve wadi al-Abyadh boreholes the two routes differ by a factor of about
#'   three. Anomalies are in metres, so the sensitivity keeps its units.
#' @param years For `"endpoint"`, a length-2 vector of the two years compared.
#' @param hydrological Group by hydrological year rather than calendar year.
#' @param conf Confidence level for the regression interval.
#'
#' @return A one-row data frame: `method`, `sensitivity` (discharge units per
#'   metre of drawdown, positive when a falling table reduces discharge),
#'   `sens_lcl`, `sens_ucl`, `n`, `r_squared`.
#' @seealso [death_time()], [gwl_trend()]
#' @export
#' @examples
#' sim <- simulate_qanat(seed = 1)
#' discharge_sensitivity(sim$discharge, sim$levels)
#'
#' # Twelve pooled boreholes: always identify the site
#' discharge_sensitivity(daris_q, boreholes, by = "borehole")
discharge_sensitivity <- function(discharge, levels,
                                  method = c("regression", "endpoint"),
                                  q_col = "q_ls", level_col = "wl_mamsl",
                                  date_col = "date", by = NULL, years = NULL,
                                  hydrological = TRUE, conf = 0.95) {
  method <- match.arg(method)
  yr <- function(d) if (hydrological) hydro_year(d) else
    as.integer(format(d, "%Y"))

  qa <- stats::aggregate(list(q = as.numeric(discharge[[q_col]])),
                         by = list(year = yr(discharge[[date_col]])),
                         FUN = mean, na.rm = TRUE)
  lv <- as.numeric(levels[[level_col]])
  if (!is.null(by)) {
    if (!by %in% names(levels)) {
      stop("Column not found in `levels`: ", by, call. = FALSE)
    }
    g  <- as.character(levels[[by]])
    mu <- tapply(lv, g, mean, na.rm = TRUE)
    lv <- lv - as.numeric(mu[g])      # per-site anomaly, metres
  } else {
    site <- intersect(c("borehole", "site_id", "local_id"), names(levels))
    if (length(site) && length(unique(levels[[site[1]]])) > 1L) {
      warning("`levels` pools ", length(unique(levels[[site[1]]])),
              " sites but `by` is NULL, so raw elevations are being averaged. ",
              "Pass by = \"", site[1], "\" to use per-site anomalies instead.",
              call. = FALSE)
    }
  }
  la <- stats::aggregate(list(level = lv),
                         by = list(year = yr(levels[[date_col]])),
                         FUN = mean, na.rm = TRUE)
  m <- merge(qa, la, by = "year")
  m <- m[stats::complete.cases(m), , drop = FALSE]

  if (method == "endpoint") {
    if (is.null(years) || length(years) != 2L) {
      stop("`years` must give exactly two years for the endpoint method.",
           call. = FALSE)
    }
    s <- m[m$year %in% years, , drop = FALSE]
    if (nrow(s) != 2L) {
      stop("Both years must be present in the paired record; found ",
           nrow(s), ".", call. = FALSE)
    }
    s <- s[order(s$year), ]
    dq <- s$q[1] - s$q[2]          # discharge lost
    dl <- s$level[1] - s$level[2]  # metres the table fell
    if (dl == 0) stop("No drawdown between the two years.", call. = FALSE)
    return(data.frame(method = "endpoint", sensitivity = dq / dl,
                      sens_lcl = NA_real_, sens_ucl = NA_real_,
                      n = 2L, r_squared = NA_real_))
  }

  if (nrow(m) < 3L) stop("Need at least 3 paired periods.", call. = FALSE)
  fit <- stats::lm(q ~ level, data = m)
  ci  <- stats::confint(fit, "level", level = conf)
  data.frame(method = "regression",
             sensitivity = unname(stats::coef(fit)[2]),
             sens_lcl = ci[1], sens_ucl = ci[2],
             n = nrow(m), r_squared = summary(fit)$r.squared)
}

# ----------------------------------------------------------------
# Section: death point
# ----------------------------------------------------------------

#' Time until a qanat ceases to flow
#'
#' Combines a current discharge, the discharge lost per metre of drawdown, and
#' the rate at which the water table is falling, into the drawdown still
#' available before discharge reaches zero and the number of years that
#' drawdown will take.
#'
#' The estimate is a linear extrapolation and should be read as such. It
#' assumes the discharge-drawdown response stays linear all the way to zero
#' flow, and that the drawdown rate stays at its present value. Neither is
#' guaranteed: a qanat usually becomes unusable before its discharge reaches
#' zero, and for a Dawudi falaj drawing on a confined share of the aquifer the
#' practical endpoint arrives earlier still. Treat the result as the date by
#' which the present trajectory would have exhausted the resource, not as a
#' prediction of failure.
#'
#' The interval is obtained by propagating the sensitivity interval through
#' the calculation, which is monotone: a smaller sensitivity implies a longer
#' life. It therefore reflects uncertainty in the discharge-drawdown response
#' only, not in the drawdown rate itself.
#'
#' @param current_q Present discharge, in the same units as the sensitivity.
#' @param sensitivity Discharge lost per metre of drawdown, or a one-row data
#'   frame from [discharge_sensitivity()].
#' @param drawdown_rate Rate of water-table fall, metres per year (positive).
#' @param from_year Optional reference year, added to the estimate to give a
#'   calendar year.
#'
#' @return A one-row data frame: `drawdown_to_death` (metres), `years`,
#'   `years_lcl`, `years_ucl`, and `year_of_death` when `from_year` is given.
#' @references Mirani Moghadam, H. et al. (2021), \emph{Environmental Earth
#'   Sciences} 80, 127.
#' @seealso [discharge_sensitivity()], [gwl_trend()]
#' @export
#' @examples
#' # Qasabeh qanat, Gonabad Plain: 122 L/s, 7.75 L/s per metre, 0.1 m/yr
#' death_time(122, 20 / 2.58, 0.1)
death_time <- function(current_q, sensitivity, drawdown_rate,
                       from_year = NULL) {
  lcl <- ucl <- NA_real_
  if (is.data.frame(sensitivity)) {
    if (!"sensitivity" %in% names(sensitivity)) {
      stop("Data frame input must contain a `sensitivity` column.", call. = FALSE)
    }
    lcl <- sensitivity$sens_lcl[1]; ucl <- sensitivity$sens_ucl[1]
    sensitivity <- sensitivity$sensitivity[1]
  }
  if (!is.numeric(current_q) || current_q <= 0) {
    stop("`current_q` must be a positive number.", call. = FALSE)
  }
  if (!is.numeric(sensitivity) || is.na(sensitivity) || sensitivity <= 0) {
    stop("`sensitivity` must be positive: a falling water table must reduce ",
         "discharge for a death time to be defined.", call. = FALSE)
  }
  if (!is.numeric(drawdown_rate) || is.na(drawdown_rate) || drawdown_rate <= 0) {
    stop("`drawdown_rate` must be a positive rate of fall in metres per year.",
         call. = FALSE)
  }

  dad   <- current_q / sensitivity
  years <- dad / drawdown_rate
  # years is decreasing in sensitivity, so the bounds swap
  yl <- if (!is.na(ucl) && ucl > 0) current_q / ucl / drawdown_rate else NA_real_
  yu <- if (!is.na(lcl) && lcl > 0) current_q / lcl / drawdown_rate else NA_real_

  out <- data.frame(drawdown_to_death = dad, years = years,
                    years_lcl = yl, years_ucl = yu)
  if (!is.null(from_year)) out$year_of_death <- from_year + years
  out
}

# ----------------------------------------------------------------
# Section: synthetic data
# ----------------------------------------------------------------

#' Simulate a qanat under a falling water table
#'
#' Generates a synthetic discharge record, water-level record and daily
#' rainfall series for a qanat whose aquifer is being drawn down at a constant
#' rate. Provided so that the death-time functions can be tested and
#' demonstrated without ministry data, and so that the behaviour of the
#' estimators under known truth can be examined.
#'
#' The output is synthetic. It is not a model of any real qanat and must never
#' be presented as observations of one.
#'
#' @param n_years Length of the simulated record.
#' @param q0 Discharge at the start, in litres per second.
#' @param level0 Water level at the start, metres above datum.
#' @param drawdown_rate Rate of water-table fall, metres per year.
#' @param sensitivity Discharge lost per metre of drawdown.
#' @param q_noise,level_noise Standard deviations of the observation noise.
#' @param obs_per_year Observations per year for discharge and levels.
#' @param start Date of the first observation.
#' @param seed Optional seed.
#'
#' @return A list of three data frames: `discharge`, `levels` and `rain`,
#'   plus a `truth` row recording the parameters used.
#' @export
#' @examples
#' sim <- simulate_qanat(seed = 1)
#' str(sim$truth)
simulate_qanat <- function(n_years = 30, q0 = 120, level0 = 600,
                           drawdown_rate = 0.1, sensitivity = 8,
                           q_noise = 4, level_noise = 0.15,
                           obs_per_year = 12, start = as.Date("1990-01-01"),
                           seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  n <- as.integer(n_years * obs_per_year)
  dates <- start + round(seq(0, n_years * 365.25, length.out = n))
  t_yr  <- as.numeric(dates - start) / 365.25

  level <- level0 - drawdown_rate * t_yr + stats::rnorm(n, 0, level_noise)
  q     <- q0 - sensitivity * drawdown_rate * t_yr + stats::rnorm(n, 0, q_noise)
  q     <- pmax(q, 0.1)

  rain_dates <- seq(start, max(dates), by = "day")
  rain <- stats::rgamma(length(rain_dates), shape = 0.08, scale = 60)
  rain[stats::runif(length(rain_dates)) > 0.08] <- 0

  list(
    # The simulated discharge carries both unit columns and a `source`, so
    # that it satisfies validate_discharge() exactly as a real record must.
    # The simulated levels carry a `borehole`, so that gwl_trend(by = ) and
    # discharge_sensitivity(by = ) can be demonstrated on them.
    discharge = data.frame(date = dates, q_m3s = q / 1000, q_ls = q,
                           source = "simulated", stringsAsFactors = FALSE),
    levels    = data.frame(date = dates, borehole = "SIM-1",
                           wl_mamsl = level, stringsAsFactors = FALSE),
    rain      = data.frame(date = rain_dates, rain_mm = round(rain, 1)),
    truth     = data.frame(q0 = q0, level0 = level0,
                           drawdown_rate = drawdown_rate,
                           sensitivity = sensitivity,
                           years_to_death = q0 / sensitivity / drawdown_rate)
  )
}
