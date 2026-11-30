# Purpose: Antecedent-recharge windows for irregularly sampled falaj records,
#          and arid-zone channel recharge estimation after Sen (2008).
# Author:  falaj package authors
# Date:    2026-11-29

# ----------------------------------------------------------------
# Section: internal helpers
# ----------------------------------------------------------------

# Expand a daily series onto a complete integer day index, returning the value
# vector (NA where the source has no row) and the index origin. Windowed sums
# are then prefix-sum lookups, which is exact and O(n) rather than O(n*m).
.daily_index <- function(dates, values) {
  d <- as.integer(dates)
  o <- min(d); n <- max(d) - o + 1L
  v <- rep(NA_real_, n)
  v[d - o + 1L] <- values
  list(origin = o, value = v, n = n)
}

# Sum and observation count over the closed day interval [lo, hi].
.window_stats <- function(idx, lo, hi) {
  v <- idx$value
  csum <- c(0, cumsum(ifelse(is.na(v), 0, v)))
  ccnt <- c(0, cumsum(!is.na(v)))
  a <- pmax(lo - idx$origin + 1L, 1L)
  b <- pmin(hi - idx$origin + 1L, idx$n)
  ok <- b >= a
  s <- rep(NA_real_, length(lo)); k <- rep(NA_integer_, length(lo))
  s[ok] <- csum[b[ok] + 1L] - csum[a[ok]]
  k[ok] <- ccnt[b[ok] + 1L] - ccnt[a[ok]]
  list(sum = s, n_obs = k)
}

# ----------------------------------------------------------------
# Section: antecedent recharge
# ----------------------------------------------------------------

#' Antecedent rainfall or flood totals before each observation
#'
#' For every row of `obs`, sums a daily driver series (rainfall, flood volume)
#' over each of several windows ending on the observation date. These are the
#' covariates that let a falaj discharge measurement be interpreted against the
#' recharge that preceded it.
#'
#' Each window `w` covers the closed interval from `date - (w - 1)` to `date`,
#' so a 3-day window includes the observation date and the two days before it.
#' Days on which the driver series has no row are treated as contributing
#' nothing to the sum, which is correct for a gauge that records zeros
#' explicitly but not for one that simply stops reporting. The companion
#' `_cov` column gives the fraction of days in the window that carried a
#' record, so a total computed over a half-reported window can be recognised
#' and discarded rather than silently believed.
#'
#' @param obs A data frame of observations containing a `Date` column.
#' @param source A daily driver series: a data frame with a `Date` column and
#'   a numeric value column.
#' @param value_col Name of the numeric column in `source` to sum.
#' @param windows Integer vector of window lengths in days.
#' @param date_col Name of the date column, present in both frames.
#' @param prefix Prefix for the generated column names.
#' @param coverage Logical; append the `_cov` coverage columns.
#'
#' @return `obs` with one column `<prefix>_<w>d` per window (and, by default,
#'   `<prefix>_<w>d_cov`).
#' @references Sen, Z. (2008) \emph{Wadi Hydrology}. CRC Press, Boca Raton.
#' @export
#' @examples
#' obs <- data.frame(date = as.Date(c("2010-06-01", "2010-07-01")))
#' src <- data.frame(date = seq(as.Date("2010-01-01"), by = "day",
#'                              length.out = 300), rain_mm = 1)
#' antecedent_recharge(obs, src, "rain_mm", windows = c(3, 10))
antecedent_recharge <- function(obs, source, value_col,
                                windows = c(3, 10, 21, 30, 45),
                                date_col = "date", prefix = NULL,
                                coverage = TRUE) {
  if (!is.data.frame(obs) || !date_col %in% names(obs)) {
    stop("`obs` must be a data frame with a `", date_col, "` column.", call. = FALSE)
  }
  if (!is.data.frame(source) || !date_col %in% names(source)) {
    stop("`source` must be a data frame with a `", date_col, "` column.", call. = FALSE)
  }
  if (!value_col %in% names(source)) {
    stop("`value_col` not found in `source`: ", value_col, call. = FALSE)
  }
  if (!inherits(obs[[date_col]], "Date") || !inherits(source[[date_col]], "Date")) {
    stop("Both `date` columns must be of class Date.", call. = FALSE)
  }
  windows <- as.integer(windows)
  if (any(is.na(windows)) || any(windows < 1L)) {
    stop("`windows` must be positive whole numbers of days.", call. = FALSE)
  }
  if (anyDuplicated(source[[date_col]])) {
    stop("`source` has duplicated dates; aggregate it to one row per day first.",
         call. = FALSE)
  }
  if (is.null(prefix)) prefix <- value_col

  idx <- .daily_index(source[[date_col]], as.numeric(source[[value_col]]))
  hi  <- as.integer(obs[[date_col]])

  out <- obs
  for (w in windows) {
    st <- .window_stats(idx, hi - (w - 1L), hi)
    out[[paste0(prefix, "_", w, "d")]] <- st$sum
    if (coverage) out[[paste0(prefix, "_", w, "d_cov")]] <- st$n_obs / w
  }
  out
}

