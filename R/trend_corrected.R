# ----------------------------------------------------------------
# Trend inference that survives serial correlation
#
# A falaj drains an aquifer slowly, so this month's discharge is largely last
# month's discharge continuing. The ordinary Mann-Kendall test assumes each
# observation is independent evidence, and when they are not its variance is
# too small, its z too large and its p-value too impressive.
#
# On the 446 falaj Daris gaugings the lag-1 autocorrelation of the detrended
# ranks is 0.76 and the variance is understated by a factor of 5.7. Correcting
# it moves the declining trend from p = 2.8e-04 to p = 0.13, which is the
# difference between a published finding and no finding at all.
#
# A monotonic test also cannot tell a slow slide from a single sudden drop.
# Both make it significant, and they mean entirely different things for
# management. changepoint_test() asks that question directly.
# ----------------------------------------------------------------

#' Theil-Sen slope against observation index
#'
#' Median of all pairwise slopes, computed against position in the series
#' rather than against date. For a record gauged at near-regular intervals -
#' falaj Daris is gauged every 30 days, interquartile range 27 to 34 - the two
#' are equivalent up to a constant, and the index form is what the block
#' bootstrap and the Hamed-Rao correction both need.
#'
#' @param y Numeric vector, in series order.
#' @return The slope per observation.
#' @seealso [block_bootstrap_slope()], [falaj_trend()]
#' @export
#' @examples
#' sen_slope_index(c(1, 3, 2, 5, 4, 7))
sen_slope_index <- function(y) {
  y <- as.numeric(y)
  ok <- !is.na(y); y <- y[ok]
  n <- length(y)
  if (n < 3L) stop("Need at least 3 observations.", call. = FALSE)
  i <- seq_len(n)
  dy <- outer(y, y, "-"); dx <- outer(i, i, "-")
  stats::median(dy[dx > 0] / dx[dx > 0])
}

#' Mann-Kendall test corrected for serial correlation
#'
#' The variance correction of Hamed & Rao (1998). The series is detrended with
#' its Theil-Sen slope and ranked, the autocorrelation of those ranks is
#' computed at every lag, lags that are not significant at 5% are set to zero,
#' and the Mann-Kendall variance is inflated by
#' `1 + 2/(n(n-1)(n-2)) * sum((n-k)(n-k-1)(n-k-2) rho_k)`.
#'
#' Lags are **observation-index** lags. For an irregular record that is an
#' approximation, and a poor one if the gauging interval varies widely; check
#' `diff(dates)` before trusting it. For a near-monthly record such as falaj
#' Daris it is sound.
#'
#' @param x Numeric vector, in series order.
#'
#' @section Behaviour on independent data:
#' The correction is unbiased but noisy. On 400 independent normal
#' observations the factor is centred on one (median 0.96 over 40 seeds) but
#' ranges from about 0.45 to 1.63, because at a 5% threshold roughly one lag in
#' twenty is retained by chance. Do not read a factor near one as proof of
#' independence, or a single run's 1.3 as evidence of persistence.
#'
#' The factor is a sum of signed terms and can fall at or below zero when the
#' retained autocorrelations are mostly negative. That is not a usable
#' variance, so `z_corrected` and `p_corrected` are returned as `NA` with a
#' warning rather than clamped to something that looks like an answer.
#'
#' @return A one-row data frame: `n`, `lag1`, `n_signif_lags`,
#'   `variance_inflation`, `z_naive`, `p_naive`, `z_corrected`, `p_corrected`.
#' @references Hamed, K.H. & Rao, A.R. (1998) A modified Mann-Kendall trend
#'   test for autocorrelated data. Journal of Hydrology 204, 182-196.
#' @seealso [falaj_trend()], [block_bootstrap_slope()], [changepoint_test()]
#' @export
#' @examples
#' sim <- simulate_qanat(seed = 1)
#' mk_hamed_rao(sim$discharge$q_ls)
mk_hamed_rao <- function(x) {
  x <- as.numeric(x); x <- x[!is.na(x)]
  n <- length(x)
  if (n < 10L) stop("Need at least 10 observations.", call. = FALSE)
  S <- 0
  for (i in seq_len(n - 1L)) S <- S + sum(sign(x[(i + 1L):n] - x[i]))
  tt <- as.numeric(table(x))
  V0 <- (n * (n - 1) * (2 * n + 5) - sum(tt * (tt - 1) * (2 * tt + 5))) / 18

  res <- x - sen_slope_index(x) * seq_len(n)
  rk  <- rank(res)
  ac  <- stats::acf(rk, lag.max = n - 1L, plot = FALSE)$acf[-1]
  keep <- numeric(length(ac))
  for (k in seq_along(ac)) {
    lo <- (-1 - 1.96 * sqrt(n - k - 1)) / (n - k)
    hi <- (-1 + 1.96 * sqrt(n - k - 1)) / (n - k)
    if (!is.na(ac[k]) && (ac[k] < lo || ac[k] > hi)) keep[k] <- ac[k]
  }
  ks <- seq_along(keep)
  cf <- 1 + (2 / (n * (n - 1) * (n - 2))) *
    sum((n - ks) * (n - ks - 1) * (n - ks - 2) * keep)
  z0 <- (S - sign(S)) / sqrt(V0)
  # The correction factor is a sum of signed terms and can come out at or
  # below zero when the retained autocorrelations are predominantly negative.
  # A variance of zero is not a result; it would send z to infinity and
  # manufacture significance. Report it as undefined instead.
  if (!is.finite(cf) || cf <= 0) {
    warning("The Hamed-Rao variance factor came out at ", signif(cf, 3),
            ", which is not a usable variance. The corrected statistic is ",
            "reported as NA; inspect the autocorrelation of the detrended ",
            "ranks before drawing any conclusion.", call. = FALSE)
    zc <- NA_real_
  } else {
    zc <- (S - sign(S)) / sqrt(V0 * cf)
  }
  data.frame(n = n, lag1 = ac[1], n_signif_lags = sum(keep != 0),
             variance_inflation = cf,
             z_naive = z0, p_naive = 2 * (1 - stats::pnorm(abs(z0))),
             z_corrected = zc, p_corrected = 2 * (1 - stats::pnorm(abs(zc))))
}

