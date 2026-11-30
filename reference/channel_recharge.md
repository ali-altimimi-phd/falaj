# Convert transmission loss to aquifer recharge

Scales channel transmission loss by the fraction of bed infiltration
that reaches the water table. Not all infiltrated water becomes
recharge: some is retained as residual moisture in the unsaturated zone
and some is lost to evaporation where the water table lies close to the
surface.

## Usage

``` r
channel_recharge(loss, fraction = 0.75)
```

## Arguments

- loss:

  Numeric vector of transmission-loss volumes, or a data frame as
  returned by \[transmission_loss()\].

- fraction:

  Fraction of bed infiltration reaching the water table.

## Value

A numeric vector of recharge volumes in the units of \`loss\`, or the
input data frame with a \`recharge\` column added.

## Details

The default fraction of 0.75 is the average reported by Sorman and
Abdulrazzak (1993) for an experimental reach in Wadi Tabalah,
southwestern Saudi Arabia, and quoted by Sen (2008) as the working value
for arid wadi systems. It is a transferred constant, not a locally
measured one; for a specific wadi it should be replaced with a value
derived from local water table response, and the sensitivity of any
conclusion to it should be reported.

## References

Sorman, A.U. and Abdulrazzak, M.J. (1993) Infiltration-recharge through
wadi beds in arid regions. *Hydrological Sciences Journal* 38(3),
173-186. Sen, Z. (2008) *Wadi Hydrology*, section 5.3.1.

## See also

\[transmission_loss()\]

## Examples

``` r
channel_recharge(c(100, 250, NA))
#> [1]  75.0 187.5    NA
channel_recharge(c(100, 250), fraction = 0.5)
#> [1]  50 125
```
