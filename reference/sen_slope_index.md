# Theil-Sen slope against observation index

Median of all pairwise slopes, computed against position in the series
rather than against date. For a record gauged at near-regular
intervals - falaj Daris is gauged every 30 days, interquartile range 27
to 34 - the two are equivalent up to a constant, and the index form is
what the block bootstrap and the Hamed-Rao correction both need.

## Usage

``` r
sen_slope_index(y)
```

## Arguments

- y:

  Numeric vector, in series order.

## Value

The slope per observation.

## See also

\[block_bootstrap_slope()\], \[falaj_trend()\]

## Examples

``` r
sen_slope_index(c(1, 3, 2, 5, 4, 7))
#> [1] 1
```
