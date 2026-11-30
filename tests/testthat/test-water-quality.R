# Every test here reproduces a number from the paper that defines the method.

test_that("as_meq converts by equivalent weight", {
  expect_equal(as_meq(48.98, "ca"), 48.98 / (40.078 / 2))
  expect_equal(as_meq(240, "hco3"), 240 / 61.0168)
  expect_equal(as_meq(c(0, 100), "na"), c(0, 100 / 22.98977))
  expect_error(as_meq(1, "unobtainium"), "Unknown ion")
})

test_that("dwqi reproduces Satyanarayana et al. (2017) Table 7", {
  r <- dwqi(wq_nizwa, wq_standards$is_10500_desirable)
  expect_equal(r$n_used[1], 7L)
  # Published: Daris 56, 57, 59 | Al-Khatmayn 45, 47, 48 | Al-Muyassar 78, 78, 77
  # Computed with exact Wi = 1/Si rather than their 3-decimal rounding:
  expect_equal(round(r$wqi, 2),
               c(56.19, 57.46, 59.26, 45.45, 47.60, 48.30, 78.44, 78.13, 77.64))
  # Seven of nine round to the published integer; the two that differ do so
  # because the paper rounds Wi to three decimals before summing. Their own
  # Table 4 prints sum(Qi Wi) = 2.5519 and sum(Wi) = 0.054, giving 47.26.
  pub <- c(56, 57, 59, 45, 47, 48, 78, 78, 77)
  expect_equal(sum(round(r$wqi) == pub), 7L)
  expect_true(all(abs(round(r$wqi) - pub) <= 1))
})

test_that("dwqi class bands follow the source", {
  expect_equal(dwqi(wq_nizwa, wq_standards$is_10500_desirable)$class,
               c(rep("Good quality", 3), rep("Excellent", 3),
                 rep("Good quality", 3)))
  expect_error(dwqi(wq_nizwa, c(1, 2, 3)), "named vector")
  expect_error(dwqi(wq_nizwa, c(nothing = 1)), "No column")
})

test_that("irrigation_indices falls inside Al-Kalbani Table 5 ranges", {
  # Table 4 mean chemistry through Table 3 formulae must land inside the
  # Table 5 min-max for every one of the nine indicators.
  d <- data.frame(ca = as_meq(48.98, "ca"), mg = as_meq(27.34, "mg"),
                  na = as_meq(19.68, "na"), k = as_meq(3.79, "k"),
                  hco3 = as_meq(240, "hco3"), cl = as_meq(26.29, "cl"),
                  so4 = as_meq(26.59, "so4"))
  x <- irrigation_indices(d)
  expect_true(x$sar    >= 0.53  && x$sar    <= 4.70)
  expect_true(x$na_pct >= 6.29  && x$na_pct <= 30.48)
  expect_true(x$rsc    >= -2.83 && x$rsc    <= 0.75)
  expect_true(x$ssp    >= 5.85  && x$ssp    <= 21.63)
  expect_true(x$rsbc   >= -0.12 && x$rsbc   <= 3.22)
  expect_true(x$pi     >= 36.30 && x$pi     <= 64.54)
  expect_true(x$ps     >= 0.43  && x$ps     <= 3.50)
  expect_true(x$ki     >= 0.06  && x$ki     <= 0.39)
  expect_true(x$mh     >= 28.22 && x$mh     <= 63.74)
})

test_that("irrigation_indices is internally consistent", {
  d <- data.frame(ca = 2.5, mg = 2.0, na = 0.9, k = 0.1,
                  hco3 = 3.9, cl = 0.7, so4 = 0.6)
  x <- irrigation_indices(d)
  expect_lt(x$ssp, x$na_pct)                       # ssp excludes potassium
  expect_equal(x$ki, 0.9 / 4.5)
  expect_equal(x$mh, 2.0 / 4.5 * 100)
  expect_equal(x$ps, 0.7 + 0.3)
  expect_equal(x$rsbc, 3.9 - 2.5)
  # carbonate defaults to zero when absent
  d2 <- d; d2$co3 <- 0
  expect_equal(irrigation_indices(d2)$rsc, x$rsc)
  expect_error(irrigation_indices(d[, 1:3]), "needs column")
})

test_that("richards_class reproduces the published C2-S1 finding", {
  # Al-Kalbani: "most of the summer and winter water samples ... fall in the
  # field of C2-S1 (good: medium salinity/low sodium hazards)"
  r <- richards_class(c(538, 564), c(1.21, 1.35))
  expect_equal(r$class, c("C2-S1", "C2-S1"))
  expect_equal(r$suitability, c("Good", "Good"))
  # boundaries
  expect_equal(richards_class(250, 1)$c_class, "C1")
  expect_equal(richards_class(251, 1)$c_class, "C2")
  expect_equal(richards_class(2250, 1)$c_class, "C3")
  expect_equal(richards_class(2251, 27)$class, "C4-S4")
  expect_equal(richards_class(2251, 27)$suitability, "Very Poor")
})

