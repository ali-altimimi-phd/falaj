# Recession analysis of falaj discharge records -------------------------------
#
# Implements the analytical framework of Parks, Y.P. and Smith, P.J. (1983)
# "Factors affecting the flow of aflaj in Oman: a modelling study",
# Journal of Hydrology 65, 293-312.
#
# The point of this module is that it runs on the falaj discharge record
# ALONE.  No boreholes, no pumping test, no rain gauge.  That is the one
# record the water ministries hold for essentially every falaj, so these
# functions apply country-wide rather than only where a research programme
# has installed extra instruments.

#' Identify recession limbs in an irregular discharge record
#'
#' Splits a gauging record into falling limbs: maximal runs of consecutive
#' observations in which discharge decreases monotonically.  The local peak
#' that begins each fall is included as the first point of the limb.
#'
#' Aflaj are gauged irregularly - falaj Daris at a median interval of 30 days -
#' so a "recession" here is a sequence of gaugings, not a continuous curve.
#' Short limbs carry almost no information about the decay rate, hence
#' \code{min_n}.
#'
#' @param x A data frame of discharge observations, or a numeric vector of
#'   discharges (in which case \code{date} must be supplied separately).
#' @param q Name of the discharge column. Default \code{"q_ls"}.
#' @param date Name of the date column, or a Date vector when \code{x} is
#'   numeric. Default \code{"date"}.
#' @param min_n Minimum number of gaugings in a limb, including the peak.
#'   Default 3; fewer than 3 cannot support a fitted slope with any residual.
#' @param min_span Minimum elapsed days from peak to last point. Default 0.
#' @param min_drop Minimum proportional fall from peak to last point, e.g.
#'   \code{0.2} for a 20\% drop. Default 0 (no filter).
#'
#' @return A data frame, one row per limb, with columns \code{segment},
#'   \code{start}, \code{end}, \code{n}, \code{span_days}, \code{q_start},
#'   \code{q_end} and \code{drop_frac}. Rows are ordered by \code{start}.
#'   The attribute \code{"coverage"} gives the fraction of the record's
#'   observations that fall inside a retained limb.
#'
#' @references Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow
#'   of aflaj in Oman: a modelling study. \emph{Journal of Hydrology} 65,
#'   293-312.
#'
#' @seealso \code{\link{recession_constant}} to fit decay rates to these limbs.
#'
#' @examples
#' seg <- recession_segments(daris_q, min_n = 4)
#' nrow(seg)
#' attr(seg, "coverage")
#'
#' @export
recession_segments <- function(x, q = "q_ls", date = "date",
                               min_n = 3, min_span = 0, min_drop = 0) {
  if (is.numeric(x)) {
    if (missing(date) || !inherits(date, "Date"))
      stop("when `x` is numeric, `date` must be a Date vector", call. = FALSE)
    x <- data.frame(date = date, q = x); q <- "q"; date <- "date"
  }
  if (!is.data.frame(x)) stop("`x` must be a data frame or numeric vector",
                              call. = FALSE)
  for (nm in c(q, date))
    if (!nm %in% names(x))
      stop("column '", nm, "' not found in `x`", call. = FALSE)
  if (!inherits(x[[date]], "Date"))
    stop("column '", date, "' must be of class Date", call. = FALSE)
  if (min_n < 3)
    stop("`min_n` must be at least 3", call. = FALSE)

  d <- x[!is.na(x[[q]]) & !is.na(x[[date]]), c(date, q)]
  names(d) <- c("date", "q")
  d <- d[order(d$date), ]
  d <- d[!duplicated(d$date), ]
  n_obs <- nrow(d)
  if (n_obs < min_n)
    stop("fewer than `min_n` usable observations", call. = FALSE)
  if (any(d$q <= 0))
    stop("discharge must be strictly positive for a log-linear recession fit",
         call. = FALSE)

  falling <- c(FALSE, diff(d$q) < 0)
  grp     <- cumsum(!falling)                 # a new group at every rise/tie
  idx     <- split(seq_len(n_obs), grp)

  rows <- lapply(idx, function(ix) {
    ix <- ix[falling[ix]]                     # the falling members only
    if (!length(ix)) return(NULL)
    ix <- c(min(ix) - 1L, ix)                 # prepend the peak
    span <- as.numeric(d$date[max(ix)] - d$date[min(ix)])
    drop <- 1 - d$q[max(ix)] / d$q[min(ix)]
    if (length(ix) < min_n || span < min_span || drop < min_drop) return(NULL)
    data.frame(start = d$date[min(ix)], end = d$date[max(ix)],
               n = length(ix), span_days = span,
               q_start = d$q[min(ix)], q_end = d$q[max(ix)],
               drop_frac = drop)
  })
  out <- do.call(rbind, rows[!vapply(rows, is.null, logical(1))])
  if (is.null(out)) {
    out <- data.frame(segment = integer(0), start = as.Date(character(0)),
                      end = as.Date(character(0)), n = integer(0),
                      span_days = numeric(0), q_start = numeric(0),
                      q_end = numeric(0), drop_frac = numeric(0))
    attr(out, "coverage") <- 0
    return(out)
  }
  out <- out[order(out$start), ]
  out <- cbind(segment = seq_len(nrow(out)), out)
  rownames(out) <- NULL
  attr(out, "coverage") <- sum(out$n) / n_obs
  attr(out, "n_obs")    <- n_obs
  out
}


