# Annual effective precipitation

Sums, per year, only those daily rainfall totals exceeding a threshold.
Light rain in an arid catchment wets the soil and evaporates; only the
larger falls generate the runoff that recharges an alluvial aquifer, so
a thresholded total is a better index of recharge-producing rain than
the annual total.

## Usage

``` r
effective_precip(
  x,
  date_col = "date",
  rain_col = "rain_mm",
  threshold = 20,
  hydrological = TRUE
)
```

## Arguments

- x:

  A data frame of daily rainfall.

- date_col:

  Date column.

- rain_col:

  Daily rainfall column, in millimetres.

- threshold:

  Daily totals strictly above this count toward the sum.

- hydrological:

  Logical; group by hydrological year (\[hydro_year()\]) rather than
  calendar year.

## Value

A data frame of \`year\`, \`effective_mm\`, \`total_mm\` and \`n_days\`
(the number of days exceeding the threshold).

## Details

The purpose is to find pairs of years whose recharge input was
comparable, so that a change in discharge between them can be attributed
to the falling water table rather than to the weather. The 20 mm default
is the threshold used by Mirani Moghadam et al. (2021) in the Gonabad
Plain.

## References

Mirani Moghadam, H. et al. (2021), *Environmental Earth Sciences* 80,
127.

## Examples

``` r
head(effective_precip(rain_mudayfy))
#>   year effective_mm total_mm n_days
#> 1 1996            0    104.3      0
#> 2 1997          301    495.8      8
#> 3 1998          128    355.0      4
#> 4 1999            0     31.8      0
#> 5 2009            0     18.6      0
#> 6 2010            0     43.6      0
```
