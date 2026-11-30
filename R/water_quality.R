# ----------------------------------------------------------------
# Water quality of falaj water
#
# Implemented from three sources, each cited on the function that uses it:
#   Al-Kalbani, M.S. et al. (2016) Water quality assessment of aflaj in the
#     mountains of Oman. Environment and Natural Resources Research 6(2),
#     98-115.  -- Tables 3 and 6, Appendices I-V.
#   Satyanarayana, S.V. et al. (2017) Water quality index and its variation
#     among aflaj water resources in Nizwa area. International Journal of
#     Current Research 9(12).  -- the weighted arithmetic drinking index.
#   Ghrefat, H. et al. (2011) Water quality mapping and assessment, and
#     weathering processes of selected aflaj in Oman. Environmental
#     Monitoring and Assessment 181, 509-524.  -- Piper and Gibbs.
#
# Two indices in this file run in opposite directions. `iwqi()` is built from
# suitability ratings where 3 is best, so a HIGH score is GOOD. `dwqi()` is
# built from concentrations divided by permissible limits, so a HIGH score is
# BAD. Both return a worded `class` column so the direction cannot be lost.
# ----------------------------------------------------------------

# Equivalent weight in mg per meq. Molar masses from IUPAC 2021.
.eq_weights <- c(
  ca = 40.078 / 2, mg = 24.305 / 2, na = 22.98977, k  = 39.0983,
  hco3 = 61.0168, co3 = 60.008 / 2, cl = 35.453, so4 = 96.06 / 2,
  no3 = 62.0049, f = 18.9984, po4 = 94.9714 / 3
)

#' Convert ion concentrations from mg/L to meq/L
#'
#' Every index in this file is defined on milliequivalents, and applying them
#' to milligrams is the usual way they go wrong: the nine indicators in
#' Al-Kalbani et al. (2016) Table 3 are all ratios of charge, not of mass.
#'
#' @param x Numeric vector of concentrations in mg/L.
#' @param ion Ion name, one of `"ca"`, `"mg"`, `"na"`, `"k"`, `"hco3"`,
#'   `"co3"`, `"cl"`, `"so4"`, `"no3"`, `"f"`, `"po4"`. Case-insensitive.
#'
#' @return Numeric vector in meq/L.
#' @export
#' @examples
#' as_meq(48.98, "ca")   # Al-Kalbani mean calcium
#' as_meq(19.68, "na")
as_meq <- function(x, ion) {
  ion <- tolower(ion)
  if (length(ion) != 1L) stop("`ion` must be a single name.", call. = FALSE)
  if (!ion %in% names(.eq_weights)) {
    stop("Unknown ion: ", ion, ". Known: ",
         paste(names(.eq_weights), collapse = ", "), call. = FALSE)
  }
  as.numeric(x) / .eq_weights[[ion]]
}

#' Equivalent weights used by `as_meq()`
#'
#' @return A named numeric vector of mg per meq.
#' @export
#' @examples
#' eq_weights()
eq_weights <- function() .eq_weights

.need <- function(x, cols, what) {
  miss <- setdiff(cols, names(x))
  if (length(miss)) {
    stop(what, " needs column(s): ", paste(miss, collapse = ", "),
         ". Supply them in meq/L (see as_meq()).", call. = FALSE)
  }
  invisible(TRUE)
}

