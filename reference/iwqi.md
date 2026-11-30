# Irrigation water quality index

The five weighted hazard groups of Simsek & Gunduz (2007) as applied by
Al-Kalbani et al. (2016), Appendices I-IV: \`WQI = G1 + G2 + G3 + G4 +
G5\`, where each rating is 3 (least hazardous), 2 or 1 (most hazardous)
and the weights are 5, 4, 3, 2 and 1.

## Usage

``` r
iwqi(ec, sar, cl, b, no3_n, hco3, ph, trace = NULL)
```

## Arguments

- ec:

  Electrical conductivity, microsiemens per cm.

- sar:

  Sodium adsorption ratio.

- cl:

  Chloride, mg/L.

- b:

  Boron, mg/L.

- no3_n:

  Nitrate nitrogen, mg/L.

- hco3:

  Bicarbonate, mg/L.

- ph:

  pH.

- trace:

  Optional named list or data frame of trace elements in mg/L, names
  matching \[iwqi_ratings\] (for example \`list(fe = 0.1, mn = 0.3)\`).

## Value

A one-row-per-sample data frame with \`g1\` to \`g5\`, \`n_trace\`,
\`iwqi\` and \`class\`.

## Details

\*\*A high score is good.\*\* The index runs from 15 (every rating 1) to
45 (every rating 3). Al-Kalbani's suitability bands are low below 22,
medium 22 to 37 and high above 37.

Trace elements (G4) are averaged over however many of the seventeen
elements in Appendix III are supplied; if none are, G4 is omitted and
the returned \`n_trace\` is zero, which must be stated whenever the
score is quoted because the index is then out of 39 rather than 45.

## References

Simsek & Gunduz (2007); Al-Kalbani et al. (2016), Appendices I-IV.

## See also

\[dwqi()\] for the drinking-water index, which runs the other way.

## Examples

``` r
# Al-Kalbani Table 4 means
iwqi(ec = 564, sar = 1.3, cl = 26.29, b = 0.1,
     no3_n = 6.54 * 14 / 62, hco3 = 240, ph = 8.11)
#>   g1 g2 g3 g4       g5 n_trace     iwqi              class
#> 1 15  8  9  0 2.333333       0 34.33333 Medium suitability
```