#' Fit exponential recession constants to a falaj discharge record
#'
#' Parks and Smith (1983) show that falaj flow in wadi gravels recedes
#' exponentially, \eqn{Q(t) = Q_0 \exp(-t/\kappa)}, and that the recession
#' constant \eqn{\kappa} is set by aquifer geometry and properties rather
#' than by the gradient of the falaj itself.  This function fits
#' \eqn{\log Q} linearly against elapsed days within each recession limb and
#' returns \eqn{\kappa} for each.
#'
#' Only limbs with a negative fitted slope are retained; a non-negative slope
#' means the limb was not in fact a recession once the peak is included.
#'
#' @param x A data frame of discharge observations, passed to
#'   \code{\link{recession_segments}}, or a data frame already returned by it
#'   together with the original record via \code{record}.
#' @param q,date,min_n,min_span,min_drop Passed to
#'   \code{\link{recession_segments}}.
#' @param min_r2 Minimum \eqn{R^2} for a limb to count as well resolved.
#'   Default 0.9. Limbs below it are returned but flagged \code{FALSE} in
#'   \code{resolved}, and excluded from the \code{resolved} summary.
#'
#' @return An object of class \code{falaj_recession}: a list with
#'   \code{segments} (a data frame with the columns of
#'   \code{\link{recession_segments}} plus \code{kappa_days},
#'   \code{half_life_days}, \code{r2} and \code{resolved}),
#'   \code{summary} (median and quartiles of \eqn{\kappa}, over all limbs and
#'   over resolved limbs only) and \code{coverage}.
#'
#' @section Interpreting kappa on an irregular record:
#' Three things inflate the apparent \eqn{\kappa} on a monthly gauging record
#' and none of them can be corrected for from the discharge alone.  Recharge
#' arriving during a nominal recession opposes the fall.  A limb truncated by
#' the next recharge event is fitted over its flattest part.  And a falaj fed
#' by continuous mountain-front baseflow never reaches the pure drainage
#' regime the model describes.  All three bias \eqn{\kappa} upward, so an
#' estimate of aquifer storage derived from it via
#' \code{\link{aquifer_from_recession}} is an upper bound.  Report the
#' distribution of \eqn{\kappa}, not a single value.
#'
#' @references Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow
#'   of aflaj in Oman: a modelling study. \emph{Journal of Hydrology} 65,
#'   293-312.
#'
#' @examples
#' r <- recession_constant(daris_q, min_n = 4)
#' r
#' head(r$segments)
#'
#' @export
recession_constant <- function(x, q = "q_ls", date = "date", min_n = 3,
                               min_span = 0, min_drop = 0, min_r2 = 0.9) {
  seg <- recession_segments(x, q = q, date = date, min_n = min_n,
                            min_span = min_span, min_drop = min_drop)
  cov <- attr(seg, "coverage")
  d <- x[!is.na(x[[q]]) & !is.na(x[[date]]), c(date, q)]
  names(d) <- c("date", "q")
  d <- d[order(d$date), ]; d <- d[!duplicated(d$date), ]

  fits <- lapply(seq_len(nrow(seg)), function(i) {
    ix <- which(d$date >= seg$start[i] & d$date <= seg$end[i])
    tt <- as.numeric(d$date[ix] - d$date[ix][1])
    fm <- stats::lm(log(d$q[ix]) ~ tt)
    b  <- unname(stats::coef(fm)[2])
    if (!is.finite(b) || b >= 0) return(NULL)
    data.frame(segment = seg$segment[i], kappa_days = -1 / b,
               half_life_days = log(2) * (-1 / b),
               r2 = summary(fm)$r.squared)
  })
  fits <- do.call(rbind, fits[!vapply(fits, is.null, logical(1))])
  seg  <- merge(seg, fits, by = "segment")
  seg$resolved <- seg$r2 >= min_r2 & seg$n >= 4

  qs <- function(v) if (!length(v)) rep(NA_real_, 5L) else
    unname(stats::quantile(v, c(0, .25, .5, .75, 1), na.rm = TRUE))
  smry <- data.frame(
    set  = c("all", "resolved"),
    n    = c(nrow(seg), sum(seg$resolved)),
    rbind(qs(seg$kappa_days), qs(seg$kappa_days[seg$resolved])))
  names(smry)[3:7] <- c("min", "q25", "median", "q75", "max")

  structure(list(segments = seg, summary = smry, coverage = cov,
                 min_r2 = min_r2),
            class = "falaj_recession")
}

