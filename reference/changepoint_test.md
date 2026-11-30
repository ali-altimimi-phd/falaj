# Is the change a step or a trend?

Pettitt's (1979) rank test for a single change in the median, followed
by the median and the Mann-Kendall trend on each side of the changepoint
it finds. A monotonic trend test cannot distinguish a gradual decline
from one sudden drop; this asks directly.

## Usage

``` r
changepoint_test(x, dates = NULL, min_segment = 10L)
```

## Arguments

- x:

  Numeric vector, in series order.

- dates:

  Optional dates, same length as \`x\`, to report the changepoint as a
  date rather than a position.

- min_segment:

  Minimum observations each side for the segment trends to be reported.

## Value

A one-row data frame: \`n\`, \`pettitt_k\`, \`p_value\`, \`index\`,
\`changepoint\`, \`median_before\`, \`median_after\`, \`pct_change\`,
\`mk_z_before\`, \`mk_p_before\`, \`mk_z_after\`, \`mk_p_after\`.

## Details

The distinction is the whole question for a falaj. A gradual decline
extrapolates and supports a death-time estimate. A step does not: it
says something happened in a particular year, and the useful question
becomes what. On falaj Daris the answer is a step - a 38 with discharge
rising on both sides of it.

Pettitt's test assumes independent observations, so its p-value is
optimistic in the same way the uncorrected Mann-Kendall is. Read a
marginal result with suspicion; a very small one will survive.

## References

Pettitt, A.N. (1979) A non-parametric approach to the change-point
problem. Applied Statistics 28, 126-135.

## See also

\[mk_hamed_rao()\], \[death_time()\]

## Examples

``` r
# a series that steps down rather than sliding
set.seed(1)
y <- c(rnorm(60, 100, 8), rnorm(60, 62, 8))
changepoint_test(y)
#>     n pettitt_k      p_value index changepoint median_before median_after
#> 1 120      3600 8.304104e-20    60          NA      101.0328     62.28047
#>   pct_change mk_z_before mk_p_before  mk_z_after mk_p_after
#> 1  -38.35621  -0.4145653   0.6784601 -0.09566892  0.9237835
```
