# Compare a gauge record against a gridded rainfall product

Reports every diagnostic needed to decide whether a satellite or
reanalysis series can be used in place of a gauge, and deliberately
stops there. No correction is applied and none is offered.

## Usage

``` r
gauge_satellite_bias(
  gauge,
  satellite,
  by = c("day", "month", "year"),
  gauge_col = "rain_mm",
  sat_col = "rain_mm",
  date_col = "date",
  thresholds = c(0.1, 10, 20),
  min_days = NULL
)
```

## Arguments

- gauge:

  A data frame with a date column and a rainfall column.

- satellite:

  A data frame with a date column and a rainfall column, for example the
  output of \[read_power()\].

- by:

  Aggregation step: \`"day"\`, \`"month"\` or \`"year"\`.

- gauge_col, sat_col:

  Rainfall column names, in the same units.

- date_col:

  Date column name in both.

- thresholds:

  Rainfall thresholds, in the data's units, at which to report detection
  skill. Used only when \`by = "day"\`.

- min_days:

  For \`by = "month"\` or \`"year"\`, the minimum number of gauge days a
  period must have before it is counted. A partly observed period totals
  low and would otherwise read as a dry one. Ignored when the gauge
  record is already monthly.

## Value

A list of class \`falaj_sat_bias\` with \`summary\` (one row: n, means,
bias, ratio, RMSE, Pearson, Spearman) and, for \`by = "day"\`,
\`detection\` (one row per threshold: hits, misses, false alarms,
probability of detection, false alarm ratio).

## Why there is no bias_correct()

A mean-ratio, linear-scaling and quantile-mapping correction were all
fitted on NASA POWER against the Sayq gauge over 1979-1995 and tested on
the held-out 1996-2005. Every one overshot. The mean-ratio factor turned
a 53 under-estimate into a 43 high on an observed mean of 316 mm;
quantile mapping was worse than applying no correction at all. A single
factor cannot hold across ordinary and extreme years. Correcting the
product was therefore not shipped for this catchment, and anyone who
wants to try on another should begin by running this function on a
calibration period and testing on a period held back.

## Interpreting the result

A high correlation with a bad ratio means the product knows the
\*shape\* of the series and not its \*size\*, which is enough for
ranking years wet or dry and not enough for a water balance. A good
ratio with poor detection skill means it reproduces long-run volume
while getting individual events wrong, which is enough for a climatology
and not enough for antecedent-recharge covariates.

## References

The test behind this function is documented in the project's
\`satellite_verdict.md\`.

## See also

\[read_power()\], \[grid_resolution_check()\]

## Examples

``` r
set.seed(1)
days <- seq(as.Date("2000-01-01"), as.Date("2004-12-31"), by = "day")
g <- data.frame(date = days, rain_mm = rgamma(length(days), 0.08, 0.05))
s <- data.frame(date = days, rain_mm = g$rain_mm * 0.4 +
                  rgamma(length(days), 0.05, 0.08))
gauge_satellite_bias(g, s, by = "month")
#> Gauge against gridded product, by month
#>   n = 60 | gauge mean 50.6 | product mean 38.73
#>   bias -11.871 | ratio 0.765 | RMSE 27.51
#>   Pearson 0.693 | Spearman 0.723
```