#' Irrigation water quality indicators
#'
#' The nine ratio indicators of Al-Kalbani et al. (2016), Table 3. All inputs
#' are in **meq/L**; convert with [as_meq()] first.
#'
#' \describe{
#'   \item{`sar`}{Sodium adsorption ratio, Na / sqrt((Ca + Mg)/2) (Todd 2005)}
#'   \item{`na_pct`}{Percent sodium, (Na + K)/(Ca + Mg + Na + K) x 100 (Wilcox 1955)}
#'   \item{`rsc`}{Residual sodium carbonate, (HCO3 + CO3) - (Ca + Mg) (Richards 1954)}
#'   \item{`ssp`}{Soluble sodium percentage, Na / total cations x 100 (Todd 2005)}
#'   \item{`rsbc`}{Residual sodium bicarbonate, HCO3 - Ca (Richards 1954)}
#'   \item{`pi`}{Permeability index, (Na + sqrt(HCO3))/(Ca + Mg + Na) x 100 (Doneen 1964)}
#'   \item{`ps`}{Potential salinity, Cl + 0.5 SO4 (Richards 1954)}
#'   \item{`ki`}{Kelley's index, Na / (Ca + Mg) (Kelley 1951)}
#'   \item{`mh`}{Magnesium hazard, Mg / (Ca + Mg) x 100 (Szabolcs & Darab 1964)}
#' }
#'
#' `na_pct` and `ssp` differ only in whether potassium is counted with sodium.
#' In waters where potassium is small they are nearly equal; where it is not,
#' the difference is real and both are reported.
#'
#' @param x A data frame of ion concentrations in meq/L.
#' @param ca,mg,na,k,hco3,co3,cl,so4 Column names in `x`. `co3` may be absent,
#'   in which case carbonate is taken as zero, which is the usual case in
#'   circumneutral falaj water.
#'
#' @return `x` with nine indicator columns added.
#' @references Al-Kalbani et al. (2016), Table 3.
#' @seealso [richards_class()], [irrigation_class()], [as_meq()]
#' @export
#' @examples
#' # Al-Kalbani Table 4 mean chemistry, converted to meq/L
#' d <- data.frame(
#'   ca   = as_meq(48.98, "ca"),  mg  = as_meq(27.34, "mg"),
#'   na   = as_meq(19.68, "na"),  k   = as_meq(3.79,  "k"),
#'   hco3 = as_meq(240,   "hco3"), cl = as_meq(26.29, "cl"),
#'   so4  = as_meq(26.59, "so4")
#' )
#' irrigation_indices(d)
irrigation_indices <- function(x, ca = "ca", mg = "mg", na = "na", k = "k",
                               hco3 = "hco3", co3 = "co3", cl = "cl",
                               so4 = "so4") {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  .need(x, c(ca, mg, na, k, hco3, cl, so4), "irrigation_indices()")
  Ca <- as.numeric(x[[ca]]);  Mg <- as.numeric(x[[mg]])
  Na <- as.numeric(x[[na]]);  K  <- as.numeric(x[[k]])
  HCO3 <- as.numeric(x[[hco3]])
  CO3 <- if (co3 %in% names(x)) as.numeric(x[[co3]]) else rep(0, nrow(x))
  Cl <- as.numeric(x[[cl]]);  SO4 <- as.numeric(x[[so4]])

  cations <- Ca + Mg + Na + K
  x$sar    <- Na / sqrt((Ca + Mg) / 2)
  x$na_pct <- (Na + K) / cations * 100
  x$rsc    <- (HCO3 + CO3) - (Ca + Mg)
  x$ssp    <- Na / cations * 100
  x$rsbc   <- HCO3 - Ca
  x$pi     <- (Na + sqrt(HCO3)) / (Ca + Mg + Na) * 100
  x$ps     <- Cl + 0.5 * SO4
  x$ki     <- Na / (Ca + Mg)
  x$mh     <- Mg / (Ca + Mg) * 100
  x
}

