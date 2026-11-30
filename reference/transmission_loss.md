# Transmission loss along a wadi reach

Differences flow gauged at an upstream and a downstream station to
estimate the volume lost to the channel bed along the reach. In an arid
wadi this loss is the dominant recharge mechanism for the underlying
alluvial aquifer (Sen, 2008, ch. 5.3.1).

## Usage

``` r
transmission_loss(
  upstream,
  downstream,
  value_col,
  date_col = "date",
  negative_to_na = TRUE
)
```

## Arguments

- upstream, downstream:

  Data frames with a \`Date\` column and a flow column, gauged at the
  two ends of the reach.

- value_col:

  Name of the flow column in both frames.

- date_col:

  Name of the date column in both frames.

- negative_to_na:

  Logical; return negative differences as \`NA\`.

## Value

A data frame with \`date\`, \`upstream\`, \`downstream\` and \`loss\`,
covering dates present in both inputs.

## Details

The estimate is a reach water balance and is only as good as its closure
assumption: it attributes the entire upstream-minus-downstream
difference to bed infiltration. Where ungauged tributaries join the
reach, downstream flow includes water the upstream gauge never saw, the
difference is biased downward, and on such days it can even go negative.
Negative values are returned as \`NA\` by default rather than silently
truncated to zero, because their presence is diagnostic: it means the
closure assumption fails and the resulting loss estimate should be read
as a lower bound.

## References

Sen, Z. (2008) *Wadi Hydrology*. CRC Press, Boca Raton, section 5.3.1.

## See also

\[channel_recharge()\]

## Examples

``` r
up <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 10, 5, 0, 0))
dn <- data.frame(date = as.Date("2010-01-01") + 0:4, q = c(0, 7, 3, 0, 0))
transmission_loss(up, dn, "q")
#>         date upstream downstream loss
#> 1 2010-01-01        0          0    0
#> 2 2010-01-02       10          7    3
#> 3 2010-01-03        5          3    2
#> 4 2010-01-04        0          0    0
#> 5 2010-01-05        0          0    0
```
