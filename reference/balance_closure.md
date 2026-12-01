# Solve for an unknown water balance term by closing a near-stationary year

Given every measured term of an aquifer water balance for one year, and
the change in water level over that year, returns the one remaining term
as a function of specific yield.

## Usage

``` r
balance_closure(
  inflows,
  outflows,
  change_m,
  area_km2,
  storage_yields = c(0.01, 0.05, 0.1, 0.2),
  solve_for = c("inflow", "outflow")
)
```

## Arguments

- inflows:

  Named numeric vector of measured inflow terms, MCM.

- outflows:

  Named numeric vector of measured outflow terms, MCM.

- change_m:

  Change in water level over the year, metres; positive for a rise.

- area_km2:

  Aquifer area, square kilometres.

- storage_yields:

  Specific yields at which to evaluate. Default
  `c(0.01, 0.05, 0.10, 0.20)`.

- solve_for:

  Either `"inflow"` (default) or `"outflow"` - which side the unknown
  term belongs to.

## Value

A data frame with `storage_yield`, `storage_mcm` and `solved_mcm`, plus
attributes `intercept` and `slope` giving the solved term as
`intercept + slope * storage_yield`. A negative solved term is returned
as computed, not clamped: it means one of the supplied terms is wrong,
and is diagnostic.

## Details

The reason to do this on a near-stationary year is that the storage term
\\S_y \Delta h A\\ is then small, so the answer barely depends on
specific yield - the parameter that is usually least well known. Pick
the year with
[`water_balance_year`](https://ziyana-alrawahi-phd.github.io/falaj/reference/water_balance_year.md)
and the result is robust to a wide range of \\S_y\\.

## References

Rezaei, A. and Mohammadi, Z. (2017) *Journal of African Earth Sciences*
134, 241-248.

## Examples

``` r
# wadi al-Abyadh, hydrological year 2005: solve for mountain-front recharge
balance_closure(
  inflows  = c(tanuf_dam = 2.334, channel = 1.500, falaj_tanuf = 0.978),
  outflows = c(falaj_daris = 6.135, et = 1.02, throughflow = 0.39,
               abstraction = 0.07),
  change_m = 0.110, area_km2 = 32.86)
#>   storage_yield storage_mcm solved_mcm
#> 1          0.01       0.036      2.839
#> 2          0.05       0.181      2.984
#> 3          0.10       0.361      3.164
#> 4          0.20       0.723      3.526
```
