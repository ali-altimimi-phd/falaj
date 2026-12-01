# Closing a water balance on a near-stationary year ---------------------------

#' Find candidate water balance years in a water-level record
#'
#' A water balance year is one whose water table ends where it began, so that
#' the change in aquifer storage over the year is approximately zero. In such a
#' year the balance must close, which makes it possible to solve for a term
#' that is otherwise unmeasured. The idea is Rezaei and Mohammadi's (2017).
#'
#' Levels from several sites are converted to anomalies about each site's own
#' mean before averaging, because sites sit at different elevations and enter
#' the record in different years - pooling raw elevations produces a basin
#' index governed by which sites were being measured rather than by the water
#' table. This is the same correction \code{\link{gwl_trend}} applies.
#'
#' @param x A data frame of water levels with date, level and site columns.
#' @param date_col,level_col,site_col Column names. Defaults \code{"date"},
#'   \code{"wl_mamsl"}, \code{"borehole"}.
#' @param origin_month Month in which the hydrological year begins. Default 10
#'   (1 October), the Omani convention.
#' @param area_km2 Aquifer area in square kilometres. If supplied, residual
#'   storage is reported for each specific yield in \code{storage_yields}.
#' @param storage_yields Specific yields at which to express the residual.
#'   Default \code{c(0.01, 0.05, 0.10)}.
#'
#' @return A data frame, one row per hydrological year, sorted by the absolute
#'   change in the basin index: \code{hydro_year}, \code{start_anomaly_m},
#'   \code{end_anomaly_m}, \code{change_m}, and, if \code{area_km2} is given,
#'   one \code{residual_mcm_sy*} column per specific yield. The best-closing
#'   years appear first.
#'
#' @section Choosing a year:
#' A perfectly closed year rarely exists in an aquifer under study for decline,
#' and a residual should always be quoted with the result. Judge a candidate by
#' its residual storage against the balance's inflow total, not by the change
#' in metres: a tenth of a metre is negligible at one specific yield and
#' material at another.
#'
#' @references Rezaei, A. and Mohammadi, Z. (2017) Annual safe groundwater
#'   yield in a semiarid basin using combination of water balance equation and
#'   water table fluctuation. \emph{Journal of African Earth Sciences} 134,
#'   241-248.
#'
#' @seealso \code{\link{balance_closure}} to solve for a term using one of
#'   these years.
#'
#' @examples
#' head(water_balance_year(boreholes, area_km2 = 32.86), 4)
#'
#' @export
water_balance_year <- function(x, date_col = "date", level_col = "wl_mamsl",
                               site_col = "borehole", origin_month = 10,
                               area_km2 = NULL,
                               storage_yields = c(0.01, 0.05, 0.10)) {
  for (nm in c(date_col, level_col, site_col))
    if (!nm %in% names(x)) stop("column '", nm, "' not found in `x`", call. = FALSE)
  if (!inherits(x[[date_col]], "Date"))
    stop("column '", date_col, "' must be of class Date", call. = FALSE)

  d <- x[!is.na(x[[level_col]]), c(date_col, level_col, site_col)]
  names(d) <- c("date", "level", "site")
  if (!nrow(d)) stop("no non-missing levels", call. = FALSE)
  d$anom <- stats::ave(d$level, d$site, FUN = function(v) v - mean(v))

  d$ym <- format(d$date, "%Y-%m")
  m <- stats::aggregate(anom ~ ym, d, mean)
  m$date <- as.Date(paste0(m$ym, "-01"))
  m <- m[order(m$date), ]

  mo <- m[as.integer(format(m$date, "%m")) == origin_month, c("date", "anom")]
  if (nrow(mo) < 2L)
    stop("fewer than two observations of the origin month", call. = FALSE)
  out <- data.frame(
    hydro_year  = as.integer(format(mo$date, "%Y")) + 1L,
    start_anomaly_m = mo$anom,
    end_anomaly_m   = c(mo$anom[-1], NA_real_))
  out$change_m <- out$end_anomaly_m - out$start_anomaly_m
  out <- out[!is.na(out$change_m), ]

  if (!is.null(area_km2)) {
    if (area_km2 <= 0) stop("`area_km2` must be positive", call. = FALSE)
    for (sy in storage_yields)
      out[[paste0("residual_mcm_sy", sy)]] <-
        round(sy * abs(out$change_m) * area_km2, 3)
  }
  out <- out[order(abs(out$change_m)), ]
  rownames(out) <- NULL
  out
}


