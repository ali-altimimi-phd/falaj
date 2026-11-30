# Mann-Kendall test corrected for serial correlation

The variance correction of Hamed & Rao (1998). The series is detrended
with its Theil-Sen slope and ranked, the autocorrelation of those ranks
is computed at every lag, lags that are not significant at 5 and the
Mann-Kendall variance is inflated by \`1 + 2/(n(n-1)(n-2)) \*
sum((n-k)(n-k-1)(n-k-2) rho_k)\`.

## Usage

``` r
mk_hamed_rao(x)
```

## Arguments

- x:

  Numeric vector, in series order.

## Value

A one-row data frame: \`n\`, \`lag1\`, \`n_signif_lags\`,
\`variance_inflation\`, \`z_naive\`, \`p_naive\`, \`z_corrected\`,
\`p_corrected\`.

## Details

Lags are \*\*observation-index\*\* lags. For an irregular record that is
an approximation, and a poor one if the gauging interval varies widely;
check \`diff(dates)\` before trusting it. For a near-monthly record such
as falaj Daris it is sound.

## Behaviour on independent data

The correction is unbiased but noisy. On 400 independent normal
observations the factor is centred on one (median 0.96 over 40 seeds)
but ranges from about 0.45 to 1.63, because at a 5 twenty is retained by
chance. Do not read a factor near one as proof of independence, or a
single run's 1.3 as evidence of persistence.

The factor is a sum of signed terms and can fall at or below zero when
the retained autocorrelations are mostly negative. That is not a usable
variance, so \`z_corrected\` and \`p_corrected\` are returned as \`NA\`
with a warning rather than clamped to something that looks like an
answer.

## References

Hamed, K.H. & Rao, A.R. (1998) A modified Mann-Kendall trend test for
autocorrelated data. Journal of Hydrology 204, 182-196.

## See also

\[falaj_trend()\], \[block_bootstrap_slope()\], \[changepoint_test()\]

## Examples

``` r
sim <- simulate_qanat(seed = 1)
mk_hamed_rao(sim$discharge$q_ls)
#>     n        lag1 n_signif_lags variance_inflation   z_naive p_naive
#> 1 360 -0.03520134             2          0.8631004 -18.96994       0
#>   z_corrected p_corrected
#> 1   -20.41904           0
```