#' Driver total between consecutive observations
#'
#' Sums a daily driver series over each inter-observation interval, so that an
#' irregularly gauged record can be related to everything that happened since
#' the previous gauging rather than to a fixed-length window that may miss or
#' double-count events.
#'
#' The interval for row `i` is the half-open span from the previous observation
#' date (exclusive) to the current observation date (inclusive). The first row
#' has no preceding observation and is therefore `NA`.
#'
#' @inheritParams antecedent_recharge
#' @param name Name of the generated total column.
#'
#' @return `obs` with added columns `<name>`, `<name>_days` (interval length)
#'   and `<name>_cov` (fraction of interval days carrying a record).
#' @export
#' @examples
#' obs <- data.frame(date = as.Date(c("2010-01-10", "2010-02-10")))
#' src <- data.frame(date = seq(as.Date("2010-01-01"), by = "day",
#'                              length.out = 90), flood = 2)
#' interval_total(obs, src, "flood")
interval_total <- function(obs, source, value_col, date_col = "date",
                           name = NULL) {
  if (is.null(name)) name <- paste0(value_col, "_interval")
  if (!is.data.frame(obs) || !date_col %in% names(obs)) {
    stop("`obs` must be a data frame with a `", date_col, "` column. ",
         "Note that single-column subsetting drops to a vector unless ",
         "`drop = FALSE` is given.", call. = FALSE)
  }
  if (!is.data.frame(source) || !all(c(date_col, value_col) %in% names(source))) {
    stop("`source` must be a data frame with `", date_col, "` and `",
         value_col, "` columns.", call. = FALSE)
  }
  if (!inherits(obs[[date_col]], "Date") || !inherits(source[[date_col]], "Date")) {
    stop("Both `date` columns must be of class Date.", call. = FALSE)
  }
  o <- order(obs[[date_col]])
  if (!identical(o, seq_len(nrow(obs)))) {
    stop("`obs` must be sorted by date before computing interval totals.",
         call. = FALSE)
  }
  idx  <- .daily_index(source[[date_col]], as.numeric(source[[value_col]]))
  hi   <- as.integer(obs[[date_col]])
  prev <- c(NA_integer_, utils::head(hi, -1L))
  lo   <- prev + 1L

  st <- .window_stats(idx, ifelse(is.na(lo), hi, lo), hi)
  days <- hi - prev
  out <- obs
  out[[name]] <- ifelse(is.na(prev), NA_real_, st$sum)
  out[[paste0(name, "_days")]] <- days
  out[[paste0(name, "_cov")]] <- ifelse(is.na(prev), NA_real_, st$n_obs / days)
  out
}

