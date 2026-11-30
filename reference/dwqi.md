# Drinking water quality index

The weighted arithmetic index of Satyanarayana et al. (2017): \`Qi = Ci
/ Si x 100\`, \`Wi = 1 / Si\`, \`WQI = sum(Qi Wi) / sum(Wi)\`.

## Usage

``` r
dwqi(x, standards)
```

## Arguments

- x:

  A data frame of concentrations, one row per sample, column names
  matching \`standards\`.

- standards:

  Named numeric vector of permissible limits, in the same units and with
  the same names as the columns of \`x\`.

## Value

A data frame with \`n_used\`, \`wqi\` and \`class\` per row. The class
bands are those of Satyanarayana et al. (2017) Table 6: excellent below
50, good to 100, poor to 200, very poor to 300, and unfit for human
consumption above 300.

## Details

\*\*A high score is bad\*\*, the opposite of \[iwqi()\]. A score of 100
means the sample sits exactly at the permissible limit on every
determinand.

No default standard is supplied. Which limits apply is a regulatory
question, not a statistical one, and silently adopting one country's
guideline would be the wrong behaviour; pass the standard explicitly,
for example \`wq_standards\$omani_8_2006\`.

## References

Satyanarayana et al. (2017).

## See also

\[wq_standards\], \[iwqi()\]

## Examples

``` r
# Reproduces the published index for the three Nizwa aflaj
cbind(wq_nizwa[, c("falaj", "sample")],
      dwqi(wq_nizwa, wq_standards$is_10500_desirable))
#>         falaj sample n_used      wqi        class
#> 1       Daris      1      7 56.18833 Good quality
#> 2       Daris      2      7 57.46242 Good quality
#> 3       Daris      3      7 59.25664 Good quality
#> 4 Al-Khatmayn      1      7 45.44636    Excellent
#> 5 Al-Khatmayn      2      7 47.59624    Excellent
#> 6 Al-Khatmayn      3      7 48.29786    Excellent
#> 7 Al-Muyassar      1      7 78.43648 Good quality
#> 8 Al-Muyassar      2      7 78.13405 Good quality
#> 9 Al-Muyassar      3      7 77.63729 Good quality
```
