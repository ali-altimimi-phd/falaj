# Daily rainfall at Mudayfy

Daily rainfall at the Mudayfy gauge (600 m above mean sea level) in the
wadi al-Abyadh catchment. This is the only daily ground rainfall record
bundled here, and so the only one that can be aligned with daily flood
volume without temporal aggregation.

## Usage

``` r
rain_mudayfy
```

## Format

A data frame with 2132 rows and 5 columns:

- site_id:

  Ministry site code (character); constant \`"EL543536AF"\`.

- station:

  Station name (character).

- elevation:

  Station elevation, metres above mean sea level (numeric); constant
  600.

- date:

  Date (Date), 1996-05-01 to 2020-05-31.

- rain_mm:

  Daily rainfall total, millimetres (numeric).

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

Rows are present only for days the gauge reported; the series is not a
complete daily calendar.