#' Days since the most recent event
#'
#' Returns, for each observation date, the number of days since the last date
#' on which the driver series exceeded a threshold. Recession behaviour in a
#' groundwater-fed falaj depends on how long it has been since the aquifer was
#' last recharged, which a windowed total cannot express.
#'
#' @inheritParams antecedent_recharge
#' @param threshold Driver values strictly greater than this count as events.
#'
#' @return An integer vector, `NA` where no event precedes the observation.
#' @export
#' @examples
#' obs <- as.Date(c("2010-03-01", "2010-03-20"))
#' src <- data.frame(date = as.Date(c("2010-02-25", "2010-03-10")),
#'                   flood = c(5, 7))
#' days_since_event(obs, src, "flood")
days_since_event <- function(obs, source, value_col, threshold = 0,
                             date_col = "date") {
  obs_d <- if (inherits(obs, "Date")) obs else obs[[date_col]]
  if (!inherits(obs_d, "Date")) stop("`obs` must supply Dates.", call. = FALSE)
  ev <- source[[date_col]][!is.na(source[[value_col]]) &
                             source[[value_col]] > threshold]
  if (!length(ev)) return(rep(NA_integer_, length(obs_d)))
  ev <- sort(as.integer(ev))
  pos <- findInterval(as.integer(obs_d), ev)
  out <- ifelse(pos == 0L, NA_integer_, as.integer(obs_d) - ev[pmax(pos, 1L)])
  as.integer(out)
}

# ----------------------------------------------------------------
# Section: channel recharge (Sen 2008, ch. 5.3)
# ----------------------------------------------------------------

#' Transmission loss along a wadi reach
#'
#' Differences flow gauged at an upstream and a downstream station to estimate
#' the volume lost to the channel bed along the reach. In an arid wadi this
#' loss is the dominant recharge mechanism for the underlying alluvial aquifer
#' (Sen, 2008, ch. 5.3.1).
#'
#' The estimate is a reach water balance and is only as good as its closure
#' assumption: it attributes the entire upstream-minus-downstream difference to
#' bed infiltration. Where ungauged tributaries join the reach, downstream flow
#' includes water the upstream gauge never saw, the difference is biased
#' downward, and on such days it can even go negative. Negative values are
#' returned as `NA` by default rather than silently truncated to zero, because
#' their presence is diagnostic: it means the closure assumption fails and the
#' resulting loss estimate should be read as a lower bound.
#'
#' @param upstream,downstream Data frames with a `Date` column and a flow
#'   column, gauged at the two ends of the reach.
#' @param value_col Name of the flow column in both frames.
#' @param date_col Name of the date column in both frames.
#' @param negative_to_na Logical; return negative differences as `NA`.
#'
#' @return A data frame with `date`, `upstream`, `downstream` and `loss`,
#'   covering dates present in both inputs.
#' @references Sen, Z. (2008) \emph{Wadi Hydrology}. CRC Press, Boca Raton,
#'   section 5.3.1.
#' @seealso [channel_recharge()]
#' @export
#' @examples
#' up <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 10, 5, 0, 0))
#' dn <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 7, 3, 0, 0))
#' transmission_loss(up, dn, "q")
transmission_loss <- function(upstream, downstream, value_col,
                              date_col = "date", negative_to_na = TRUE) {
  for (nm in c("upstream", "downstream")) {
    df <- get(nm)
    if (!is.data.frame(df) || !all(c(date_col, value_col) %in% names(df))) {
      stop("`", nm, "` must be a data frame with `", date_col, "` and `",
           value_col, "` columns.", call. = FALSE)
    }
  }
  u <- data.frame(date = upstream[[date_col]],   upstream   = as.numeric(upstream[[value_col]]))
  d <- data.frame(date = downstream[[date_col]], downstream = as.numeric(downstream[[value_col]]))
  out <- merge(u, d, by = "date", all = FALSE, sort = TRUE)
  out$loss <- out$upstream - out$downstream
  if (negative_to_na) out$loss[!is.na(out$loss) & out$loss < 0] <- NA_real_
  rownames(out) <- NULL
  out
}

