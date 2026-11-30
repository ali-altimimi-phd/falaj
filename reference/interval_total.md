# Driver total between consecutive observations

Sums a daily driver series over each inter-observation interval, so that
an irregularly gauged record can be related to everything that happened
since the previous gauging rather than to a fixed-length window that may
miss or double-count events.

## Usage

``` r
interval_total(obs, source, value_col, date_col = "date", name = NULL)
```

## Arguments

- obs:

  A data frame of observations containing a \`Date\` column.

- source:

  A daily driver series: a data frame with a \`Date\` column and a
  numeric value column.

- value_col:

  Name of the numeric column in \`source\` to sum.

- date_col:

  Name of the date column, present in both frames.

- name:

  Name of the generated total column.

## Value

\`obs\` with added columns \`\<name\>\`, \`\<name\>\_days\` (interval
length) and \`\<name\>\_cov\` (fraction of interval days carrying a
record).

## Details

The interval for row \`i\` is the half-open span from the previous
observation date (exclusive) to the current observation date
(inclusive). The first row has no preceding observation and is therefore
\`NA\`.

## Examples

``` r
obs <- data.frame(date = as.Date(c("2010-01-10", "2010-02-10")))
src <- data.frame(date = seq(as.Date("2010-01-01"), by = "day",
                             length.out = 90), flood = 2)
interval_total(obs, src, "flood")
#>         date flood_interval flood_interval_days flood_interval_cov
#> 1 2010-01-10             NA                  NA                 NA
#> 2 2010-02-10             62                  31                  1
```
