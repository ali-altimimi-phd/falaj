# Flow-duration curve

Returns the exceedance probability of every observed discharge, the
curve that answers "what flow is available at least this often?". For a
falaj whose discharge varies by two orders of magnitude, the long-term
median is a poor guide to what can be relied on; a high-exceedance
quantile such as Q95 is the operationally meaningful figure.

## Usage

``` r
flow_duration(x, value_col = "q_ls")
```

## Arguments

- x:

  A numeric vector, or a data frame containing \`value_col\`.

- value_col:

  Column to summarise when \`x\` is a data frame.

## Value

A data frame of \`value\` and \`exceedance\`, sorted by descending
value, with class \`falaj_fdc\`.

## Details

Exceedance probabilities use the Weibull plotting position \`i / (n +
1)\` on the descending-sorted values, the convention in hydrology. Note
that this does not in general agree with \`stats::quantile()\`, whose
default type 7 uses a different plotting position; published falaj
quantiles should be compared against the convention that produced them.

## See also

\[fdc_quantile()\]

## Examples

``` r
fdc <- flow_duration(daris_q)
head(fdc)
#>   value  exceedance
#> 1  2160 0.002237136
#> 2  2118 0.004474273
#> 3  1995 0.006711409
#> 4  1869 0.008948546
#> 5  1375 0.011185682
#> 6  1361 0.013422819
```
