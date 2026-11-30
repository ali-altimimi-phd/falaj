# Gibbs diagram ratios and dominance field

The two weight ratios of Gibbs (1970) against total dissolved solids,
which separate waters dominated by atmospheric precipitation, by rock
weathering, and by evaporation and crystallisation.

## Usage

``` r
gibbs_data(x, tds = "tds", na = "na", ca = "ca", cl = "cl", hco3 = "hco3")
```

## Arguments

- x:

  A data frame of concentrations in mg/L.

- tds, na, ca, cl, hco3:

  Column names in \`x\`.

## Value

A data frame with \`tds\`, \`na_ratio\`, \`cl_ratio\` and \`field\`.

## Details

Concentrations here are in \*\*mg/L\*\*, not meq/L, following Gibbs's
original weight ratios and Ghrefat et al. (2011) who applied them to
Omani aflaj.

The field boundaries are approximate by construction – Gibbs drew them
by eye on a global dataset. The rule used here follows the threshold
Ghrefat states explicitly: a ratio between 0.2 and 0.6 with TDS between
90 and 450 mg/L is rock-weathering dominated. Treat the field as an
indication, not a measurement.

## References

Gibbs (1970); Ghrefat et al. (2011).

## Examples

``` r
gibbs_data(data.frame(tds = 345, na = 19.68, ca = 48.98,
                      cl = 26.29, hco3 = 240))
#>   tds  na_ratio   cl_ratio                     field
#> 1 345 0.2866298 0.09872695 Rock weathering dominance
```