#' Solve for an unknown water balance term by closing a near-stationary year
#'
#' Given every measured term of an aquifer water balance for one year, and the
#' change in water level over that year, returns the one remaining term as a
#' function of specific yield.
#'
#' The reason to do this on a near-stationary year is that the storage term
#' \eqn{S_y \Delta h A} is then small, so the answer barely depends on specific
#' yield - the parameter that is usually least well known. Pick the year with
#' \code{\link{water_balance_year}} and the result is robust to a wide range of
#' \eqn{S_y}.
#'
#' @param inflows Named numeric vector of measured inflow terms, MCM.
#' @param outflows Named numeric vector of measured outflow terms, MCM.
#' @param change_m Change in water level over the year, metres; positive for a
#'   rise.
#' @param area_km2 Aquifer area, square kilometres.
#' @param storage_yields Specific yields at which to evaluate. Default
#'   \code{c(0.01, 0.05, 0.10, 0.20)}.
#' @param solve_for Either \code{"inflow"} (default) or \code{"outflow"} -
#'   which side the unknown term belongs to.
#'
#' @return A data frame with \code{storage_yield}, \code{storage_mcm} and
#'   \code{solved_mcm}, plus attributes \code{intercept} and \code{slope}
#'   giving the solved term as \code{intercept + slope * storage_yield}. A
#'   negative solved term is returned as computed, not clamped: it means one of
#'   the supplied terms is wrong, and is diagnostic.
#'
#' @references Rezaei, A. and Mohammadi, Z. (2017) \emph{Journal of African
#'   Earth Sciences} 134, 241-248.
#'
#' @examples
#' # wadi al-Abyadh, hydrological year 2005: solve for mountain-front recharge
#' balance_closure(
#'   inflows  = c(tanuf_dam = 2.334, channel = 1.500, falaj_tanuf = 0.978),
#'   outflows = c(falaj_daris = 6.135, et = 1.02, throughflow = 0.39,
#'                abstraction = 0.07),
#'   change_m = 0.110, area_km2 = 32.86)
#'
#' @export
balance_closure <- function(inflows, outflows, change_m, area_km2,
                            storage_yields = c(0.01, 0.05, 0.10, 0.20),
                            solve_for = c("inflow", "outflow")) {
  solve_for <- match.arg(solve_for)
  if (!is.numeric(inflows) || !is.numeric(outflows))
    stop("`inflows` and `outflows` must be numeric vectors", call. = FALSE)
  if (anyNA(c(inflows, outflows, change_m, area_km2)))
    stop("no term may be missing; supply every measured term", call. = FALSE)
  if (area_km2 <= 0) stop("`area_km2` must be positive", call. = FALSE)

  known_in  <- sum(inflows)
  known_out <- sum(outflows)
  # inflows - outflows = Sy * dh * A
  intercept <- if (solve_for == "inflow") known_out - known_in
               else known_in - known_out
  slope <- if (solve_for == "inflow") change_m * area_km2
           else -change_m * area_km2

  out <- data.frame(storage_yield = storage_yields,
                    storage_mcm = round(storage_yields * change_m * area_km2, 3),
                    solved_mcm  = round(intercept + slope * storage_yields, 3))
  attr(out, "intercept") <- intercept
  attr(out, "slope")     <- slope
  attr(out, "solve_for") <- solve_for
  out
}
