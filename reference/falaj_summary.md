# Summary statistics for a falaj discharge record

Returns the descriptive statistics conventionally reported for a falaj,
together with a bias-corrected and accelerated (BCa) bootstrap
confidence interval for the median.

## Usage

``` r
falaj_summary(x, value_col = "q_ls", conf = 0.95, R = 1000, seed = NULL)
```

## Arguments

- x:

  A numeric vector, or a data frame containing \`value_col\`.

- value_col:

  Column to summarise when \`x\` is a data frame.

- conf:

  Confidence level for the median interval.

- R:

  Number of bootstrap replicates.

- seed:

  Optional integer seed, for a reproducible interval.

## Value

A one-row data frame of statistics. The bootstrap columns are \`NA\` if
the \`boot\` package is unavailable.

## Details

The median is interval-estimated rather than the mean because falaj
discharge is strongly right-skewed: a handful of flood-driven peaks pull
the mean well above the flow a user would typically see. For the same
reason the interval is BCa rather than percentile — with high positive
skewness the plain percentile interval places its upper limit too low,
and BCa shifts and scales the interval to correct for that.

Skewness is the moment coefficient \`m3 / m2^(3/2)\`. Kurtosis is
\*\*excess\*\* kurtosis, \`m4 / m2^2 - 3\`, so a normal distribution
gives 0; this is the convention behind the published Falaj Daris value,
and the unsubtracted coefficient for the same record is 3 larger.

## References

Efron, B. and Tibshirani, R.J. (1994) *An Introduction to the
Bootstrap*. Helsel, D.R. et al. (2020) *Statistical Methods in Water
Resources*, USGS TM 4-A3.

## Examples

``` r
falaj_summary(daris_q, seed = 1)
#>     n min  q1 median     mean  q3  max iqr       sd   cv_pct skewness kurtosis
#> 1 446  29 121  238.5 298.3996 350 2160 229 278.0211 93.17075 3.050033 13.85203
#>   median_lcl median_ucl conf
#> 1        217        261 0.95
```
