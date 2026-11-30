# Water-table drawdown rate

Fits water level against time by ordinary least squares and returns the
drawdown rate in metres per year. A falling regional water table is the
mechanism by which a qanat dies: as the table drops below the floor of
the tunnel, the water-bearing section shortens and discharge falls.

## Usage

``` r
gwl_trend(x, date_col = "date", level_col = "wl_mamsl", by = NULL, conf = 0.95)
```

## Arguments

- x:

  A data frame of water-level observations.

- date_col:

  Date column.

- level_col:

  Water-level column, in metres above a fixed datum. Levels must
  increase upward, so that a falling table gives a negative slope.

- by:

  Optional grouping column, typically borehole identity.

- conf:

  Confidence level for the slope interval.

## Value

A data frame with one row per group (or a single row): \`n\`,
\`slope_m_per_year\`, \`slope_lcl\`, \`slope_ucl\`, \`r_squared\`,
\`years\`. \`drawdown_m_per_year\` is the positive rate of fall, i.e.
\`-slope\`.

## Details

Supplying \`by\` fits one trend per borehole, which is usually what you
want before pooling: boreholes that disagree in sign are a sign that a
single basin-wide rate is not a meaningful summary.

Ordinary least squares assumes independent errors. Water levels measured
weeks apart in the same borehole are strongly autocorrelated, so the
standard error and the interval returned here are optimistic. They
describe the fit, not the uncertainty in the physical drawdown rate.

A fitted slope and a rank-based trend test can disagree, and in the
bundled \[boreholes\] data one of them does. Least squares finds every
one of the twelve boreholes falling, whereas Mann-Kendall finds NSA-15A
rising (z = +2.22, as published). Neither is wrong; the series simply is
not monotonic. Its decade means rise from 568 m in the 1980s to 574 m in
the 1990s and fall back to 567 m in the 2000s, and half of all its
observations were taken during that elevated decade. A fitted mean slope
and a rank test summarise such a record differently, and neither
summarises it well. Where the two disagree, plot the series before
quoting either.

## References

Mirani Moghadam, H., Karami, G.H., Bagheri, R. and Barati, R. (2021)
Death time estimation of water heritages in Gonabad Plain, Iran.
*Environmental Earth Sciences* 80, 127.

## See also

\[discharge_sensitivity()\], \[death_time()\]

## Examples

``` r
gwl_trend(boreholes, level_col = "wl_mamsl", by = "borehole")
#>    borehole   n slope_m_per_year  slope_lcl    slope_ucl  r_squared    years
#> 1   NSA-15A 490      -0.06447149 -0.1199223 -0.009020722 0.01058117 38.22313
#> 2   NSA-16B 485      -0.14541655 -0.2013670 -0.089466092 0.05122835 38.22313
#> 3    NTF-06 431      -0.18818874 -0.2246448 -0.151732641 0.19352266 28.68172
#> 4    NTF-07 434      -0.24688792 -0.2918256 -0.201950202 0.21254568 28.50650
#> 5    NTF-08 435      -0.24592227 -0.2899260 -0.201918580 0.21792437 28.50650
#> 6     NTF-5 433      -0.18532920 -0.2178664 -0.152791965 0.22528405 28.70089
#> 7      TF-3 286      -0.12525735 -0.1825312 -0.067983506 0.06125329 28.08214
#> 8      TF-4 288      -0.25485084 -0.3390665 -0.170635154 0.11036052 28.09582
#> 9      TF-5 283      -0.19339563 -0.2637940 -0.122997277 0.09425673 28.08214
#> 10     TN-1 454      -0.28740673 -0.3397852 -0.235028273 0.20462063 28.10130
#> 11     TN-3 437      -0.12686862 -0.1468855 -0.106851744 0.26293512 28.78850
#> 12   WNZ-19 299      -0.21108943 -0.2506803 -0.171498539 0.27044864 27.31554
#>    drawdown_m_per_year
#> 1           0.06447149
#> 2           0.14541655
#> 3           0.18818874
#> 4           0.24688792
#> 5           0.24592227
#> 6           0.18532920
#> 7           0.12525735
#> 8           0.25485084
#> 9           0.19339563
#> 10          0.28740673
#> 11          0.12686862
#> 12          0.21108943
```
