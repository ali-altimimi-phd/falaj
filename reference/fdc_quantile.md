# Discharge exceeded a given fraction of the time

Reads a quantile off a flow-duration curve by linear interpolation.
\`Q95\`, the flow equalled or exceeded 95 \`p = 0.95\`.

## Usage

``` r
fdc_quantile(fdc, p)
```

## Arguments

- fdc:

  A curve from \[flow_duration()\].

- p:

  Exceedance probability, between 0 and 1.

## Value

A numeric vector of discharges, one per element of \`p\`.

## Examples

``` r
fdc <- flow_duration(daris_q)
fdc_quantile(fdc, c(0.5, 0.95))
#> [1] 238.5  51.7
```