#' Classify irrigation indicators into suitability classes
#'
#' Applies the class boundaries of Al-Kalbani et al. (2016), Table 6, to the
#' output of [irrigation_indices()].
#'
#' The permeability index row of that table is reproduced as published but is
#' internally inconsistent with the paper's own Table 5: it assigns all nine
#' aflaj to the 50-75 "suitable" band, while Table 5 reports a summer PI range
#' of 36.30 to 54.39, most of which falls below 50. Doneen's (1964) original
#' classes are >75 (class I), 25-75 (class II) and <25 (class III), which is
#' what is implemented here, with the published band retained in the
#' documentation rather than in the code.
#'
#' @param x Output of [irrigation_indices()], or any data frame carrying
#'   those columns.
#' @return `x` with a `_class` column added for each indicator classified.
#' @references Al-Kalbani et al. (2016), Table 6.
#' @export
#' @examples
#' d <- data.frame(na_pct = c(12, 35, 85), rsc = c(-1, 1.8, 3),
#'                 ssp = c(10, 30, 90), ki = c(0.2, 1.4, 0.5),
#'                 mh = c(42, 58, 30), pi = c(80, 60, 10))
#' irrigation_class(d)
irrigation_class <- function(x) {
  cut_lab <- function(v, breaks, labels) {
    if (is.null(v)) return(NULL)
    as.character(cut(v, breaks = breaks, labels = labels,
                     right = FALSE, include.lowest = TRUE))
  }
  if ("na_pct" %in% names(x))
    x$na_pct_class <- cut_lab(x$na_pct, c(-Inf, 20, 40, 60, 80, Inf),
      c("Excellent", "Good", "Permissible", "Doubtful", "Unsuitable"))
  if ("ssp" %in% names(x))
    x$ssp_class <- cut_lab(x$ssp, c(-Inf, 20, 40, 60, 80, Inf),
      c("Excellent", "Good", "Permissible", "Doubtful", "Unsuitable"))
  if ("rsc" %in% names(x))
    x$rsc_class <- cut_lab(x$rsc, c(-Inf, 1.25, 2.50, Inf),
      c("Good", "Doubtful", "Unsuitable"))
  if ("ki" %in% names(x))
    x$ki_class <- ifelse(is.na(x$ki), NA_character_,
                         ifelse(x$ki < 1, "Suitable", "Unsuitable"))
  if ("mh" %in% names(x))
    x$mh_class <- ifelse(is.na(x$mh), NA_character_,
                         ifelse(x$mh < 50, "Suitable", "Unsuitable"))
  if ("pi" %in% names(x))
    x$pi_class <- cut_lab(x$pi, c(-Inf, 25, 75, Inf),
      c("Class III", "Class II", "Class I"))
  x
}

#' Richards salinity and sodicity class
#'
#' The C1-C4 by S1-S4 classification of Richards (1954), with the suitability
#' labels of Al-Kalbani et al. (2016), Appendix V.
#'
#' The salinity axis needs only electrical conductivity, so it can be applied
#' to a record that carries EC alone -- which is the situation for falaj Daris,
#' where 291 conductivity measurements exist and no ion chemistry does. Pass
#' `sar = NA` and only the C class is returned.
#'
#' @param ec Electrical conductivity, microsiemens per cm.
#' @param sar Sodium adsorption ratio; `NA` returns the salinity class only.
#'
#' @return A data frame: `ec`, `sar`, `c_class`, `s_class`, `class`,
#'   `suitability`.
#' @references Richards (1954); Al-Kalbani et al. (2016), Appendix V.
#' @export
#' @examples
#' richards_class(c(250, 538, 896), c(1.2, 1.3, 4.7))
#' richards_class(c(200, 600, 1134), NA)   # EC-only record
richards_class <- function(ec, sar = NA_real_) {
  ec <- as.numeric(ec); sar <- as.numeric(sar)
  n <- max(length(ec), length(sar))
  ec <- rep_len(ec, n); sar <- rep_len(sar, n)
  cc <- cut(ec,  c(-Inf, 250, 750, 2250, Inf), labels = paste0("C", 1:4),
            right = TRUE)
  ss <- cut(sar, c(-Inf, 10, 18, 26, Inf),     labels = paste0("S", 1:4),
            right = TRUE)
  key <- c(
    "C1-S1" = "Excellent", "C1-S2" = "Good",      "C1-S3" = "Admissible", "C1-S4" = "Poor",
    "C2-S1" = "Good",      "C2-S2" = "Good",      "C2-S3" = "Marginal",   "C2-S4" = "Poor",
    "C3-S1" = "Admissible","C3-S2" = "Marginal",  "C3-S3" = "Marginal",   "C3-S4" = "Poor",
    "C4-S1" = "Poor",      "C4-S2" = "Poor",      "C4-S3" = "Very Poor",  "C4-S4" = "Very Poor")
  cls <- ifelse(is.na(ss), NA_character_, paste0(cc, "-", ss))
  data.frame(ec = ec, sar = sar,
             c_class = as.character(cc), s_class = as.character(ss),
             class = cls, suitability = unname(key[cls]),
             stringsAsFactors = FALSE)
}

