# Do two points fall in the same satellite grid cell?

Gridded rainfall products return the value of the cell a point falls in,
not a value interpolated to the point. Two stations inside one cell
therefore receive \*\*identical\*\* series, and nothing in the returned
file says so.

## Usage

``` r
grid_resolution_check(lon, lat, resolution = 0.5, labels = NULL, warn = TRUE)
```

## Arguments

- lon, lat:

  Numeric vectors of requested point coordinates.

- resolution:

  Grid spacing in degrees. 0.5 for NASA POWER precipitation, 0.05 for
  CHIRPS, 0.1 for GPM IMERG.

- labels:

  Optional names for the points.

- warn:

  Emit a warning when any two points share a cell.

## Value

A data frame of the points with their cell indices and a \`cell\` label,
invisibly if there is nothing to report.

## Details

This is not hypothetical. The POWER extracts held for this project, one
requested at Sayq (1,986 m) and one at Mudayfy (600 m), 14.1 km apart,
are identical in every data column on all 16,436 days, because POWER's
half-degree cell contains both. Sayq receives 3.6 times the rainfall of
the Nizwa gauge. Treating those two files as independent evidence uses
the same numbers twice.

## See also

\[read_power()\]

## Examples

``` r
# The two points this project requested from NASA POWER
grid_resolution_check(lon = c(57.5202, 57.6473), lat = c(23.0179, 23.0671),
                      resolution = 0.5, labels = c("Mudayfy", "Sayq"))
#> Warning: These points fall in the same 0.5-degree cell and will return identical series: Mudayfy, Sayq
#>     label     lon     lat cell_x cell_y   cell shares_cell
#> 1 Mudayfy 57.5202 23.0179    115     46 115_46        TRUE
#> 2    Sayq 57.6473 23.0671    115     46 115_46        TRUE

# CHIRPS, at 0.05 degrees, would separate them
grid_resolution_check(lon = c(57.5202, 57.6473), lat = c(23.0179, 23.0671),
                      resolution = 0.05, labels = c("Mudayfy", "Sayq"))
#>     label     lon     lat cell_x cell_y     cell shares_cell
#> 1 Mudayfy 57.5202 23.0179   1150    460 1150_460       FALSE
#> 2    Sayq 57.6473 23.0671   1152    461 1152_461       FALSE
```
