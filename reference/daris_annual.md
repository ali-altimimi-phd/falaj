# Annual discharge volume of falaj Daris

Estimated annual discharge volume for hydrological years 1983-2019.
Derived by al-Rawahi (2023) from the irregular gauged series by Stineman
interpolation to monthly values, linear interpolation to daily values,
and summation.

## Usage

``` r
daris_annual
```

## Format

A data frame with 37 rows and 2 columns:

- hydro_year:

  Hydrological year, labelled by its end year.

- volume_mcm:

  Discharge volume in million cubic metres.

## Source

al-Rawahi, Z.H. (2023) PhD dissertation, George Mason University, Table
62, pp. 213-214.

## Details

The hydrological year is labelled by the year in which it ends: 1985
covers 1 October 1984 to 30 September 1985.

Summary statistics reproduce her Table 63 exactly: minimum 2.3, first
quartile 4.92, median 7.465, mean 8.94, third quartile 10.94, maximum
28.95 MCM. The median corresponds to 236.6 L/s, against a median of
238.5 L/s computed directly from the 446 gaugings in
[`daris_q`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daris_q.md).

## See also

[`daris_q`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daris_q.md)
for the underlying gaugings.
