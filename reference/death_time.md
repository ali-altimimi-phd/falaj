# Time until a qanat ceases to flow

Combines a current discharge, the discharge lost per metre of drawdown,
and the rate at which the water table is falling, into the drawdown
still available before discharge reaches zero and the number of years
that drawdown will take.

## Usage

``` r
death_time(current_q, sensitivity, drawdown_rate, from_year = NULL)
```

## Arguments

- current_q:

  Present discharge, in the same units as the sensitivity.

- sensitivity:

  Discharge lost per metre of drawdown, or a one-row data frame from
  \[discharge_sensitivity()\].

- drawdown_rate:

  Rate of water-table fall, metres per year (positive).

- from_year:

  Optional reference year, added to the estimate to give a calendar
  year.

## Value

A one-row data frame: \`drawdown_to_death\` (metres), \`years\`,
\`years_lcl\`, \`years_ucl\`, and \`year_of_death\` when \`from_year\`
is given.

## Details

The estimate is a linear extrapolation and should be read as such. It
assumes the discharge-drawdown response stays linear all the way to zero
flow, and that the drawdown rate stays at its present value. Neither is
guaranteed: a qanat usually becomes unusable before its discharge
reaches zero, and for a Dawudi falaj drawing on a confined share of the
aquifer the practical endpoint arrives earlier still. Treat the result
as the date by which the present trajectory would have exhausted the
resource, not as a prediction of failure.

The interval is obtained by propagating the sensitivity interval through
the calculation, which is monotone: a smaller sensitivity implies a
longer life. It therefore reflects uncertainty in the discharge-drawdown
response only, not in the drawdown rate itself.

## References

Mirani Moghadam, H. et al. (2021), *Environmental Earth Sciences* 80,
127.

## See also

\[discharge_sensitivity()\], \[gwl_trend()\]

## Examples

``` r
# Qasabeh qanat, Gonabad Plain: 122 L/s, 7.75 L/s per metre, 0.1 m/yr
death_time(122, 20 / 2.58, 0.1)
#>   drawdown_to_death  years years_lcl years_ucl
#> 1            15.738 157.38        NA        NA
```
