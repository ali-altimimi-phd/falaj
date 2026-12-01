# Contributing length of a falaj from its peak discharge

The Parks and Smith (1983) solution gives the falaj discharge at the
start of a recession as \\Q_0 = a \pi T L^2 / (2R)\\, where \\L\\ is the
contributing (active) length - the part of the tunnel actually draining
the aquifer, as opposed to the conveyance section carrying water to the
village. Rearranged, \$\$L = \sqrt{2 R Q_0 / (a \pi T)}.\$\$

## Usage

``` r
contributing_length(q0, half_width, transmissivity, wt_slope)
```

## Arguments

- q0:

  Discharge at the start of the recession, in cubic metres per day. Use
  `q_ls * 86.4` to convert from litres per second.

- half_width:

  Distance from the falaj to the wadi aquifer edge (m).

- transmissivity:

  Transmissivity in m^2/day.

- wt_slope:

  Slope of the initial water table along the falaj (dimensionless).
  Aflaj gradients in Oman are typically steeper than 1:100, and the
  water-table slope is normally of the same order.

## Value

A numeric vector of contributing lengths in metres.

## Details

The extent of the active length of aflaj has been uncertain since
Beaumont's work in the 1960s, and it cannot be measured directly without
entering the tunnel. Parks and Smith show it can be inferred instead.
Note their finding that the active length is not fixed: it contracts as
the water table falls between recharge events, so \\L\\ estimated from a
post-recharge peak is the wet-season maximum.

## References

Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow of aflaj
in Oman: a modelling study. *Journal of Hydrology* 65, 293-312, equation
6.

## Examples

``` r
# a 300 L/s peak, 1 km to the wadi edge, T = 400 m^2/day, 1:100 water table
contributing_length(q0 = 300 * 86.4, half_width = 1000,
                    transmissivity = 400, wt_slope = 0.01)
#> [1] 2031.083
```
