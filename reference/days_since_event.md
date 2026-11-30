# Days since the most recent event

Returns, for each observation date, the number of days since the last
date on which the driver series exceeded a threshold. Recession
behaviour in a groundwater-fed falaj depends on how long it has been
since the aquifer was last recharged, which a windowed total cannot
express.

## Usage

``` r
days_since_event(obs, source, value_col, threshold = 0, date_col = "date")
```

## Arguments

- obs:

  A data frame of observations containing a \`Date\` column.

- source:

  A daily driver series: a data frame with a \`Date\` column and a
  numeric value column.

- value_col:

  Name of the numeric column in \`source\` to sum.

- threshold:

  Driver values strictly greater than this count as events.

- date_col:

  Name of the date column, present in both frames.

## Value

An integer vector, \`NA\` where no event precedes the observation.

## Examples

``` r
obs <- as.Date(c("2010-03-01", "2010-03-20"))
src <- data.frame(date = as.Date(c("2010-02-25", "2010-03-10")),
                  flood = c(5, 7))
days_since_event(obs, src, "flood")
#> [1]  4 10
```
