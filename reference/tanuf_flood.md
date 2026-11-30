# Wadi Tanuf flash-flood discharge

Daily gauged flood volume at the wadi Tanuf gauge. Tanuf is one of four
wadis (with Swehriya, Kamah and Sumeyt) that rise in the Jebel Akhdar
massif and drain into wadi al-Abyadh, and is the only one of the four
that is gauged. The record is shorter than the al-Abyadh series and
likewise zero-dominated: 113 of 5353 days carry a non-zero volume.

## Usage

``` r
tanuf_flood
```

## Format

A data frame with 5353 rows and 7 columns:

- site_id:

  Ministry site code (character); constant \`"EL459113AD"\`.

- local_id:

  Gauge name (character).

- easting, northing:

  Gauge location, UTM zone 40N, metres (numeric).

- elevation:

  Gauge elevation, metres above mean sea level (numeric); constant 801.

- date:

  Date (Date), 2005-01-01 to 2019-08-28.

- flood_m3d:

  Flood volume in cubic metres per day (numeric).

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

Note that this is a wadi gauge, not a falaj: the package contains no
Falaj Tanuf discharge record.
