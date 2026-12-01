# Detecting wadi flow from satellite soil moisture ----------------------------

#' Detect flood occurrence in a wadi from satellite soil moisture
#'
#' Satellite soil moisture is observed every few days, while a wadi flows on a
#' handful of days a year. This function pairs the two: it forms the interval
#' between each pair of consecutive soil-moisture observations, asks whether a
#' flow event occurred inside it, and reports how well the soil-moisture value
#' separates the intervals that contained one from those that did not.
#'
#' The motivation is that most wadis in arid countries are ungauged, while
#' satellite soil moisture is global and free. Where the method works, a flow
#' record can be reconstructed for a wadi that has never been instrumented.
#'
#' Note what this is not. It does not estimate rainfall from soil moisture
#' after Brocca et al. (2013); that inversion assumes all precipitation
#' infiltrates, which fails in a catchment whose recharge mechanism is runoff.
#' Classification survives that assumption because a flow event moves a large
#' volume of water through the system however it partitions.
#'
#' @param sm A data frame of soil-moisture observations, with a date column and
#'   a value column. Irregular sampling is expected.
#' @param events A data frame giving a daily event series - wadi discharge,
#'   flood volume, or any quantity whose positive values mark an event.
#' @param sm_col,event_col Column names holding the soil-moisture value and the
#'   event magnitude. Defaults \code{"ssm"} and \code{"flood_m3d"}.
#' @param date_col Name of the date column in both frames. Default
#'   \code{"date"}.
#' @param threshold Event magnitude above which an interval counts as having
#'   contained an event. Default 0, i.e. any flow.
#' @param max_gap Longest interval, in days, to retain. Intervals longer than
#'   this are dropped as unrepresentative of the sensor's revisit. Default 7.
#' @param sm_threshold Soil-moisture value at which to report a contingency
#'   table. If \code{NULL} (default) the value maximising the Peirce skill
#'   score is chosen and reported.
#'
#' @return An object of class \code{falaj_sm_flood}: a list with
#'   \code{intervals} (one row per interval, with the soil-moisture value, the
#'   event total, and the label), \code{auc} (the area under the ROC curve,
#'   with its Mann-Whitney p-value), \code{contingency} (hits, misses, false
#'   alarms, correct negatives, POD, FAR, CSI and the Peirce skill score at the
#'   chosen threshold) and \code{threshold}.
#'
#' @section Interpretation:
#' The false-alarm ratio is high for any rare-event detector and should not be
#' read as failure on its own: with a 4 per cent base rate most positives are
#' false by construction. Some apparent false alarms are also real wetting
#' events that produced no gauged flow, so the figure is an upper bound.
#' Judge the detector on the area under the curve and the Peirce skill score,
#' and always report the base rate alongside them.
#'
#' @references Brocca, L., Moramarco, T., Melone, F. and Wagner, W. (2013) A
#'   new method for rainfall estimation through soil moisture observations.
#'   \emph{Water Resources Research} 49, 853-858.
#'
#' @examples
#' set.seed(1)
#' dates <- seq(as.Date("2016-01-01"), by = 3, length.out = 300)
#' wet   <- sample(seq_along(dates), 15)
#' sm    <- data.frame(date = dates, ssm = 2.2 + stats::rnorm(300, 0, 0.1))
#' sm$ssm[wet] <- sm$ssm[wet] + 2
#' ev    <- data.frame(date = seq(min(dates), max(dates), by = "day"))
#' ev$flood_m3d <- 0
#' ev$flood_m3d[ev$date %in% dates[wet]] <- 5000
#' detect_flow_from_sm(sm, ev)
#'
#' @export
detect_flow_from_sm <- function(sm, events, sm_col = "ssm",
                                event_col = "flood_m3d", date_col = "date",
                                threshold = 0, max_gap = 7,
                                sm_threshold = NULL) {
  for (nm in c(date_col, sm_col))
    if (!nm %in% names(sm)) stop("column '", nm, "' not found in `sm`", call. = FALSE)
  for (nm in c(date_col, event_col))
    if (!nm %in% names(events)) stop("column '", nm, "' not found in `events`", call. = FALSE)
  if (!inherits(sm[[date_col]], "Date") || !inherits(events[[date_col]], "Date"))
    stop("both `", date_col, "` columns must be of class Date", call. = FALSE)

  s <- sm[!is.na(sm[[sm_col]]), c(date_col, sm_col)]
  names(s) <- c("date", "sm")
  s <- s[order(s$date), ]; s <- s[!duplicated(s$date), ]
  if (nrow(s) < 3L) stop("fewer than three soil-moisture observations", call. = FALSE)

  e <- events[!is.na(events[[event_col]]), c(date_col, event_col)]
  names(e) <- c("date", "value")
  ev <- stats::setNames(e$value, as.character(e$date))

  prev <- c(as.Date(NA), s$date[-nrow(s)])
  gap  <- as.numeric(s$date - prev)
  tot  <- vapply(seq_len(nrow(s)), function(i) {
    if (is.na(prev[i])) return(NA_real_)
    d <- as.character(seq(prev[i] + 1, s$date[i], by = "day"))
    v <- ev[d]
    if (all(is.na(v))) NA_real_ else sum(v, na.rm = TRUE)
  }, numeric(1))

  iv <- data.frame(start = prev, end = s$date, gap_days = gap,
                   sm = s$sm, event_total = tot)
  iv <- iv[!is.na(iv$event_total) & !is.na(iv$gap_days) & iv$gap_days <= max_gap, ]
  iv$event <- iv$event_total > threshold
  rownames(iv) <- NULL
  if (sum(iv$event) < 3L || sum(!iv$event) < 3L)
    stop("need at least three intervals with and three without an event",
         call. = FALSE)

  pos <- iv$sm[iv$event]; neg <- iv$sm[!iv$event]
  w   <- suppressWarnings(stats::wilcox.test(pos, neg, alternative = "greater"))
  a   <- unname(w$statistic) / (length(pos) * length(neg))

  cand <- if (is.null(sm_threshold)) sort(unique(iv$sm)) else sm_threshold
  cm <- lapply(cand, function(th) {
    p <- iv$sm >= th
    hit <- sum(p & iv$event); miss <- sum(!p & iv$event)
    fa  <- sum(p & !iv$event); cn <- sum(!p & !iv$event)
    pod  <- if (hit + miss) hit/(hit + miss) else NA_real_
    pofd <- if (fa + cn)   fa/(fa + cn)     else NA_real_
    data.frame(threshold = th, hit = hit, miss = miss, false_alarm = fa,
               correct_neg = cn, POD = pod,
               FAR = if (hit + fa) fa/(hit + fa) else NA_real_,
               CSI = if (hit + miss + fa) hit/(hit + miss + fa) else NA_real_,
               PSS = pod - pofd)
  })
  cm <- do.call(rbind, cm)
  best <- cm[which.max(cm$PSS), ]

  structure(list(intervals = iv, auc = a, auc_p = unname(w$p.value),
                 contingency = best, threshold = best$threshold,
                 base_rate = mean(iv$event)),
            class = "falaj_sm_flood")
}

#' @export
print.falaj_sm_flood <- function(x, ...) {
  cat("Flow detection from satellite soil moisture\n")
  cat(sprintf("  %d intervals, %d with an event (base rate %.1f%%)\n",
              nrow(x$intervals), sum(x$intervals$event), 100 * x$base_rate))
  cat(sprintf("  median soil moisture: %.3f with an event, %.3f without\n",
              stats::median(x$intervals$sm[x$intervals$event]),
              stats::median(x$intervals$sm[!x$intervals$event])))
  cat(sprintf("  AUC = %.3f  (p = %.3g)\n", x$auc, x$auc_p))
  cat(sprintf("\n  at a threshold of %.3f:\n", x$threshold))
  cat(sprintf("    hits %d, misses %d, false alarms %d, correct negatives %d\n",
              x$contingency$hit, x$contingency$miss,
              x$contingency$false_alarm, x$contingency$correct_neg))
  cat(sprintf("    POD %.2f   FAR %.2f   CSI %.2f   Peirce skill %.2f\n",
              x$contingency$POD, x$contingency$FAR,
              x$contingency$CSI, x$contingency$PSS))
  cat("  FAR is an upper bound: some false alarms are real wetting events.\n")
  invisible(x)
}
