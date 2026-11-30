# Classify irrigation indicators into suitability classes

Applies the class boundaries of Al-Kalbani et al. (2016), Table 6, to
the output of \[irrigation_indices()\].

## Usage

``` r
irrigation_class(x)
```

## Arguments

- x:

  Output of \[irrigation_indices()\], or any data frame carrying those
  columns.

## Value

\`x\` with a \`\_class\` column added for each indicator classified.

## Details

The permeability index row of that table is reproduced as published but
is internally inconsistent with the paper's own Table 5: it assigns all
nine aflaj to the 50-75 "suitable" band, while Table 5 reports a summer
PI range of 36.30 to 54.39, most of which falls below 50. Doneen's
(1964) original classes are \>75 (class I), 25-75 (class II) and \<25
(class III), which is what is implemented here, with the published band
retained in the documentation rather than in the code.

## References

Al-Kalbani et al. (2016), Table 6.

## Examples

``` r
d <- data.frame(na_pct = c(12, 35, 85), rsc = c(-1, 1.8, 3),
                ssp = c(10, 30, 90), ki = c(0.2, 1.4, 0.5),
                mh = c(42, 58, 30), pi = c(80, 60, 10))
irrigation_class(d)
#>   na_pct  rsc ssp  ki mh pi na_pct_class  ssp_class  rsc_class   ki_class
#> 1     12 -1.0  10 0.2 42 80    Excellent  Excellent       Good   Suitable
#> 2     35  1.8  30 1.4 58 60         Good       Good   Doubtful Unsuitable
#> 3     85  3.0  90 0.5 30 10   Unsuitable Unsuitable Unsuitable   Suitable
#>     mh_class  pi_class
#> 1   Suitable   Class I
#> 2 Unsuitable  Class II
#> 3   Suitable Class III
```
