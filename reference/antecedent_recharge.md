# Antecedent rainfall or flood totals before each observation

For every row of \`obs\`, sums a daily driver series (rainfall, flood
volume) over each of several windows ending on the observation date.
These are the covariates that let a falaj discharge measurement be
interpreted against the recharge that preceded it.

## Usage

``` r
antecedent_recharge(
  obs,
  source,
  value_col,
  windows = c(3, 10, 21, 30, 45),
  date_col = "date",
  prefix = NULL,
  coverage = TRUE
)
```

## Arguments

- obs:

  A data frame of observations containing a \`Date\` column.

- source:

  A daily driver series: a data frame with a \`Date\` column and a
  numeric value column.

- value_col:

  Name of the numeric column in \`source\` to sum.

- windows:

  Integer vector of window lengths in days.

- date_col:

  Name of the date column, present in both frames.

- prefix:

  Prefix for the generated column names.

- coverage:

  Logical; append the \`\_cov\` coverage columns.

## Value

\`obs\` with one column \`\<prefix\>\_\<w\>d\` per window (and, by
default, \`\<prefix\>\_\<w\>d_cov\`).

## Details

Each window \`w\` covers the closed interval from \`date - (w - 1)\` to
\`date\`, so a 3-day window includes the observation date and the two
days before it. Days on which the driver series has no row are treated
as contributing nothing to the sum, which is correct for a gauge that
records zeros explicitly but not for one that simply stops reporting.
The companion \`\_cov\` column gives the fraction of days in the window
that carried a record, so a total computed over a half-reported window
can be recognised and discarded rather than silently believed.

## References

Sen, Z. (2008) *Wadi Hydrology*. CRC Press, Boca Raton.

## Examples

``` r
obs <- data.frame(date = as.Date(c("2010-06-01", "2010-07-01")))
src <- data.frame(date = seq(as.Date("2010-01-01"), by = "day",
                             length.out = 300), rain_mm = 1)
antecedent_recharge(obs, src, "rain_mm", windows = c(3, 10))
#>         date rain_mm_3d rain_mm_3d_cov rain_mm_10d rain_mm_10d_cov
#> 1 2010-06-01          3              1          10               1
#> 2 2010-07-01          3              1          10               1
```
