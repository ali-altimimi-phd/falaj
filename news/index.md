# Changelog

## falaj 0.4.0

### New: two methods that measure the consequences of rainfall, not rainfall

Every rainfall-reconstruction method tested for this catchment fails on
the wet extremes, which are the only events that drive recharge. NASA
POWER reproduces the long-run total but detects 4 of 19 days above 20
mm; SM2RAIN assumes runoff is zero, which breaks at saturation;
autoregressive forecasting in an arid Gulf climate reaches a
Nash-Sutcliffe coefficient of about 0.2. The functions added here
instead measure what the rainfall did.

- [`detect_flow_from_sm()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/detect_flow_from_sm.md)
  detects whether a wadi flowed, from satellite soil moisture alone, by
  pairing each interval between consecutive observations with the event
  record and reporting AUC and a contingency table. Validated on two
  independently gauged Omani wadis: area under the curve 0.801 at wadi
  al-Abyadh and 0.806 at wadi Tanuf, with the no-flood median soil
  moisture agreeing to three decimal places between them. Detection
  *improves* on larger events. Most wadis are ungauged and satellite
  soil moisture is global, so the method reaches catchments that have
  never been instrumented.
- [`water_balance_year()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/water_balance_year.md)
  finds the years whose water table ends where it began, using per-site
  anomalies so that a basin index is not governed by which sites were
  being measured.
  [`balance_closure()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/balance_closure.md)
  then solves for an unmeasured balance term on such a year. Because the
  storage term is small in a near-stationary year, the answer barely
  depends on specific yield - the parameter usually least well known.
  Applied to wadi al-Abyadh this pins mountain-front recharge to 2.8-3.5
  MCM/yr, excluding the two satellite-derived estimates that had made
  the aquifer balance appear positive. Both implement Rezaei and
  Mohammadi (2017).

### Maintainer

- Maintainer contact updated to <abjadknowledge@gmail.com> (Abjad
  Knowledge Systems, Fairfax, Virginia).

## falaj 0.3.0

### New: recession analysis

A new class of method that runs on the falaj discharge record
**alone** - no boreholes, no pumping test, no rain gauge. That is the
one record the water ministries hold for essentially every falaj, so
these functions apply across a national archive rather than only where
extra instruments were installed.

The implementation follows Parks, Y.P. and Smith, P.J. (1983) “Factors
affecting the flow of aflaj in Oman: a modelling study”, *Journal of
Hydrology* 65, 293-312 - a study of aflaj in Omani wadi gravels,
validated against Omani field flow measurements.

- [`recession_segments()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_segments.md)
  identifies falling limbs in an irregular gauging record, with filters
  on length, elapsed span and proportional drop.
- [`recession_constant()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_constant.md)
  fits the exponential recession `Q = Q0 exp(-t/kappa)` to each limb and
  returns the distribution of `kappa`, with a
  [`print()`](https://rdrr.io/r/base/print.html) summary and a
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method. Limbs
  are flagged `resolved` on R-squared and length.
- [`aquifer_from_recession()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/aquifer_from_recession.md)
  inverts their equation 6, `kappa = 4 R^2 S / (pi^2 T)`, to give
  aquifer storage or transmissivity from the recession constant and the
  wadi half-width. Parks and Smith note that this yields information
  comparable to a pumping test, and that pumping tests in wadi gravels
  present special difficulties.
- [`contributing_length()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/contributing_length.md)
  estimates the active (water-collecting) length of the tunnel from the
  peak discharge, a quantity that cannot be measured without entering
  the falaj.

Applied to the bundled records, falaj Daris gives 62 recession limbs
covering 64% of its gaugings with a median `kappa` of 123 days; falaj
Tanuf gives 56 limbs and a median of 59 days. The help pages document
why `kappa` from an irregular record is an upper bound, and why a
storage estimate derived from it should be read the same way.

## falaj 0.2.0

Second pre-release. Still not on CRAN: the bundled records originate
with agencies of the Government of the Sultanate of Oman and carry no
redistribution licence. See `DATA-PROVENANCE.md`.

### Trend inference that survives serial correlation

A falaj drains an aquifer slowly, so consecutive gaugings are not
independent evidence. On the 446 falaj Daris observations the lag-1
autocorrelation of the detrended ranks is 0.76 and the Mann-Kendall
variance is understated by a factor of 5.7.

- [`mk_hamed_rao()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md)
  applies the Hamed & Rao (1998) variance correction. On falaj Daris it
  moves the published decline from p = 2.8e-04 to p = 0.13.
