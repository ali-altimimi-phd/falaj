# Trace element rating thresholds for the irrigation water quality index

The seventeen trace elements of Appendix III of Al-Kalbani et al.
(2016), after Simsek & Gunduz (2007), with the concentrations separating
the three suitability ratings. A concentration below `lower` rates 3
(least hazardous), between `lower` and `upper` rates 2, and above
`upper` rates 1.

## Usage

``` r
iwqi_ratings
```

## Format

A data frame with 17 rows and 4 columns:

- element:

  Lower-case element symbol, as expected by
  [`iwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md).

- name:

  Element name.

- lower:

  Concentration below which the rating is 3, mg/L.

- upper:

  Concentration above which the rating is 1, mg/L.

## Source

Al-Kalbani et al. (2016), Appendix III, after Simsek & Gunduz (2007).

## Details

Supplied as data rather than buried inside
[`iwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md)
so that the thresholds can be inspected, cited, or replaced.

## See also

[`iwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md)