test_that("richards_class works on an EC-only record", {
  # falaj Daris holds 291 conductivity values and no ion chemistry
  ec <- daris_q$ec[!is.na(daris_q$ec)]
  r <- richards_class(ec)
  expect_equal(nrow(r), length(ec))
  expect_true(all(is.na(r$s_class)))
  expect_true(all(is.na(r$class)))
  expect_true(all(r$c_class %in% c("C1", "C2", "C3")))
})

test_that("iwqi runs the right way and respects its bands", {
  # Al-Kalbani Table 4 means; heavy metals were mostly below detection, so
  # every trace rating is 3 and the water should come out highly suitable
  good_trace <- as.list(stats::setNames(rep(0, nrow(iwqi_ratings)),
                                        iwqi_ratings$element))
  hi <- iwqi(ec = 564, sar = 1.3, cl = 26.29, b = 0.1,
             no3_n = 6.54 * 14 / 62, hco3 = 240, ph = 8.11, trace = good_trace)
  expect_equal(hi$n_trace, nrow(iwqi_ratings))
  expect_gt(hi$iwqi, 37)
  expect_equal(hi$class, "High suitability")
  # the worst possible water scores the floor
  bad <- iwqi(ec = 9000, sar = 30, cl = 999, b = 9, no3_n = 99,
              hco3 = 999, ph = 9.9)
  expect_equal(bad$g1, 5); expect_equal(bad$g5, 1)
  expect_equal(bad$class, "Low suitability")
  # without trace elements the index is out of 39, and says so
  none <- iwqi(ec = 564, sar = 1.3, cl = 26.29, b = 0.1,
               no3_n = 1.48, hco3 = 240, ph = 8.11)
  expect_equal(none$n_trace, 0L)
  expect_equal(none$g4, 0)
})

test_that("gibbs_data reproduces Ghrefat's rock-weathering finding", {
  g <- gibbs_data(data.frame(tds = 345, na = 19.68, ca = 48.98,
                             cl = 26.29, hco3 = 240))
  expect_equal(g$field, "Rock weathering dominance")
  expect_true(g$na_ratio > 0.2 && g$na_ratio < 0.6)
  expect_equal(g$na_ratio, 19.68 / (19.68 + 48.98))
  expect_equal(g$cl_ratio, 26.29 / (26.29 + 240))
})

test_that("piper_data percentages close and reproduce the published ion order", {
  d <- data.frame(ca = as_meq(48.98, "ca"), mg = as_meq(27.34, "mg"),
                  na = as_meq(19.68, "na"), k = as_meq(3.79, "k"),
                  hco3 = as_meq(240, "hco3"), cl = as_meq(26.29, "cl"),
                  so4 = as_meq(26.59, "so4"))
  p <- piper_data(d)
  expect_equal(p$ca_pct + p$mg_pct + p$nak_pct, 100)
  expect_equal(p$hco3_pct + p$so4_pct + p$cl_pct, 100)
  # Al-Kalbani: cations Ca > Mg > Na > K, bicarbonate the dominant anion
  expect_gt(p$ca_pct, p$mg_pct)
  expect_gt(p$hco3_pct, 50)
  expect_equal(p$water_type, "mixed-HCO3")
  expect_true(all(p[, c("cat_x", "cat_y", "an_x", "an_y")] >= 0))
})

test_that("water-quality datasets are the shape the papers give", {
  expect_equal(dim(wq_nizwa), c(9L, 9L))
  expect_setequal(unique(wq_nizwa$falaj),
                  c("Daris", "Al-Khatmayn", "Al-Muyassar"))
  expect_equal(nrow(wq_jabal_akhdar), 9L)
  expect_equal(sum(wq_jabal_akhdar$type == "Ghayli"), 1L)
  expect_equal(wq_jabal_akhdar$code[wq_jabal_akhdar$mh_class == "Unsuitable"],
               c("F8", "F9"))
  expect_equal(nrow(iwqi_ratings), 17L)
  expect_true(all(iwqi_ratings$lower < iwqi_ratings$upper))
  expect_true(all(c("omani_8_2006", "who_2011", "md_145_1993",
                    "is_10500_desirable") %in% names(wq_standards)))
})

test_that("boreholes electrical conductivity is NA, not zero", {
  # the source files record 0 in all 4,808 rows, meaning "not measured"
  expect_true(all(is.na(boreholes$ec)))
})
