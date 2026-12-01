# Data provenance

This document records, for every dataset distributed with the `falaj`
package, where it came from, what was done to it, and what is known to
be wrong with it. It is written to be read on its own, as an appendix to
a request for permission to publish.

**Permission status: not yet granted.** Every dataset below originates
with an agency of the Government of the Sultanate of Oman. None carries
an explicit redistribution licence. The package must not be released
publicly until the originating agencies have reviewed and approved the
redistribution of these records.

------------------------------------------------------------------------

## 1. Originating agencies

| Agency | Datasets supplied |
|----|----|
| Ministry of Agriculture, Fisheries and Water Resources | `daris_q`, `tanuf_q`, `khatmain_q`, `abyadh_flood`, `tanuf_flood`, `rain_mudayfy`, `boreholes`, `tanuf_dam` |
| Directorate General of Civil Aviation and Meteorology | `rain_sayq`, `rain_nizwa` |
| Doctoral dissertation (secondary compilation) | `dams` |
| al-Habsi (1994), unpublished MS thesis, University of Wales, Cardiff | gap-fill rows within `daris_q`; the 1992 half of `water_balance` |
| al-Rawahi (2023), PhD dissertation, George Mason University | `daris_annual`, `abyadh_flood_annual`, `borehole_recession`; the 1993–2019 half of `water_balance` |

`sites` is derived wholly from the datasets above and contains no new
measurements.

Full citations for the two theses:

- al-Habsi, S.N. (1994) “Falaj Daris: the maximum utilisation of the
  available groundwater in the Wadi Al-Abyadh Catchment in the Nizwa
  Region, Sultanate of Oman”. Unpublished MS thesis, University of
  Wales, Cardiff.
- al-Rawahi, Z.H. (2023) “The sustainability of an ancestral water
  acquisition system: a study on falaj Daris, Nizwa, Oman”. PhD
  dissertation, Environmental Science and Public Policy, George Mason
  University, Fairfax, Virginia.

The four datasets taken from the two theses are **transcribed published
tables and figures**, not agency records. They are secondary, they are
already in the public record through the theses themselves, and they are
included so that the two water balances can be compared with each other
and with the primary daily series. Each value is transcribed verbatim;
the only derived column anywhere in them is
`borehole_recession$rate_m_per_yr`.

------------------------------------------------------------------------

## 2. What was done to each dataset

The transformations below are the complete set. They are reproducible by
running `data-raw/make_datasets.R` and `data-raw/make_datasets_extra.R`.
No value was imputed, interpolated, smoothed or corrected anywhere in
the package.

### Applied to every dataset

1.  Column names normalised to `snake_case`, with unit parentheticals
    removed from the name and recorded in the documentation instead.
2.  Dates converted to R `Date` (calendar dates, no times).
3.  Rows with a missing date dropped.
4.  Rows sorted by date.

### `daris_q` — Falaj Daris discharge

- Two source spreadsheets merged: the ministry record and the
  al-Habsi (1994) gap-fill.
- Merge rule: every ministry observation is kept; the gap-fill
  contributes **only** dates the ministry record does not cover. 405
  ministry rows plus 41 gap-fill rows gives 446.
- Rows with missing discharge dropped.
- `q_ls` added as `q_m3s * 1000`. No other unit conversion.
- The `source` column marks which spreadsheet each row came from, so the
  gap-fill can be excluded by any user who prefers the ministry record
  alone.

### `tanuf_q` — Falaj Tanuf discharge

- Two header lines skipped; site identity taken from the metadata
  banner.
- Dates parsed from `DD-MON-YY`.
- Rows with missing discharge dropped (387 of 407 retained).
- `q_m3s` added as `q_ls / 1000`.
- The literal strings `"Method"`, `"NA"` and `""` in the method column
  converted to `NA`.

### `khatmain_q` — Falaj Al-Khatmain discharge

- Rows with missing discharge dropped (49 of 55 retained).
- `q_m3s` added as `q_ls / 1000`.

### `abyadh_flood`, `tanuf_flood` — wadi flood volumes

- Site names whitespace-squished. No other change. Zero-flow days
  retained.

### `rain_sayq`, `rain_nizwa`, `rain_mudayfy` — rainfall

- Station name and elevation carried as columns. Sayq elevation recorded
  as 1986 m and Mudayfy as 600 m, from the source files. Nizwa elevation
  is not supplied and is `NA`.

### `boreholes` — water levels

- Twelve source files concatenated.
- `borehole` taken from the **file stem**, not the internal label; see
  defect 3 below.
- Rows with a missing water level are **retained**, so published
  analyses that dropped them can be reproduced by filtering.

### `tanuf_dam`, `dams`

- `tanuf_dam`: the wide one-column-per-year sheet transposed to long
  form. Arabic metadata fields read but not carried into the dataset.
- `dams`: column names translated to English. Four spillway rows carry
  no storage volume or height and are retained as supplied.

