# Irrigation water quality indicators

The nine ratio indicators of Al-Kalbani et al. (2016), Table 3. All
inputs are in \*\*meq/L\*\*; convert with \[as_meq()\] first.

## Usage

``` r
irrigation_indices(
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

  Column names in \`x\`. \`co3\` may be absent, in which case carbonate
  is taken as zero, which is the usual case in circumneutral falaj
  water.

## Value

\`x\` with nine indicator columns added.

## Details

- \`sar\`:

  Sodium adsorption ratio, Na / sqrt((Ca + Mg)/2) (Todd 2005)

- \`na_pct\`:

  Percent sodium, (Na + K)/(Ca + Mg + Na + K) x 100 (Wilcox 1955)

- \`rsc\`:

  Residual sodium carbonate, (HCO3 + CO3) - (Ca + Mg) (Richards 1954)

- \`ssp\`:

  Soluble sodium percentage, Na / total cations x 100 (Todd 2005)

- \`rsbc\`:

  Residual sodium bicarbonate, HCO3 - Ca (Richards 1954)

- \`pi\`:

  Permeability index, (Na + sqrt(HCO3))/(Ca + Mg + Na) x 100 (Doneen
  1964)

- \`ps\`:

  Potential salinity, Cl + 0.5 SO4 (Richards 1954)

- \`ki\`:

  Kelley's index, Na / (Ca + Mg) (Kelley 1951)

- \`mh\`:

  Magnesium hazard, Mg / (Ca + Mg) x 100 (Szabolcs & Darab 1964)

\`na_pct\` and \`ssp\` differ only in whether potassium is counted with
sodium. In waters where potassium is small they are nearly equal; where
it is not, the difference is real and both are reported.

## References

Al-Kalbani et al. (2016), Table 3.

## See also

\[richards_class()\], \[irrigation_class()\], \[as_meq()\]

## Examples

``` r
# Al-Kalbani Table 4 mean chemistry, converted to meq/L
d <- data.frame(
  ca   = as_meq(48.98, "ca"),  mg  = as_meq(27.34, "mg"),
  na   = as_meq(19.68, "na"),  k   = as_meq(3.79,  "k"),
  hco3 = as_meq(240,   "hco3"), cl = as_meq(26.29, "cl"),
  so4  = as_meq(26.59, "so4")
)
irrigation_indices(d)
#>         ca       mg        na          k     hco3        cl       so4       sar
#> 1 2.444234 2.249743 0.8560329 0.09693516 3.933343 0.7415451 0.5536123 0.5587725
#>     na_pct        rsc      ssp     rsbc       pi       ps        ki       mh
#> 1 16.87582 -0.7606336 15.15922 1.489109 51.15845 1.018351 0.1823684 47.92829
```
