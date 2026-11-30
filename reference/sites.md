# Site register

One row per monitoring site appearing in the bundled datasets, giving
its ministry code, name, type and location. Provided so that sites can
be joined and mapped without parsing each measurement table.

## Usage

``` r
sites
```

## Format

A data frame with 16 rows and 6 columns:

- site_id:

  Ministry site code (character).

- name:

  Site name (character).

- type:

  One of \`"falaj"\`, \`"wadi gauge"\`, \`"rain gauge"\` or
  \`"borehole"\` (character).

- easting, northing:

  Location, UTM zone 40N, metres (numeric); \`NA\` where the source does
  not supply coordinates.

- elevation:

  Elevation, metres above mean sea level (numeric); \`NA\` where the
  source value is not site-specific.

## Source

Compiled from the ministry datasets bundled in this package.