#' Convert transmission loss to aquifer recharge
#'
#' Scales channel transmission loss by the fraction of bed infiltration that
#' reaches the water table. Not all infiltrated water becomes recharge: some is
#' retained as residual moisture in the unsaturated zone and some is lost to
#' evaporation where the water table lies close to the surface.
#'
#' The default fraction of 0.75 is the average reported by Sorman and
#' Abdulrazzak (1993) for an experimental reach in Wadi Tabalah, southwestern
#' Saudi Arabia, and quoted by Sen (2008) as the working value for arid wadi
#' systems. It is a transferred constant, not a locally measured one; for a
#' specific wadi it should be replaced with a value derived from local water
#' table response, and the sensitivity of any conclusion to it should be
#' reported.
#'
#' @param loss Numeric vector of transmission-loss volumes, or a data frame as
#'   returned by [transmission_loss()].
#' @param fraction Fraction of bed infiltration reaching the water table.
#'
#' @return A numeric vector of recharge volumes in the units of `loss`, or the
#'   input data frame with a `recharge` column added.
#' @references Sorman, A.U. and Abdulrazzak, M.J. (1993) Infiltration-recharge
#'   through wadi beds in arid regions. \emph{Hydrological Sciences Journal}
#'   38(3), 173-186. Sen, Z. (2008) \emph{Wadi Hydrology}, section 5.3.1.
#' @seealso [transmission_loss()]
#' @export
#' @examples
#' channel_recharge(c(100, 250, NA))
#' channel_recharge(c(100, 250), fraction = 0.5)
channel_recharge <- function(loss, fraction = 0.75) {
  if (!is.numeric(fraction) || length(fraction) != 1L ||
      is.na(fraction) || fraction < 0 || fraction > 1) {
    stop("`fraction` must be a single number between 0 and 1.", call. = FALSE)
  }
  if (is.data.frame(loss)) {
    if (!"loss" %in% names(loss)) {
      stop("Data frame input must contain a `loss` column.", call. = FALSE)
    }
    loss$recharge <- loss$loss * fraction
    return(loss)
  }
  as.numeric(loss) * fraction
}

#' Recharge by the classical chloride mass balance
#'
#' Estimates recharge as the depth of rainfall needed to produce the observed
#' groundwater chloride concentration, given the concentration in rainfall.
#' Chloride is used because it is conservative: it is neither leached from nor
#' adsorbed by sediment, so its concentration rises only as water is removed by
#' evaporation and transpiration.
#'
#' The method assumes that the atmosphere is the only chloride source, that
#' there are no additional sources or sinks along the flow path, and that
#' rainfall and its chloride load are in long-term steady state. These hold
#' best in the upstream parts of a catchment; downstream of evaporite deposits
#' or irrigation return flow they fail, and the estimate is then meaningless
#' rather than merely imprecise.
#'
#' @param rainfall_mm Annual rainfall depth, in millimetres.
#' @param cl_rain Chloride concentration in rainfall, mg/L.
#' @param cl_groundwater Chloride concentration in groundwater, mg/L.
#'
#' @return Recharge depth in millimetres per year.
#' @references Wood, W.W. and Sanford, W.E. (1995) Chemical and isotopic
#'   methods for quantifying ground-water recharge in a regional, semiarid
#'   environment. \emph{Ground Water} 33(3), 458-468. Sen, Z. (2008)
#'   \emph{Wadi Hydrology}, section 5.5.
#' @export
#' @examples
#' cmb_recharge(rainfall_mm = 300, cl_rain = 5, cl_groundwater = 150)
cmb_recharge <- function(rainfall_mm, cl_rain, cl_groundwater) {
  if (any(!is.na(cl_groundwater) & cl_groundwater <= 0)) {
    stop("`cl_groundwater` must be positive.", call. = FALSE)
  }
  if (any(!is.na(cl_rain) & cl_rain < 0) ||
      any(!is.na(rainfall_mm) & rainfall_mm < 0)) {
    stop("`rainfall_mm` and `cl_rain` must be non-negative.", call. = FALSE)
  }
  rainfall_mm * cl_rain / cl_groundwater
}