#' Irrigation water quality index
#'
#' The five weighted hazard groups of Simsek & Gunduz (2007) as applied by
#' Al-Kalbani et al. (2016), Appendices I-IV:
#' `WQI = G1 + G2 + G3 + G4 + G5`, where each rating is 3 (least hazardous),
#' 2 or 1 (most hazardous) and the weights are 5, 4, 3, 2 and 1.
#'
#' **A high score is good.** The index runs from 15 (every rating 1) to 45
#' (every rating 3). Al-Kalbani's suitability bands are low below 22, medium
#' 22 to 37 and high above 37.
#'
#' Trace elements (G4) are averaged over however many of the seventeen
#' elements in Appendix III are supplied; if none are, G4 is omitted and the
#' returned `n_trace` is zero, which must be stated whenever the score is
#' quoted because the index is then out of 39 rather than 45.
#'
#' @param ec Electrical conductivity, microsiemens per cm.
#' @param sar Sodium adsorption ratio.
#' @param cl Chloride, mg/L.
#' @param b Boron, mg/L.
#' @param no3_n Nitrate nitrogen, mg/L.
#' @param hco3 Bicarbonate, mg/L.
#' @param ph pH.
#' @param trace Optional named list or data frame of trace elements in mg/L,
#'   names matching [iwqi_ratings] (for example `list(fe = 0.1, mn = 0.3)`).
#'
#' @return A one-row-per-sample data frame with `g1` to `g5`, `n_trace`,
#'   `iwqi` and `class`.
#' @references Simsek & Gunduz (2007); Al-Kalbani et al. (2016), Appendices I-IV.
#' @seealso [dwqi()] for the drinking-water index, which runs the other way.
#' @export
#' @examples
#' # Al-Kalbani Table 4 means
#' iwqi(ec = 564, sar = 1.3, cl = 26.29, b = 0.1,
#'      no3_n = 6.54 * 14 / 62, hco3 = 240, ph = 8.11)
iwqi <- function(ec, sar, cl, b, no3_n, hco3, ph, trace = NULL) {
  r3 <- function(v, lo, hi) ifelse(is.na(v), NA_real_,
          ifelse(v < lo, 3, ifelse(v <= hi, 2, 1)))
  n <- max(lengths(list(ec, sar, cl, b, no3_n, hco3, ph)))
  rec <- function(v) rep_len(as.numeric(v), n)
  ec <- rec(ec); sar <- rec(sar); cl <- rec(cl); b <- rec(b)
  no3_n <- rec(no3_n); hco3 <- rec(hco3); ph <- rec(ph)

  g1 <- 5 * r3(ec, 700, 3000)

  # Appendix II: the EC threshold for a given rating rises with SAR
  sar_band <- cut(sar, c(-Inf, 3, 6, 12, 20, Inf), labels = FALSE, right = FALSE)
  hi_cut <- c(700, 1200, 1900, 2900, 5000)[sar_band]
  lo_cut <- c(200,  300,  500, 1300, 2900)[sar_band]
  r2 <- ifelse(is.na(ec) | is.na(sar), NA_real_,
         ifelse(ec > hi_cut, 3, ifelse(ec >= lo_cut, 2, 1)))
  g2 <- 4 * r2

  g3 <- 3 / 3 * (r3(sar, 3.0, 9.0) + r3(b, 0.7, 3.0) + r3(cl, 140, 350))

  n_trace <- 0L; g4 <- rep(0, n)
  if (!is.null(trace)) {
    tr <- as.data.frame(trace)
    known <- intersect(tolower(names(tr)), iwqi_ratings$element)
    if (length(known)) {
      rt <- vapply(known, function(el) {
        row <- iwqi_ratings[iwqi_ratings$element == el, ]
        r3(rep_len(as.numeric(tr[[el]]), n), row$lower, row$upper)
      }, numeric(n))
      rt <- matrix(rt, nrow = n)
      n_trace <- length(known)
      g4 <- 2 / n_trace * rowSums(rt)
    }
  }

  r_ph <- ifelse(is.na(ph), NA_real_,
           ifelse(ph >= 7.0 & ph <= 8.0, 3,
            ifelse((ph >= 6.5 & ph < 7.0) | (ph > 8.0 & ph <= 8.5), 2, 1)))
  g5 <- 1 / 3 * (r3(no3_n, 5.0, 30.0) + r3(hco3, 90, 500) + r_ph)

  score <- g1 + g2 + g3 + g4 + g5
  data.frame(g1 = g1, g2 = g2, g3 = g3, g4 = g4, g5 = g5,
             n_trace = n_trace, iwqi = score,
             class = ifelse(is.na(score), NA_character_,
                      ifelse(score < 22, "Low suitability",
                       ifelse(score <= 37, "Medium suitability",
                              "High suitability"))),
             stringsAsFactors = FALSE)
}

