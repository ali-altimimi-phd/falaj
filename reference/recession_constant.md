# Fit exponential recession constants to a falaj discharge record

Parks and Smith (1983) show that falaj flow in wadi gravels recedes
exponentially, \\Q(t) = Q_0 \exp(-t/\kappa)\\, and that the recession
constant \\\kappa\\ is set by aquifer geometry and properties rather
than by the gradient of the falaj itself. This function fits \\\log Q\\
linearly against elapsed days within each recession limb and returns
\\\kappa\\ for each.

## Usage

``` r
recession_constant(
  x,
  q = "q_ls",
  date = "date",
  min_n = 3,
  min_span = 0,
  min_drop = 0,
  min_r2 = 0.9
)
```

## Arguments

- x:

  A data frame of discharge observations, passed to
  [`recession_segments`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_segments.md),
  or a data frame already returned by it together with the original
  record via `record`.

- q, date, min_n, min_span, min_drop:

  Passed to
  [`recession_segments`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_segments.md).

- min_r2:

  Minimum \\R^2\\ for a limb to count as well resolved. Default 0.9.
  Limbs below it are returned but flagged `FALSE` in `resolved`, and
  excluded from the `resolved` summary.

## Value

An object of class `falaj_recession`: a list with `segments` (a data
frame with the columns of
[`recession_segments`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_segments.md)
plus `kappa_days`, `half_life_days`, `r2` and `resolved`), `summary`
(median and quartiles of \\\kappa\\, over all limbs and over resolved
limbs only) and `coverage`.

## Details

Only limbs with a negative fitted slope are retained; a non-negative
slope means the limb was not in fact a recession once the peak is
included.

## Interpreting kappa on an irregular record

Three things inflate the apparent \\\kappa\\ on a monthly gauging record
and none of them can be corrected for from the discharge alone. Recharge
arriving during a nominal recession opposes the fall. A limb truncated
by the next recharge event is fitted over its flattest part. And a falaj
fed by continuous mountain-front baseflow never reaches the pure
drainage regime the model describes. All three bias \\\kappa\\ upward,
so an estimate of aquifer storage derived from it via
[`aquifer_from_recession`](https://ziyana-alrawahi-phd.github.io/falaj/reference/aquifer_from_recession.md)
is an upper bound. Report the distribution of \\\kappa\\, not a single
value.

## References

Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow of aflaj
in Oman: a modelling study. *Journal of Hydrology* 65, 293-312.

## Examples

``` r
r <- recession_constant(daris_q, min_n = 4)
r
#> Falaj recession analysis (Parks & Smith 1983)
#>   40 recession limbs, covering 49% of the gauging record
#>   median limb: 5 gaugings over 122 days
#> 
#> Recession constant kappa (days):
#>       set  n  min   q25 median   q75   max
#>       all 40 44.2 94.76  122.9 163.2 432.3
#>  resolved 27 44.2 86.81  114.6 166.8 432.3
#> 
#>   'resolved' = R-squared >= 0.90 and at least 4 gaugings
#>   kappa is an UPPER bound: recharge during a limb flattens the fall.
head(r$segments)
#>   segment      start        end n span_days q_start q_end drop_frac kappa_days
#> 1       1 1982-05-03 1983-03-05 8       306    1361   298 0.7810434  235.68680
#> 2       2 1983-08-21 1984-06-23 8       307     444   118 0.7342342  255.32408
#> 3       3 1984-09-22 1985-04-16 7       206     235    81 0.6553191  183.69291
#> 4       4 1985-05-08 1985-07-29 4        82     400    80 0.8000000   49.75539
#> 5       5 1985-08-17 1985-11-19 4        94     163    66 0.5950920  101.03909
#> 6       6 1986-02-20 1986-05-21 4        90     539    70 0.8701299   44.19862
#>   half_life_days        r2 resolved
#> 1      163.36564 0.9592138     TRUE
#> 2      176.97716 0.8972842    FALSE
#> 3      127.32622 0.9338470     TRUE
#> 4       34.48781 0.9164890     TRUE
#> 5       70.03496 0.9928383     TRUE
#> 6       30.63615 0.9511586     TRUE
```
