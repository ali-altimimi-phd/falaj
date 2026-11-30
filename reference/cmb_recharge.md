# Recharge by the classical chloride mass balance

Estimates recharge as the depth of rainfall needed to produce the
observed groundwater chloride concentration, given the concentration in
rainfall. Chloride is used because it is conservative: it is neither
leached from nor adsorbed by sediment, so its concentration rises only
as water is removed by evaporation and transpiration.

## Usage

``` r
cmb_recharge(rainfall_mm, cl_rain, cl_groundwater)
```

## Arguments

- rainfall_mm:

  Annual rainfall depth, in millimetres.

- cl_rain:

  Chloride concentration in rainfall, mg/L.

- cl_groundwater:

  Chloride concentration in groundwater, mg/L.

## Value

Recharge depth in millimetres per year.

## Details

The method assumes that the atmosphere is the only chloride source, that
there are no additional sources or sinks along the flow path, and that
rainfall and its chloride load are in long-term steady state. These hold
best in the upstream parts of a catchment; downstream of evaporite
deposits or irrigation return flow they fail, and the estimate is then
meaningless rather than merely imprecise.

## References

Wood, W.W. and Sanford, W.E. (1995) Chemical and isotopic methods for
quantifying ground-water recharge in a regional, semiarid environment.
*Ground Water* 33(3), 458-468. Sen, Z. (2008) *Wadi Hydrology*, section
5.5.

## Examples

``` r
cmb_recharge(rainfall_mm = 300, cl_rain = 5, cl_groundwater = 150)
#> [1] 10
```
