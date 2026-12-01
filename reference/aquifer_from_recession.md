# Aquifer storage and transmissivity from a falaj recession constant

Inverts the Parks and Smith (1983) relation \$\$\kappa = 4 R^2 S /
(\pi^2 T)\$\$ where \\R\\ is the distance from the falaj centreline to
the edge of the wadi aquifer, \\S\\ the storage coefficient and \\T\\
the transmissivity. Supply \\\kappa\\, \\R\\ and one of \\S\\ or \\T\\,
and the other is returned; supply neither and the ratio \\S/T\\ is
returned.

## Usage

``` r
aquifer_from_recession(
  kappa,
  half_width,
  storage = NULL,
  transmissivity = NULL
)
```

## Arguments

- kappa:

  Recession constant in days, e.g. the median from
  [`recession_constant`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_constant.md).

- half_width:

  Distance from the falaj to the wadi aquifer edge, in metres. May be a
  vector.

- storage:

  Storage coefficient (dimensionless), if known.

- transmissivity:

  Transmissivity in m^2/day, if known.

## Value

A data frame with `half_width`, `kappa_days`, `s_over_t` (per m^2/day)
and whichever of `storage` or `transmissivity` was solved for. Values of
`storage` above 0.35 are returned but warned about: they exceed the
porosity of any plausible alluvium, and indicate that `kappa`,
`half_width` or `transmissivity` is wrong.

## Details

This is the practical value of the method: it converts a discharge
record, which the ministries hold for nearly every falaj, into the
aquifer properties that would otherwise need a pumping test. Parks and
Smith note that pumping tests in wadi gravels present special
difficulties, which is part of why so few exist.

\\R\\ is normally the least well known of the inputs, so it is
vectorised and intended to be swept across a plausible range rather than
fixed.

## References

Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow of aflaj
in Oman: a modelling study. *Journal of Hydrology* 65, 293-312, equation
6.

## Examples

``` r
# falaj Daris: observed kappa against the 1992 pumping-test transmissivity
aquifer_from_recession(kappa = 243, half_width = c(500, 1000, 1500, 2000),
                       transmissivity = 400)
#> Warning: storage above 0.35 exceeds plausible alluvial porosity: check kappa, half_width or transmissivity
#>   half_width kappa_days     s_over_t transmissivity    storage
#> 1        500        243 0.0023983139            400 0.95932555
#> 2       1000        243 0.0005995785            400 0.23983139
#> 3       1500        243 0.0002664793            400 0.10659173
#> 4       2000        243 0.0001498946            400 0.05995785
```
