# Read a NASA POWER daily export

Reads the CSV that the POWER Data Access Viewer or the POWER API
produces, with or without the \`-BEGIN HEADER-\` block, and returns a
tidy data frame. The POWER missing-value code \`-999\` is converted to
\`NA\`.

## Usage

``` r
read_power(path, lower_names = TRUE)
```

## Arguments

- path:

  Path to the CSV.

- lower_names:

  Lower-case the parameter columns. \`TRUE\` by default, so
  \`PRECTOTCORR\` becomes \`prectotcorr\`.

## Value

A data frame with \`date\`, \`lon\`, \`lat\` and one column per POWER
parameter. Attributes \`power_lon\` and \`power_lat\` carry the
requested point.

## Details

This function does not reach the network. Download the export yourself
and point at the file: a package that silently calls an API is a package
whose examples break when the API changes, and whose results cannot be
reproduced from the file you kept.

## See also

\[gauge_satellite_bias()\], \[grid_resolution_check()\]

## Examples

``` r
f <- tempfile(fileext = ".csv")
writeLines(c("LON,LAT,YEAR,MM,DD,DOY,YYYYMMDD,PRECTOTCORR",
             "57.52,23.02,1981,1,1,1,1981-01-01,0.04",
             "57.52,23.02,1981,1,2,2,1981-01-02,-999"), f)
read_power(f)
#>         date   lon   lat prectotcorr
#> 1 1981-01-01 57.52 23.02        0.04
#> 2 1981-01-02 57.52 23.02          NA
```
