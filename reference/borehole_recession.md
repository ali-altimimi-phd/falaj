# Net water level change at twelve wadi al-Abyadh boreholes

Overall change in water level at each of the twelve boreholes between
1993 and 2019, as reported by al-Rawahi (2023). These are
endpoint-to-endpoint differences, not fitted slopes, so they are not
directly comparable with a Theil-Sen or ordinary least squares drawdown
rate; `rate_m_per_yr` is the difference divided by 27 years and is
provided only for scale.

## Usage

``` r
borehole_recession
```

## Format

A data frame with 12 rows and 3 columns:

- borehole:

  Borehole identifier, matching
  [`boreholes`](https://ziyana-alrawahi-phd.github.io/falaj/reference/boreholes.md).

- recession_m:

  Change in water level over 1993-2019, metres; negative is a fall.

- rate_m_per_yr:

  Fall per year, metres, as `-recession_m / 27`.

## Source

al-Rawahi, Z.H. (2023) PhD dissertation, George Mason University, Table
61, pp. 205-206.

## Details

Eleven of the twelve boreholes fell. TF-3 is the single exception at
+0.3 m. NSA-15A is nearly flat at -0.86 m, which is consistent with its
non-monotonic history: its water levels were elevated through the 1990s
and a Mann-Kendall test on the full record returns a rising trend while
ordinary least squares returns a falling one.

## See also

[`boreholes`](https://ziyana-alrawahi-phd.github.io/falaj/reference/boreholes.md)
for the underlying water level record and
[`gwl_trend`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md)
for anomaly-based trend estimation.
