# Falaj Al-Khatmain discharge

Spot gaugings at falaj Al-Khatmain, which serves Birkat al-Mawz, some 20
km east of Nizwa. Like Falaj Daris it is on the UNESCO World Heritage
List. The record is short and recent, so it supports comparison of flow
regime and water quality rather than long-term trend analysis.

## Usage

``` r
khatmain_q
```

## Format

A data frame with 49 rows and 8 columns:

- site_id, local_id:

  Site identifiers (character).

- date:

  Date of gauging (Date), 2015-01-29 to 2020-05-21.

- q_m3s, q_ls:

  Discharge in cubic metres per second and litres per second (numeric).
  Range 11 to 936 L/s, median 138.

- ec:

  Electrical conductivity, microsiemens per centimetre (numeric).

- water_temp:

  Water temperature, degrees Celsius (numeric).

- air_temp:

  Air temperature, degrees Celsius (numeric); contains one impossible
  value, see Details.

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

The source file contains one impossible air temperature, 2502 degrees
Celsius on 2020-01-06. That row reports no discharge and so does not
survive into this dataset, but the error is recorded here because it
bears on the quality of the wider source: air temperatures in this file
are not range-checked at origin. Within the bundled rows, air
temperature spans a plausible 20.7 to 42.1 degrees.

## See also

\[daris_q\], \[tanuf_q\]
