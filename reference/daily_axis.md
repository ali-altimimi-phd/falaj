# Build a canonical daily date axis

Returns the complete sequence of days spanning a record. Analyses that
join several irregular series must agree on one axis; defining it in a
single place prevents the silent misalignment that follows from each
script inventing its own span.

## Usage

``` r
daily_axis(from, to)
```

## Arguments

- from, to:

  Start and end dates, as \`Date\` or as anything \`as.Date()\` accepts.

## Value

A data frame with a single \`date\` column.

## Examples

``` r
nrow(daily_axis("1982-01-01", "1982-12-31"))
#> [1] 365
```