#' @export
print.falaj_recession <- function(x, ...) {
  cat("Falaj recession analysis (Parks & Smith 1983)\n")
  cat(sprintf("  %d recession limbs, covering %.0f%% of the gauging record\n",
              nrow(x$segments), 100 * x$coverage))
  cat(sprintf("  median limb: %d gaugings over %.0f days\n",
              stats::median(x$segments$n),
              stats::median(x$segments$span_days)))
  cat("\nRecession constant kappa (days):\n")
  print(format(x$summary, digits = 4), row.names = FALSE)
  cat(sprintf("\n  'resolved' = R-squared >= %.2f and at least 4 gaugings\n",
              x$min_r2))
  cat("  kappa is an UPPER bound: recharge during a limb flattens the fall.\n")
  invisible(x)
}

#' @export
plot.falaj_recession <- function(x, resolved_only = FALSE, ...) {
  s <- x$segments
  if (resolved_only) s <- s[s$resolved, ]
  if (!nrow(s)) stop("no limbs to plot", call. = FALSE)
  graphics::plot(s$span_days, s$kappa_days, log = "y",
                 xlab = "Limb length (days)",
                 ylab = expression(kappa ~ (days)),
                 pch = ifelse(s$resolved, 19, 1),
                 col = ifelse(s$resolved, "black", "grey60"), ...)
  graphics::abline(h = stats::median(s$kappa_days), lty = 2, col = "grey40")
  graphics::legend("topleft", bty = "n", pch = c(19, 1, NA), lty = c(NA, NA, 2),
                   col = c("black", "grey60", "grey40"),
                   legend = c("resolved", "poorly resolved", "median"))
  invisible(x)
}