#' Drinking water quality index
#'
#' The weighted arithmetic index of Satyanarayana et al. (2017):
#' `Qi = Ci / Si x 100`, `Wi = 1 / Si`, `WQI = sum(Qi Wi) / sum(Wi)`.
#'
#' **A high score is bad**, the opposite of [iwqi()]. A score of 100 means the
#' sample sits exactly at the permissible limit on every determinand.
#'
#' No default standard is supplied. Which limits apply is a regulatory
#' question, not a statistical one, and silently adopting one country's
#' guideline would be the wrong behaviour; pass the standard explicitly, for
#' example `wq_standards$omani_8_2006`.
#'
#' @param x A data frame of concentrations, one row per sample, column names
#'   matching `standards`.
#' @param standards Named numeric vector of permissible limits, in the same
#'   units and with the same names as the columns of `x`.
#'
#' @return A data frame with `n_used`, `wqi` and `class` per row. The class
#'   bands are those of Satyanarayana et al. (2017) Table 6: excellent below
#'   50, good to 100, poor to 200, very poor to 300, and unfit for human
#'   consumption above 300.
#' @references Satyanarayana et al. (2017).
#' @seealso [wq_standards], [iwqi()]
#' @export
#' @examples
#' # Reproduces the published index for the three Nizwa aflaj
#' cbind(wq_nizwa[, c("falaj", "sample")],
#'       dwqi(wq_nizwa, wq_standards$is_10500_desirable))
dwqi <- function(x, standards) {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  if (is.null(names(standards))) {
    stop("`standards` must be a named vector of permissible limits.",
         call. = FALSE)
  }
  use <- intersect(names(x), names(standards))
  use <- use[is.finite(standards[use]) & standards[use] > 0]
  if (!length(use)) {
    stop("No column of `x` matches a finite positive limit in `standards`.",
         call. = FALSE)
  }
  S <- standards[use]
  W <- 1 / S
  Q <- sweep(as.matrix(x[, use, drop = FALSE]), 2, S, "/") * 100
  score <- as.numeric((Q %*% W) / sum(W))
  data.frame(n_used = length(use), wqi = score,
             class = as.character(cut(score, c(-Inf, 50, 100, 200, 300, Inf),
               labels = c("Excellent", "Good quality", "Poor quality",
                          "Very poor quality", "Unfit for human consumption"),
               right = FALSE)),
             stringsAsFactors = FALSE)
}

