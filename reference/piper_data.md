# Piper diagram coordinates and water type

Ternary coordinates for the cation and anion triangles and the central
diamond of a Piper (1944) trilinear diagram, plus the water type implied
by the dominant ions. Returns coordinates rather than a plot, so the
figure can be drawn in whatever system the user prefers.

## Usage

``` r
piper_data(
  x,
  ca = "ca",
  mg = "mg",
  na = "na",
  k = "k",
  hco3 = "hco3",
  co3 = "co3",
  cl = "cl",
  so4 = "so4"
)
```

## Arguments

- x:

  A data frame of ion concentrations in meq/L.

- ca, mg, na, k, hco3, co3, cl, so4:

  Column names in \`x\`.

## Value

A data frame with cation and anion percentages, triangle coordinates
\`cat_x\`, \`cat_y\`, \`an_x\`, \`an_y\`, diamond coordinates \`dia_x\`,
\`dia_y\`, and \`water_type\`.

## Details

A water type is named only when one cation and one anion each exceed 50
their total in meq; otherwise that facies is reported as \`"mixed"\`.

## References

Piper (1944); Ghrefat et al. (2011).

## Examples

``` r
d <- data.frame(ca = 2.44, mg = 2.25, na = 0.86, k = 0.10,
                hco3 = 3.93, cl = 0.74, so4 = 0.55)
piper_data(d)
#>     ca_pct   mg_pct  nak_pct hco3_pct so4_pct   cl_pct     cat_x     cat_y
#> 1 43.18584 39.82301 16.99115 75.28736 10.5364 14.17625 0.3690265 0.3448774
#>        an_x       an_y     dia_x     dia_y water_type
#> 1 0.1944444 0.09124789 0.7817355 0.6510753 mixed-HCO3
```
