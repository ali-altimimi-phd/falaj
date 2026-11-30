# Richards salinity and sodicity class

The C1-C4 by S1-S4 classification of Richards (1954), with the
suitability labels of Al-Kalbani et al. (2016), Appendix V.

## Usage

``` r
richards_class(ec, sar = NA_real_)
```

## Arguments

- ec:

  Electrical conductivity, microsiemens per cm.

- sar:

  Sodium adsorption ratio; \`NA\` returns the salinity class only.

## Value

A data frame: \`ec\`, \`sar\`, \`c_class\`, \`s_class\`, \`class\`,
\`suitability\`.

## Details

The salinity axis needs only electrical conductivity, so it can be
applied to a record that carries EC alone – which is the situation for
falaj Daris, where 291 conductivity measurements exist and no ion
chemistry does. Pass \`sar = NA\` and only the C class is returned.

## References

Richards (1954); Al-Kalbani et al. (2016), Appendix V.

## Examples

``` r
richards_class(c(250, 538, 896), c(1.2, 1.3, 4.7))
#>    ec sar c_class s_class class suitability
#> 1 250 1.2      C1      S1 C1-S1   Excellent
#> 2 538 1.3      C2      S1 C2-S1        Good
#> 3 896 4.7      C3      S1 C3-S1  Admissible
richards_class(c(200, 600, 1134), NA)   # EC-only record
#>     ec sar c_class s_class class suitability
#> 1  200  NA      C1    <NA>  <NA>        <NA>
#> 2  600  NA      C2    <NA>  <NA>        <NA>
#> 3 1134  NA      C3    <NA>  <NA>        <NA>
```
