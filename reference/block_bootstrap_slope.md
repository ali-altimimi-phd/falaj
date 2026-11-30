# Moving-block bootstrap interval for a Theil-Sen slope

A confidence interval for the slope that does not assume independent
observations. Blocks of the \*\*detrended residuals\*\* are resampled,
the fitted trend is added back, the slope is re-estimated, and a basic
(reverse-percentile) interval is taken.

## Usage

``` r
block_bootstrap_slope(
  x,
  block = 12,
  R = 1000,
  conf = 0.95,
  null = FALSE,
  seed = NULL
)
```

## Arguments

- x:

  Numeric vector, in series order.

- block:

  Block length in observations. One year of the sampling interval is a
  reasonable default; for a monthly record that is 12.

- R:

  Bootstrap replicates.

- conf:

  Confidence level.

- null:

  Return the null distribution of the slope instead of a confidence
  interval.

- seed:

  Optional integer for reproducibility.

## Value

A one-row data frame: \`slope\`, \`lcl\`, \`ucl\`, \`block\`, \`R\`,
\`conf\`, \`type\`.

## A trap worth naming

Block-resampling the \*\*series itself\*\* - \`boot::tsboot(y,
slope_fn)\` - is the obvious thing to do and it is wrong. Blocks come
back in random order, which destroys the trend, so the quantiles
describe the slope under the null of no trend. They form a
permutation-style null distribution, not a confidence interval, and
reporting them as one understates the estimate's uncertainty in one
direction and invents it in the other. Set \`null = TRUE\` if the null
distribution is what you want; the default is the interval.

## References

Kunsch, H.R. (1989) The jackknife and the bootstrap for general
stationary observations. Annals of Statistics 17, 1217-1241.

## See also

\[mk_hamed_rao()\], \[sen_slope_index()\]

## Examples

``` r
sim <- simulate_qanat(seed = 1)
block_bootstrap_slope(sim$discharge$q_ls, block = 12, R = 200, seed = 1)
#>         slope         lcl         ucl block   R conf                type
#> 1 -0.06843942 -0.07237918 -0.06558233    12 200 0.95 confidence interval
```
