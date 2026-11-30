# Hydrological year

Assigns each date to a hydrological year beginning in \`origin_month\`.
The year is labelled by the calendar year in which it ends, so with a
November origin, November 1995 and March 1996 both fall in hydrological
year 1996.

## Usage

``` r
hydro_year(date, origin_month = 11)
```

## Arguments

- date:

  A \`Date\` vector.

- origin_month:

  Month in which the hydrological year starts, 1-12.

## Value

An integer vector of hydrological years.

## Details

Oman's hydrological year is taken to begin in November, ahead of the
winter rains that arrive with the mid-latitude westerlies.

## See also

\[hydro_season()\]

## Examples

``` r
hydro_year(as.Date(c("1995-10-31", "1995-11-01", "1996-03-01")))
#> [1] 1995 1996 1996
```
