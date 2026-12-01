# Find candidate water balance years in a water-level record

A water balance year is one whose water table ends where it began, so
that the change in aquifer storage over the year is approximately zero.
In such a year the balance must close, which makes it possible to solve
for a term that is otherwise unmeasured. The idea is Rezaei and
Mohammadi's (2017).

## Usage

``` r
water_balance_year(
  x,
  date_col = "date",
  level_col = "wl_mamsl",
  site_col = "borehole",
  origin_month = 10,
  area_km2 = NULL,
  storage_yields = c(0.01, 0.05, 0.1)
)
```

## Arguments

- x:

  A data frame of water levels with date, level and site columns.

- date_col, level_col, site_col:

  Column names. Defaults `"date"`, `"wl_mamsl"`, `"borehole"`.

- origin_month:

  Month in which the hydrological year begins. Default 10 (1 October),
  the Omani convention.

- area_km2:

  Aquifer area in square kilometres. If supplied, residual storage is
  reported for each specific yield in `storage_yields`.

- storage_yields:

  Specific yields at which to express the residual. Default
  `c(0.01, 0.05, 0.10)`.

## Value

A data frame, one row per hydrological year, sorted by the absolute
change in the basin index: `hydro_year`, `start_anomaly_m`,
`end_anomaly_m`, `change_m`, and, if `area_km2` is given, one
`residual_mcm_sy*` column per specific yield. The best-closing years
appear first.

## Details

Levels from several sites are converted to anomalies about each site's
own mean before averaging, because sites sit at different elevations and
enter the record in different years - pooling raw elevations produces a
basin index governed by which sites were being measured rather than by
the water table. This is the same correction
[`gwl_trend`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md)
applies.

## Choosing a year

A perfectly closed year rarely exists in an aquifer under study for
decline, and a residual should always be quoted with the result. Judge a
candidate by its residual storage against the balance's inflow total,
not by the change in metres: a tenth of a metre is negligible at one
specific yield and material at another.

## References

Rezaei, A. and Mohammadi, Z. (2017) Annual safe groundwater yield in a
semiarid basin using combination of water balance equation and water
table fluctuation. *Journal of African Earth Sciences* 134, 241-248.

## See also

[`balance_closure`](https://ziyana-alrawahi-phd.github.io/falaj/reference/balance_closure.md)
to solve for a term using one of these years.

## Examples

``` r
head(water_balance_year(boreholes, area_km2 = 32.86), 4)
#>   hydro_year start_anomaly_m end_anomaly_m   change_m residual_mcm_sy0.01
#> 1       2004     -4.04746359    -3.9431515  0.1043120               0.034
#> 2       2005     -3.94315154    -3.8332969  0.1098546               0.036
#> 3       2007     -0.01663025    -0.1907594 -0.1741292               0.057
#> 4       2003     -4.40246359    -4.0474636  0.3550000               0.117
#>   residual_mcm_sy0.05 residual_mcm_sy0.1
#> 1               0.171              0.343
#> 2               0.180              0.361
#> 3               0.286              0.572
#> 4               0.583              1.167
```
