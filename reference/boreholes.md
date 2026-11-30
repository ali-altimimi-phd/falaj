# Borehole water levels in wadi al-Abyadh

Water levels in the twelve monitored boreholes of the wadi al-Abyadh
alluvial aquifer, the aquifer tapped by the mother wells of Falaj Daris.
Boreholes are sampled irregularly and over differing periods: two reach
back to 1982, while most begin in 1992.

## Usage

``` r
boreholes
```

## Format

A data frame with 4808 rows and 10 columns:

- site_id:

  Ministry site code (character).

- borehole:

  Borehole name taken from the source file stem (character); one of
  NSA-15A, NSA-16B, NTF-5, NTF-06, NTF-07, NTF-08, TF-3, TF-4, TF-5,
  TN-1, TN-3, WNZ-19.

- local_id:

  Borehole label as recorded inside the source file (character); differs
  from \`borehole\` for NSA-16B.

- easting, northing:

  Borehole location, UTM zone 40N, metres (numeric).

- elevation:

  Elevation as supplied, metres (numeric); constant 601, see Details.

- date:

  Date of measurement (Date), 1982-11-01 to 2021-01-26.

- water_level_m:

  Depth to water below the measuring point, metres (numeric).

- wl_mamsl:

  Water level in metres above mean sea level (numeric).

- ec:

  Electrical conductivity where recorded (numeric).

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

Three defects in the source data are preserved rather than silently
corrected, and should be allowed for in analysis:

- \`elevation\` is 601 m for every row. This is the catchment mean
  elevation of wadi al-Abyadh, not a site-specific value, and should not
  be used as a per-borehole elevation.

- Boreholes NSA-15A and TF-4 are recorded at identical coordinates
  (easting 549500, northing 2547400), which cannot both be correct.

- The file \`NSA-16B.xls\` carries the internal label \`"NTF-16B"\`. The
  file stem is used for \`borehole\` because published work refers to
  the site as NSA-16B; the internal label is kept in \`local_id\`.

Rows where \`water_level_m\` is missing are retained. Analyses
reproducing published borehole counts should drop them, which yields
490, 485, 433, 431, 434, 435, 286, 288, 283, 454, 437 and 299
observations respectively.

## Examples

``` r
table(boreholes$borehole)
#> 
#> NSA-15A NSA-16B  NTF-06  NTF-07  NTF-08   NTF-5    TF-3    TF-4    TF-5    TN-1 
#>     519     487     433     434     435     439     288     291     284     455 
#>    TN-3  WNZ-19 
#>     444     299 
```
