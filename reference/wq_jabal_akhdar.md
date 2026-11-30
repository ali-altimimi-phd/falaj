# Nine aflaj of Al Jabal Al Akhdar with their published quality classes

Site characteristics and irrigation suitability classes for the nine
aflaj sampled by Al-Kalbani et al. (2016) across two seasons in
2012-2013. Coordinates are UTM.

## Usage

``` r
wq_jabal_akhdar
```

## Format

A data frame with 9 rows and 16 columns:

- code:

  Paper's falaj code, F1 to F9.

- falaj:

  Falaj name as published.

- village:

  Village served.

- type:

  `"Ayni"` or `"Ghayli"`.

- length_m:

  Channel length, metres.

- northing:

  Mother-well northing, UTM.

- easting:

  Mother-well easting, UTM.

- altitude_m:

  Mother-well altitude, metres.

- n_demand_areas:

  Number of irrigation demand areas served.

- demand_area_m2:

  Total demand area, square metres.

- annual_demand_m3:

  Total annual water demand, cubic metres.

- na_pct_class:

  Percent-sodium class, Table 6.

- rsc_class:

  Residual sodium carbonate class, Table 6.

- ssp_class:

  Soluble sodium percentage class, Table 6.

- ki_class:

  Kelley's index class, Table 6.

- mh_class:

  Magnesium hazard class, Table 6.

## Source

Al-Kalbani, M.S. et al. (2016) Water quality assessment of aflaj in the
mountains of Oman. Environment and Natural Resources Research 6(2),
98-115, Tables 1 and 6. Site data originally from the National Aflaj
Inventory (MWR, 1999).

## Details

The class columns are the paper's Table 6 assignments, reproduced as
published. Eight of the nine are 'ayni-type, fed from springs at the
mountain base, and one is ghayli; none is Dawudi. Magnesium hazard is
the only indicator on which any falaj fails, and it fails for two.

The paper does not publish per-falaj index *values*, only these class
assignments and the pooled descriptive statistics of its Table 5, so
this dataset cannot be used to check
[`irrigation_indices`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md)
sample by sample. The package tests instead put the paper's mean
chemistry through the formulae and require every result to fall inside
the published Table 5 range.

## See also

[`irrigation_indices`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md),
[`irrigation_class`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_class.md)
