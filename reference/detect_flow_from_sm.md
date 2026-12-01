# Detect flood occurrence in a wadi from satellite soil moisture

Satellite soil moisture is observed every few days, while a wadi flows
on a handful of days a year. This function pairs the two: it forms the
interval between each pair of consecutive soil-moisture observations,
asks whether a flow event occurred inside it, and reports how well the
soil-moisture value separates the intervals that contained one from
those that did not.

## Usage

``` r
detect_flow_from_sm(
  sm,
  events,
  sm_col = "ssm",
  event_col = "flood_m3d",
  date_col = "date",
  threshold = 0,
  max_gap = 7,
  sm_threshold = NULL
)
```

## Arguments

- sm:

  A data frame of soil-moisture observations, with a date column and a
  value column. Irregular sampling is expected.

- events:

  A data frame giving a daily event series - wadi discharge, flood
  volume, or any quantity whose positive values mark an event.

- sm_col, event_col:

  Column names holding the soil-moisture value and the event magnitude.
  Defaults `"ssm"` and `"flood_m3d"`.

- date_col:

  Name of the date column in both frames. Default `"date"`.

- threshold:

  Event magnitude above which an interval counts as having contained an
  event. Default 0, i.e. any flow.

- max_gap:

  Longest interval, in days, to retain. Intervals longer than this are
  dropped as unrepresentative of the sensor's revisit. Default 7.

- sm_threshold:

  Soil-moisture value at which to report a contingency table. If `NULL`
  (default) the value maximising the Peirce skill score is chosen and
  reported.

## Value

An object of class `falaj_sm_flood`: a list with `intervals` (one row
per interval, with the soil-moisture value, the event total, and the
label), `auc` (the area under the ROC curve, with its Mann-Whitney
p-value), `contingency` (hits, misses, false alarms, correct negatives,
POD, FAR, CSI and the Peirce skill score at the chosen threshold) and
`threshold`.

## Details

The motivation is that most wadis in arid countries are ungauged, while
satellite soil moisture is global and free. Where the method works, a
flow record can be reconstructed for a wadi that has never been
instrumented.

Note what this is not. It does not estimate rainfall from soil moisture
after Brocca et al. (2013); that inversion assumes all precipitation
infiltrates, which fails in a catchment whose recharge mechanism is
runoff. Classification survives that assumption because a flow event
moves a large volume of water through the system however it partitions.

## Interpretation

The false-alarm ratio is high for any rare-event detector and should not
be read as failure on its own: with a 4 per cent base rate most
positives are false by construction. Some apparent false alarms are also
real wetting events that produced no gauged flow, so the figure is an
upper bound. Judge the detector on the area under the curve and the
Peirce skill score, and always report the base rate alongside them.

## References

Brocca, L., Moramarco, T., Melone, F. and Wagner, W. (2013) A new method
for rainfall estimation through soil moisture observations. *Water
Resources Research* 49, 853-858.

## Examples

``` r
set.seed(1)
dates <- seq(as.Date("2016-01-01"), by = 3, length.out = 300)
wet   <- sample(seq_along(dates), 15)
sm    <- data.frame(date = dates, ssm = 2.2 + stats::rnorm(300, 0, 0.1))
sm$ssm[wet] <- sm$ssm[wet] + 2
ev    <- data.frame(date = seq(min(dates), max(dates), by = "day"))
ev$flood_m3d <- 0
ev$flood_m3d[ev$date %in% dates[wet]] <- 5000
detect_flow_from_sm(sm, ev)
#> Flow detection from satellite soil moisture
#>   299 intervals, 15 with an event (base rate 5.0%)
#>   median soil moisture: 4.251 with an event, 2.194 without
#>   AUC = 1.000  (p = 3.39e-11)
#> 
#>   at a threshold of 4.082:
#>     hits 15, misses 0, false alarms 0, correct negatives 284
#>     POD 1.00   FAR 0.00   CSI 1.00   Peirce skill 1.00
#>   FAR is an upper bound: some false alarms are real wetting events.
```
