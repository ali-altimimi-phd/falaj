# Hydrological season

Classifies dates into the rainfall seasons of interior Oman. Two
distinct climatic systems deliver the rain: winter rainfall comes from
mid-latitude westerlies over the Arabian Peninsula, while summer
rainfall comes from occasional incursions of the south-west monsoon
current that feeds the Asian monsoon, which can trigger convective
showers over the interior. The two transitional periods are kept
separate rather than folded into either, since they belong to neither
system.

## Usage

``` r
hydro_season(
  date,
  seasons = list(Winter = c(12, 1, 2, 3), Interpluvial1 = c(4, 5), Khareef = c(6, 7, 8,
    9), Interpluvial2 = c(10, 11))
)
```

## Arguments

- date:

  A \`Date\` vector.

- seasons:

  Named list mapping season name to month numbers. The default is the
  calendar used throughout this project.

## Value

A factor of season labels.

## See also

\[hydro_year()\]

## Examples

``` r
table(hydro_season(daris_q$date))
#> 
#>        Winter Interpluvial1       Khareef Interpluvial2 
#>           151            83           142            70 
```
