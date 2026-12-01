# Annual flood volume in wadi al-Abyadh

Annual volume of wadi flash flooding gauged at Nizwa town for
hydrological years 1984-2019. The 1984 row is the start of the record (1
October) and the 2019 row ends on 7 December.

## Usage

``` r
abyadh_flood_annual
```

## Format

A data frame with 36 rows and 2 columns:

- hydro_year:

  Hydrological year, labelled by its end year.

- volume_mcm:

  Flood volume in million cubic metres.

## Source

al-Rawahi, Z.H. (2023) PhD dissertation, George Mason University, Table
71, p. 238.

## Details

These volumes are reproducible from the daily record in
[`abyadh_flood`](https://ziyana-alrawahi-phd.github.io/falaj/reference/abyadh_flood.md):
aggregating `flood_m3d` by hydrological year labelled by its end year
gives a Pearson correlation of 0.978 against this table, with grand
totals of 162.91 MCM published against 162.48 MCM computed. Individual
years differ by up to 3.02 MCM, most likely from events spanning the 30
September boundary.

Two years recorded no flooding at all: 1991 and 2018. al-Rawahi uses the
1991 zero to isolate mountain front recharge, on the argument that with
no channel recharge the whole of falaj Daris discharge that year must be
baseflow.

## See also

[`abyadh_flood`](https://ziyana-alrawahi-phd.github.io/falaj/reference/abyadh_flood.md)
for the daily record.