#' Moving-block bootstrap interval for a Theil-Sen slope
#'
#' A confidence interval for the slope that does not assume independent
#' observations. Blocks of the **detrended residuals** are resampled, the
#' fitted trend is added back, the slope is re-estimated, and a basic
#' (reverse-percentile) interval is taken.
#'
#' @section A trap worth naming:
#' Block-resampling the **series itself** - `boot::tsboot(y, slope_fn)` - is
#' the obvious thing to do and it is wrong. Blocks come back in random order,
#' which destroys the trend, so the quantiles describe the slope under the null
#' of no trend. They form a permutation-style null distribution, not a
#' confidence interval, and reporting them as one understates the estimate's
#' uncertainty in one direction and invents it in the other. Set
#' `null = TRUE` if the null distribution is what you want; the default is the
#' interval.
#'
#' @param x Numeric vector, in series order.
#' @param block Block length in observations. One year of the sampling
#'   interval is a reasonable default; for a monthly record that is 12.
#' @param R Bootstrap replicates.
#' @param conf Confidence level.
#' @param null Return the null distribution of the slope instead of a
#'   confidence interval.
#' @param seed Optional integer for reproducibility.
#'
#' @return A one-row data frame: `slope`, `lcl`, `ucl`, `block`, `R`, `conf`,
#'   `type`.
#' @references Kunsch, H.R. (1989) The jackknife and the bootstrap for general
#'   stationary observations. Annals of Statistics 17, 1217-1241.
#' @seealso [mk_hamed_rao()], [sen_slope_index()]
#' @export
#' @examples
#' sim <- simulate_qanat(seed = 1)
#' block_bootstrap_slope(sim$discharge$q_ls, block = 12, R = 200, seed = 1)
block_bootstrap_slope <- function(x, block = 12, R = 1000, conf = 0.95,
                                  null = FALSE, seed = NULL) {
  if (!requireNamespace("boot", quietly = TRUE)) {
    stop("Package 'boot' is needed for block_bootstrap_slope().", call. = FALSE)
  }
  x <- as.numeric(x); x <- x[!is.na(x)]
  n <- length(x)
  if (n < 3L * block) {
    stop("Series is shorter than three blocks; shorten `block`.", call. = FALSE)
  }
  if (!is.null(seed)) set.seed(seed)
  i <- seq_len(n)
  b <- sen_slope_index(x)
  a <- (1 - conf) / 2
  if (null) {
    tb <- boot::tsboot(x, sen_slope_index, R = R, l = block, sim = "fixed")
    q <- stats::quantile(tb$t, c(a, 1 - a), na.rm = TRUE)
    return(data.frame(slope = b, lcl = q[[1]], ucl = q[[2]], block = block,
                      R = R, conf = conf, type = "null distribution",
                      row.names = NULL))
  }
  res <- x - b * i
  tb <- boot::tsboot(res, function(r) sen_slope_index(b * i + r),
                     R = R, l = block, sim = "fixed")
  q <- stats::quantile(tb$t, c(a, 1 - a), na.rm = TRUE)
  data.frame(slope = b, lcl = 2 * b - q[[2]], ucl = 2 * b - q[[1]],
             block = block, R = R, conf = conf,
             type = "confidence interval", row.names = NULL)
}