- [`block_bootstrap_slope()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/block_bootstrap_slope.md)
  gives a confidence interval for a Theil-Sen slope by resampling blocks
  of the **detrended residuals**. Block-resampling the series itself,
  which is the obvious thing to do, destroys the trend and yields a null
  distribution rather than an interval; `null = TRUE` returns that
  deliberately, and the help page explains the trap.
- [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
  wraps Pettitt’s test and reports the median and the Mann-Kendall trend
  on each side of the changepoint it finds. A monotonic test cannot tell
  a slow slide from one sudden drop, and on falaj Daris the answer is a
  drop: 38% in September 1999, with discharge rising on both sides of
  it.
- [`sen_slope_index()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/sen_slope_index.md)
  exposes the Theil-Sen slope against observation index.

[`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md)
now carries a documented precondition: it extrapolates a steady
drawdown, so run
[`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
first. A step invalidates the extrapolation.

### Water quality

Implemented from Al-Kalbani et al. (2016), Satyanarayana et al. (2017)
and Ghrefat et al. (2011). Every function has a test that reproduces a
number from the paper defining it.

- [`as_meq()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/as_meq.md)
  and
  [`eq_weights()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/eq_weights.md)
  convert mg/L to meq/L, which the ratio indices all require and which
  is the usual way they go wrong.
- [`irrigation_indices()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md)
  computes SAR, %Na, RSC, SSP, RSBC, PI, PS, KI and MH.
- [`irrigation_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_class.md)
  and
  [`richards_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/richards_class.md)
  assign suitability classes.
  [`richards_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/richards_class.md)
  works on a conductivity-only record, which is the situation for falaj
  Daris.
- [`iwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md)
  and
  [`dwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md)
  implement the irrigation and drinking indices. They run in opposite
  directions, so both return a worded class.
- [`piper_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/piper_data.md)
  and
  [`gibbs_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gibbs_data.md)
  return plotting coordinates and the implied water type or weathering
  field, not a plot.

New datasets: `wq_nizwa`, `wq_jabal_akhdar`, `wq_standards`,
`iwqi_ratings`.

### Satellite rainfall: what the test supported, and no more

NASA POWER daily rainfall was tested against all three gauges before any
code was written. It cannot substitute for them: its half-degree cell
returns one identical series for Sayq at 1,986 m and Mudayfy at 600 m,
it is 0.38x at the mountain and 1.43x in the town, and it finds 4 of the
19 days above 20 mm that generate recharge while inventing 12 more.

- [`read_power()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_power.md)
  reads a POWER daily export, with or without the API header block. It
  does not reach the network.
- [`grid_resolution_check()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/grid_resolution_check.md)
  warns when two requested points fall in one grid cell. This is the
  silent error above.
- [`gauge_satellite_bias()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md)
  reports bias, ratio, RMSE, correlation and detection skill, and stops
  there.

There is deliberately **no** `bias_correct()` and no gap-filling
function. A mean-ratio, linear and quantile-mapping correction were each
fitted on 1979-1995 and tested on the held-out 1996-2005; every one
overshot, the mean-ratio factor turning a 53% under-estimate into a 43%
over-estimate. The reasoning is on the
[`gauge_satellite_bias()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md)
help page under “Why there is no bias_correct()”.

### Fixes

- [`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md)
  gains `by`, which converts each site’s water levels to anomalies about
  its own mean before averaging. Pooling raw elevations across boreholes
  at different ground levels biases the result: on the twelve wadi
  al-Abyadh boreholes the sensitivity moves from 17.2 to 47.6 L/s per
  metre and the fit from R-squared 0.28 to 0.75. A warning now fires
  when several sites are pooled without `by`.
- `boreholes$ec` was zero in all 4,808 rows, the source’s way of
  recording “not measured”. It is now `NA`, so it cannot be read as a
  measurement.

### Data

New datasets from the two water-balance studies of the wadi al-Abyadh
aquifer: `water_balance`, `daris_annual`, `abyadh_flood_annual` and
`borehole_recession`. The internal inconsistencies in those sources are
documented on the help pages rather than corrected.

## falaj 0.1.0

First internal release. Ingest, antecedent recharge, distribution and
trend statistics, transmission loss, death-time estimation,
[`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md),
and twelve datasets covering falaj Daris, falaj Tanuf, falaj
Al-Khatmain, the wadi gauges, three rainfall stations, twelve boreholes
and the Tanuf recharge dam. Reproduces the published results of
Al-Rawahi & Houser (2024).
