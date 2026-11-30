# Wadi al-Abyadh flash-flood discharge

Daily gauged flood volume at the wadi al-Abyadh gauge, roughly 200 m
upstream of the first surface opening of Falaj Daris at Nizwa. The
record is dominated by zeros: 389 of 12851 days carry a non-zero volume,
about 3 per cent. Flash floods passing down the wadi recharge the
alluvial aquifer by transmission loss, so these events are the proximate
driver of falaj discharge variability.

## Usage

``` r
abyadh_flood
```

## Format

A data frame with 12851 rows and 7 columns:

- site_id:

  Ministry site code (character); constant \`"EA546034AD"\`.

- local_id:

  Gauge name (character).

- easting, northing:

  Gauge location, UTM zone 40N, metres (numeric).

- elevation:

  Gauge elevation, metres above mean sea level (numeric); constant 543.

- date:

  Date (Date), 1984-10-01 to 2019-12-07.

- flood_m3d:

  Flood volume in cubic metres per day (numeric).

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

Values are the volume gauged at Nizwa and therefore exclude transmission
loss occurring upstream; the true flood volume of any event is larger.

## Examples

``` r
sum(abyadh_flood$flood_m3d > 0)
#> [1] 389
```