------------------------------------------------------------------------

## 3. Known defects in the source data

These are preserved rather than corrected, so that the package reflects
what the agencies hold. Each is documented in the relevant help page.

| \# | Dataset | Defect |
|----|----|----|
| 1 | `boreholes` | `elevation` is 601 m for all 4,808 rows. This is the catchment mean elevation of wadi al-Abyadh, not a per-site value, and must not be used as a borehole elevation. |
| 2 | `boreholes` | NSA-15A and TF-4 are recorded at identical coordinates (easting 549500, northing 2547400). Both cannot be correct. |
| 3 | `boreholes` | The file `NSA-16B.xls` carries the internal label `NTF-16B`. Published work refers to the site as NSA-16B, so the file stem is canonical here and the internal label is retained in `local_id`. |
| 4 | `khatmain_q` | The source file records an air temperature of 2502 °C on 2020-01-06. That row reports no discharge and so does not enter the dataset, but it shows that air temperatures in this source are not range-checked at origin. |
| 5 | `tanuf_dam` / `dams` | The two sources disagree on the Wadi Tanuf dam’s storage capacity: 0.60 Mm³ in the register, 0.68 Mm³ in the ministry sheet. |
| 6 | `daris_q` | Electrical conductivity is recorded for only a small minority of gaugings. |
| 7 | `tanuf_q` | The gauging method is missing for 135 of 387 observations. Since a change of instrument can impose a step change resembling a trend, this limits what can be concluded from the series. |

------------------------------------------------------------------------

## 4. Verification against published results

The package reproduces the results of Al-Rawahi and Houser (2024), which
gives independent evidence that the ingest is faithful to the records
the ministry supplied for that study.

| Quantity                              | Published      | Package              |
|---------------------------------------|----------------|----------------------|
| Falaj Daris observations              | 446            | 446                  |
| Median discharge                      | 238.5 L/s      | 238.5 L/s            |
| Minimum / maximum                     | 29 / 2160 L/s  | 29 / 2160 L/s        |
| First and third quartiles             | 121 / 350 L/s  | 121 / 350 L/s        |
| Standard deviation                    | 278 L/s        | 278.0 L/s            |
| Coefficient of variation              | 93.2%          | 93.2%                |
| Skewness                              | 3.04           | 3.05                 |
| Mann-Kendall τ                        | −0.115         | −0.115               |
| Mann-Kendall z                        | −3.63          | −3.63                |
| Theil-Sen slope, 95% CI               | \[−4, −1\] L/s | \[−4.00, −1.13\] L/s |
| Non-zero flood days                   | 389 of 12,851  | 389 of 12,851        |
| Borehole Mann-Kendall z, all 12 sites | Table 5        | reproduced to 2 d.p. |

Two differences arise from convention rather than from the data. The
published kurtosis of 13.78 is *excess* kurtosis; the unsubtracted
moment coefficient is 16.85. The published Q95 of 50 L/s becomes 51.7
L/s under the Weibull plotting position used by
[`flow_duration()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/flow_duration.md).

The transcribed thesis datasets were checked against the primary series
in the same way.

| Quantity | Published | Package |
|----|----|----|
| al-Habsi inflow / outflow total, 1992 | 12.8824 / 18.0955 MCM | 12.8824 / 18.0955 MCM |
| al-Rawahi inflow / outflow total, median | 7.54 / 8.95 MCM | 7.54 / 8.95 MCM |
| al-Rawahi net balance | −1.41 MCM | −1.41 MCM |
| `daris_annual` median (Table 63) | 7.465 MCM | 7.465 MCM |
| `daris_annual` median as a rate | — | 236.6 L/s, against 238.5 L/s from `daris_q` |
| `abyadh_flood_annual` total vs `abyadh_flood` | 162.91 MCM | 162.48 MCM, r = 0.978 |

The flood check also fixes a convention that neither thesis states: the
hydrological year is labelled by the year in which it **ends**.
Labelling by the start year gives r = −0.09 against the same daily
record.

### Discrepancies within the sources

Three are preserved and documented on
[`?water_balance`](https://ziyana-alrawahi-phd.github.io/falaj/reference/water_balance.md)
rather than corrected. al-Habsi’s Figure 4.6 states a change in storage
of 5.2480 MCM where his own components give 5.2131 MCM; al-Rawahi quotes
his balance as −5.159 MCM, which matches neither; and she dates his
balance to April 1993 – April 1994 where his figure is captioned 1992.

------------------------------------------------------------------------

## 5. If permission is refused for any dataset

Each dataset is built by an independent block of its data-raw script and
can be removed without affecting the others. Removing a dataset requires
deleting its `.rda` file, its roxygen block in `R/data.R`, and the tests
that reference it. The analysis functions do not depend on any bundled
dataset; they operate on data supplied by the caller, and
[`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md)
provides synthetic data for examples and tests.
