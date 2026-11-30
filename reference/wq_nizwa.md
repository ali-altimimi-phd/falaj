# Water chemistry of three Nizwa aflaj

Three samples each from falaj Daris, falaj Al-Khatmayn and falaj
Al-Muyassar, as published by Satyanarayana et al. (2017), Table 1. All
determinands in mg/L.

## Usage

``` r
wq_nizwa
```

## Format

A data frame with 9 rows and 9 columns:

- falaj:

  `"Daris"`, `"Al-Khatmayn"` or `"Al-Muyassar"`.

- sample:

  Sample number, 1 to 3.

- tds:

  Total dissolved solids, mg/L.

- ca:

  Calcium, mg/L.

- alkalinity:

  Total alkalinity, mg/L.

- cl:

  Chloride, mg/L.

- so4:

  Sulphate, mg/L.

- no3:

  Nitrate as NO3, mg/L.

- hardness:

  Total hardness, mg/L.

## Source

Satyanarayana, S.V., Joodi, N. and Yahyai, H. (2017) Water quality index
and its variation among aflaj water resources in Nizwa area.
International Journal of Current Research 9(12), 62212-62215, Table 1.

## Details

This is the only published ion chemistry for falaj Daris known to this
package, and it is thin: three samples, seven determinands, no sodium,
magnesium or potassium, and no sampling date. It is enough for
[`dwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md)
and not enough for
[`irrigation_indices`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md),
which needs the full major-ion suite.

[`dwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md)
reproduces the paper's Table 7 from this dataset when given
`wq_standards$is_10500_desirable`.

## See also

[`dwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md),
[`wq_standards`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_standards.md)