#' Piper diagram coordinates and water type
#'
#' Ternary coordinates for the cation and anion triangles and the central
#' diamond of a Piper (1944) trilinear diagram, plus the water type implied by
#' the dominant ions. Returns coordinates rather than a plot, so the figure
#' can be drawn in whatever system the user prefers.
#'
#' A water type is named only when one cation and one anion each exceed 50% of
#' their total in meq; otherwise that facies is reported as `"mixed"`.
#'
#' @param x A data frame of ion concentrations in meq/L.
#' @param ca,mg,na,k,hco3,co3,cl,so4 Column names in `x`.
#'
#' @return A data frame with cation and anion percentages, triangle
#'   coordinates `cat_x`, `cat_y`, `an_x`, `an_y`, diamond coordinates
#'   `dia_x`, `dia_y`, and `water_type`.
#' @references Piper (1944); Ghrefat et al. (2011).
#' @export
#' @examples
#' d <- data.frame(ca = 2.44, mg = 2.25, na = 0.86, k = 0.10,
#'                 hco3 = 3.93, cl = 0.74, so4 = 0.55)
#' piper_data(d)
piper_data <- function(x, ca = "ca", mg = "mg", na = "na", k = "k",
                       hco3 = "hco3", co3 = "co3", cl = "cl", so4 = "so4") {
  .need(x, c(ca, mg, na, k, hco3, cl, so4), "piper_data()")
  Ca <- as.numeric(x[[ca]]); Mg <- as.numeric(x[[mg]])
  Na <- as.numeric(x[[na]]); K <- as.numeric(x[[k]])
  HCO3 <- as.numeric(x[[hco3]])
  CO3 <- if (co3 %in% names(x)) as.numeric(x[[co3]]) else rep(0, nrow(x))
  Cl <- as.numeric(x[[cl]]); SO4 <- as.numeric(x[[so4]])

  tc <- Ca + Mg + Na + K
  ta <- HCO3 + CO3 + Cl + SO4
  ca_p <- Ca / tc * 100; mg_p <- Mg / tc * 100; nak_p <- (Na + K) / tc * 100
  hc_p <- (HCO3 + CO3) / ta * 100; so4_p <- SO4 / ta * 100; cl_p <- Cl / ta * 100

  h <- sqrt(3) / 2
  cat_x <- (nak_p + 0.5 * mg_p) / 100; cat_y <- h * mg_p / 100
  an_x  <- (cl_p  + 0.5 * so4_p) / 100; an_y <- h * so4_p / 100

  dom <- function(p, labs) {
    i <- max.col(p, ties.method = "first")
    ifelse(p[cbind(seq_len(nrow(p)), i)] > 50, labs[i], "mixed")
  }
  cat_t <- dom(cbind(ca_p, mg_p, nak_p), c("Ca", "Mg", "Na-K"))
  an_t  <- dom(cbind(hc_p, so4_p, cl_p), c("HCO3", "SO4", "Cl"))

  data.frame(ca_pct = ca_p, mg_pct = mg_p, nak_pct = nak_p,
             hco3_pct = hc_p, so4_pct = so4_p, cl_pct = cl_p,
             cat_x = cat_x, cat_y = cat_y, an_x = an_x, an_y = an_y,
             dia_x = 0.5 * (cat_x + an_x + 1),
             dia_y = 0.5 * (cat_y + an_y) + h * 0.5,
             water_type = paste0(cat_t, "-", an_t),
             stringsAsFactors = FALSE)
}

#' Gibbs diagram ratios and dominance field
#'
#' The two weight ratios of Gibbs (1970) against total dissolved solids, which
#' separate waters dominated by atmospheric precipitation, by rock weathering,
#' and by evaporation and crystallisation.
#'
#' Concentrations here are in **mg/L**, not meq/L, following Gibbs's original
#' weight ratios and Ghrefat et al. (2011) who applied them to Omani aflaj.
#'
#' The field boundaries are approximate by construction -- Gibbs drew them by
#' eye on a global dataset. The rule used here follows the threshold Ghrefat
#' states explicitly: a ratio between 0.2 and 0.6 with TDS between 90 and
#' 450 mg/L is rock-weathering dominated. Treat the field as an indication,
#' not a measurement.
#'
#' @param x A data frame of concentrations in mg/L.
#' @param tds,na,ca,cl,hco3 Column names in `x`.
#'
#' @return A data frame with `tds`, `na_ratio`, `cl_ratio` and `field`.
#' @references Gibbs (1970); Ghrefat et al. (2011).
#' @export
#' @examples
#' gibbs_data(data.frame(tds = 345, na = 19.68, ca = 48.98,
#'                       cl = 26.29, hco3 = 240))
gibbs_data <- function(x, tds = "tds", na = "na", ca = "ca", cl = "cl",
                       hco3 = "hco3") {
  .need(x, c(tds, na, ca, cl, hco3), "gibbs_data()")
  TDS <- as.numeric(x[[tds]])
  nr <- as.numeric(x[[na]]) / (as.numeric(x[[na]]) + as.numeric(x[[ca]]))
  cr <- as.numeric(x[[cl]]) / (as.numeric(x[[cl]]) + as.numeric(x[[hco3]]))
  field <- ifelse(is.na(nr) | is.na(TDS), NA_character_,
            ifelse(nr >= 0.2 & nr <= 0.6 & TDS >= 90 & TDS <= 450,
                   "Rock weathering dominance",
             ifelse(nr > 0.6 & TDS > 450, "Evaporation dominance",
              ifelse(nr > 0.5 & TDS < 90, "Precipitation dominance",
                     "Outside the labelled fields"))))
  data.frame(tds = TDS, na_ratio = nr, cl_ratio = cr, field = field,
             stringsAsFactors = FALSE)
}
