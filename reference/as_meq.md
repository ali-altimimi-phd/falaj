# Convert ion concentrations from mg/L to meq/L

Every index in this file is defined on milliequivalents, and applying
them to milligrams is the usual way they go wrong: the nine indicators
in Al-Kalbani et al. (2016) Table 3 are all ratios of charge, not of
mass.

## Usage

``` r
as_meq(x, ion)
```

## Arguments

- x:

  Numeric vector of concentrations in mg/L.

- ion:

  Ion name, one of \`"ca"\`, \`"mg"\`, \`"na"\`, \`"k"\`, \`"hco3"\`,
  \`"co3"\`, \`"cl"\`, \`"so4"\`, \`"no3"\`, \`"f"\`, \`"po4"\`.
  Case-insensitive.

## Value

Numeric vector in meq/L.

## Examples

``` r
as_meq(48.98, "ca")   # Al-Kalbani mean calcium
#> [1] 2.444234
as_meq(19.68, "na")
#> [1] 0.8560329
```
