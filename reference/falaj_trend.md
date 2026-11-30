# Non-parametric trend in a falaj discharge record

Runs the Mann-Kendall test for monotonic trend and estimates the slope
by the Theil-Sen estimator, returning both in one tidy row with the
slope in explicit units per year.

## Usage

``` r
falaj_trend(x, value_col = "q_ls", date_col = "date", conf = 0.95)
```

## Arguments

- x:

  A numeric vector, or a data frame containing \`value_col\`.

- value_col:

  Column to summarise when \`x\` is a data frame.

- date_col:

  Date column when \`x\` is a data frame.

- conf:

  Confidence level for the slope interval.

## Value

A one-row data frame: \`n\`, \`tau\`, \`z\`, \`p_value\`,
\`slope_per_year\`, \`slope_lcl\`, \`slope_ucl\`, \`intercept\`,
\`total_change\` (slope times record length) and \`years\`.

## Details

Time is measured in years from the first observation, so the slope is in
units of \`value_col\` per year regardless of how irregularly the record
is sampled. This matters: a slope reported without its time denominator
cannot be converted into a decline over a record, and that ambiguity has
caused published falaj trends to be misread as totals rather than rates.

This is the standard Mann-Kendall test, which assumes observations are
serially independent. Falaj discharge is not: a flood pulse elevates
several successive gaugings, which inflates the apparent significance.
The returned p-value should therefore be read as a lower bound on the
true one. Variance-corrected and seasonal variants, and covariate
adjustment for recharge, are the business of a fuller analysis.

## References

Mann, H.B. (1945) Nonparametric tests against trend. *Econometrica*
13(3), 245-259. Helsel, D.R. et al. (2020) *Statistical Methods in Water
Resources*, USGS TM 4-A3.

## Examples

``` r
falaj_trend(daris_q)
#>     n        tau         z      p_value slope_per_year slope_lcl slope_ucl
#> 1 446 -0.1153286 -3.634822 0.0002781726      -2.537194 -4.004896  -1.12523
#>   total_change    years conf
#> 1    -97.29904 38.34908 0.95
```