#' Is the change a step or a trend?
#'
#' Pettitt's (1979) rank test for a single change in the median, followed by
#' the median and the Mann-Kendall trend on each side of the changepoint it
#' finds. A monotonic trend test cannot distinguish a gradual decline from one
#' sudden drop; this asks directly.
#'
#' The distinction is the whole question for a falaj. A gradual decline
#' extrapolates and supports a death-time estimate. A step does not: it says
#' something happened in a particular year, and the useful question becomes
#' what. On falaj Daris the answer is a step - a 38% drop in September 1999
#' with discharge rising on both sides of it.
#'
#' Pettitt's test assumes independent observations, so its p-value is
#' optimistic in the same way the uncorrected Mann-Kendall is. Read a marginal
#' result with suspicion; a very small one will survive.
#'
#' @param x Numeric vector, in series order.
#' @param dates Optional dates, same length as `x`, to report the changepoint
#'   as a date rather than a position.
#' @param min_segment Minimum observations each side for the segment trends to
#'   be reported.
#'
#' @return A one-row data frame: `n`, `pettitt_k`, `p_value`, `index`,
#'   `changepoint`, `median_before`, `median_after`, `pct_change`,
#'   `mk_z_before`, `mk_p_before`, `mk_z_after`, `mk_p_after`.
#' @references Pettitt, A.N. (1979) A non-parametric approach to the
#'   change-point problem. Applied Statistics 28, 126-135.
#' @seealso [mk_hamed_rao()], [death_time()]
#' @export
#' @examples
#' # a series that steps down rather than sliding
#' set.seed(1)
#' y <- c(rnorm(60, 100, 8), rnorm(60, 62, 8))
#' changepoint_test(y)
changepoint_test <- function(x, dates = NULL, min_segment = 10L) {
  if (!requireNamespace("trend", quietly = TRUE)) {
    stop("Package 'trend' is needed for changepoint_test().", call. = FALSE)
  }
  x <- as.numeric(x)
  if (!is.null(dates)) {
    if (length(dates) != length(x)) {
      stop("`dates` must be the same length as `x`.", call. = FALSE)
    }
    ok <- !is.na(x); x <- x[ok]; dates <- dates[ok]
  } else {
    x <- x[!is.na(x)]
  }
  n <- length(x)
  if (n < 2L * min_segment) {
    stop("Series is too short for two segments of ", min_segment, ".",
         call. = FALSE)
  }
  p  <- trend::pettitt.test(x)
  cp <- as.integer(p$estimate[1])
  b4 <- x[seq_len(cp)]; af <- x[(cp + 1L):n]
  seg <- function(v) {
    if (length(v) < min_segment) return(c(NA_real_, NA_real_))
    m <- trend::mk.test(v)
    c(as.numeric(m$statistic), m$p.value)
  }
  s1 <- seg(b4); s2 <- seg(af)
  data.frame(
    n = n, pettitt_k = as.numeric(p$statistic), p_value = p$p.value,
    index = cp,
    changepoint = if (is.null(dates)) NA else dates[cp],
    median_before = stats::median(b4), median_after = stats::median(af),
    pct_change = 100 * (stats::median(af) / stats::median(b4) - 1),
    mk_z_before = s1[1], mk_p_before = s1[2],
    mk_z_after  = s2[1], mk_p_after  = s2[2],
    row.names = NULL)
}