#' Aquifer storage and transmissivity from a falaj recession constant
#'
#' Inverts the Parks and Smith (1983) relation
#' \deqn{\kappa = 4 R^2 S / (\pi^2 T)}
#' where \eqn{R} is the distance from the falaj centreline to the edge of the
#' wadi aquifer, \eqn{S} the storage coefficient and \eqn{T} the
#' transmissivity.  Supply \eqn{\kappa}, \eqn{R} and one of \eqn{S} or
#' \eqn{T}, and the other is returned; supply neither and the ratio
#' \eqn{S/T} is returned.
#'
#' This is the practical value of the method: it converts a discharge record,
#' which the ministries hold for nearly every falaj, into the aquifer
#' properties that would otherwise need a pumping test.  Parks and Smith note
#' that pumping tests in wadi gravels present special difficulties, which is
#' part of why so few exist.
#'
#' \eqn{R} is normally the least well known of the inputs, so it is vectorised
#' and intended to be swept across a plausible range rather than fixed.
#'
#' @param kappa Recession constant in days, e.g. the median from
#'   \code{\link{recession_constant}}.
#' @param half_width Distance from the falaj to the wadi aquifer edge, in
#'   metres. May be a vector.
#' @param storage Storage coefficient (dimensionless), if known.
#' @param transmissivity Transmissivity in m^2/day, if known.
#'
#' @return A data frame with \code{half_width}, \code{kappa_days},
#'   \code{s_over_t} (per m^2/day) and whichever of \code{storage} or
#'   \code{transmissivity} was solved for. Values of \code{storage} above
#'   0.35 are returned but warned about: they exceed the porosity of any
#'   plausible alluvium, and indicate that \code{kappa}, \code{half_width} or
#'   \code{transmissivity} is wrong.
#'
#' @references Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow
#'   of aflaj in Oman: a modelling study. \emph{Journal of Hydrology} 65,
#'   293-312, equation 6.
#'
#' @examples
#' # falaj Daris: observed kappa against the 1992 pumping-test transmissivity
#' aquifer_from_recession(kappa = 243, half_width = c(500, 1000, 1500, 2000),
#'                        transmissivity = 400)
#'
#' @export
aquifer_from_recession <- function(kappa, half_width, storage = NULL,
                                   transmissivity = NULL) {
  if (!is.null(storage) && !is.null(transmissivity))
    stop("supply at most one of `storage` and `transmissivity`", call. = FALSE)
  if (any(kappa <= 0) || any(half_width <= 0))
    stop("`kappa` and `half_width` must be positive", call. = FALSE)

  s_over_t <- kappa * pi^2 / (4 * half_width^2)
  out <- data.frame(half_width = half_width, kappa_days = kappa,
                    s_over_t = s_over_t)
  if (!is.null(transmissivity)) {
    out$transmissivity <- transmissivity
    out$storage <- s_over_t * transmissivity
    if (any(out$storage > 0.35))
      warning("storage above 0.35 exceeds plausible alluvial porosity: ",
              "check kappa, half_width or transmissivity", call. = FALSE)
  } else if (!is.null(storage)) {
    out$storage <- storage
    out$transmissivity <- storage / s_over_t
  }
  out
}


#' Contributing length of a falaj from its peak discharge
#'
#' The Parks and Smith (1983) solution gives the falaj discharge at the start
#' of a recession as \eqn{Q_0 = a \pi T L^2 / (2R)}, where \eqn{L} is the
#' contributing (active) length - the part of the tunnel actually draining
#' the aquifer, as opposed to the conveyance section carrying water to the
#' village.  Rearranged, \deqn{L = \sqrt{2 R Q_0 / (a \pi T)}.}
#'
#' The extent of the active length of aflaj has been uncertain since
#' Beaumont's work in the 1960s, and it cannot be measured directly without
#' entering the tunnel.  Parks and Smith show it can be inferred instead.
#' Note their finding that the active length is not fixed: it contracts as the
#' water table falls between recharge events, so \eqn{L} estimated from a
#' post-recharge peak is the wet-season maximum.
#'
#' @param q0 Discharge at the start of the recession, in cubic metres per day.
#'   Use \code{q_ls * 86.4} to convert from litres per second.
#' @param half_width Distance from the falaj to the wadi aquifer edge (m).
#' @param transmissivity Transmissivity in m^2/day.
#' @param wt_slope Slope of the initial water table along the falaj
#'   (dimensionless). Aflaj gradients in Oman are typically steeper than
#'   1:100, and the water-table slope is normally of the same order.
#'
#' @return A numeric vector of contributing lengths in metres.
#'
#' @references Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow
#'   of aflaj in Oman: a modelling study. \emph{Journal of Hydrology} 65,
#'   293-312, equation 6.
#'
#' @examples
#' # a 300 L/s peak, 1 km to the wadi edge, T = 400 m^2/day, 1:100 water table
#' contributing_length(q0 = 300 * 86.4, half_width = 1000,
#'                     transmissivity = 400, wt_slope = 0.01)
#'
#' @export
contributing_length <- function(q0, half_width, transmissivity, wt_slope) {
  if (any(q0 <= 0) || any(half_width <= 0) || any(transmissivity <= 0) ||
      any(wt_slope <= 0))
    stop("all arguments must be positive", call. = FALSE)
  sqrt(2 * half_width * q0 / (wt_slope * pi * transmissivity))
}
