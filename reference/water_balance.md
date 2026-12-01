# Water balance of the wadi al-Abyadh alluvial aquifer

Component-level water balances for the alluvial aquifer that feeds falaj
Daris, from the two studies that have attempted one. Both are reproduced
here on a common schema so that they can be compared directly.

## Usage

``` r
water_balance
```

## Format

A data frame with 16 rows and 7 columns:

- study:

  Source study, `"al-Habsi 1994"` or `"al-Rawahi 2023"`.

- period:

  Period the figure refers to.

- component:

  Common component name used across both studies.

- direction:

  `"inflow"` or `"outflow"` with respect to the aquifer.

- volume_mcm:

  Volume in million cubic metres per year.

- label:

  The component's name as printed in the source.

- source:

  Table or figure the value was taken from.

## Source

al-Habsi, S.N. (1994) "Falaj Daris: the maximum utilisation of the
available groundwater in the Wadi Al-Abyadh Catchment in the Nizwa
Region, Sultanate of Oman". Unpublished MS thesis, University of Wales,
Cardiff, Figure 4.6, p. 87. al-Rawahi, Z.H. (2023) PhD dissertation,
George Mason University, Tables 74-75, pp. 241-242.

## Details

al-Habsi (1994) modelled a single calendar year, 1992. al-Rawahi (2023)
re-estimated every component from 27 hydrological years (1993-2019) and
reports medians. al-Rawahi nets evapotranspiration at Tanuf village
against the falaj Tanuf irrigation returns, giving a single inflow of
0.70 MCM; here the two are separated (gross falaj Tanuf 1.72 inflow, ET
1.02 outflow) to match al-Habsi's schema. The net balance is unaffected.

Component totals reproduce both publications exactly: al-Habsi inflow
12.8824 and outflow 18.0955 MCM; al-Rawahi inflow 7.54, outflow 8.95 and
net -1.41 MCM.

## Known discrepancies in the sources

These are preserved, not corrected.

- al-Habsi's Figure 4.6 states a change in storage of 5.2480 MCM, but
  his own components give 18.0955 - 12.8824 = 5.2131 MCM, a residual of
  0.0349 MCM.

- al-Rawahi (2023, p. 212) quotes al-Habsi's balance as -5.159 MCM,
  which matches neither 5.2480 nor 5.2131.

- al-Rawahi (2023, p. 212) dates al-Habsi's balance to April 1993 -
  April 1994; his figure is captioned 1992 and her own p. 213 states he
  used calendar year 1992.

## See also

[`tanuf_dam`](https://ziyana-alrawahi-phd.github.io/falaj/reference/tanuf_dam.md)
for the annual volumes held by the recharge dam, which supplies the
`tanuf_dam_infiltration` term.
