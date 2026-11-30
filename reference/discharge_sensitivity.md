# Discharge lost per metre of water-table drawdown

Estimates how much discharge a qanat loses for each metre the water
table falls. This is the quantity that converts a drawdown rate into a
death time.

## Usage

``` r
discharge_sensitivity(
  discharge,
  levels,
  method = c("regression", "endpoint"),
  q_col = "q_ls",
  level_col = "wl_mamsl",
  date_col = "date",
  by = NULL,
  years = NULL,
  hydrological = TRUE,
  conf = 0.95
)
```

## Arguments

- discharge:

  A data frame of discharge observations.

- levels:

  A data frame of water-level observations.

- method:

  \`"regression"\` or \`"endpoint"\`.

- q_col, level_col:

  Value columns in \`discharge\` and \`levels\`.

- date_col:

  Date column in both.

- by:

  Optional column in \`levels\` identifying the monitoring site. When
  given, each site's levels are converted to anomalies about that site's
  own mean before the annual average is taken. \*\*Supply this whenever
  \`levels\` pools more than one borehole.\*\* Averaging raw elevations
  across boreholes that sit at different ground levels and enter the
  record in different years makes the annual mean move when the panel
  changes rather than when the water table does, and the resulting
  sensitivity is biased. For the twelve wadi al-Abyadh boreholes the two
  routes differ by a factor of about three. Anomalies are in metres, so
  the sensitivity keeps its units.

- years:

  For \`"endpoint"\`, a length-2 vector of the two years compared.

- hydrological:

  Group by hydrological year rather than calendar year.

- conf:

  Confidence level for the regression interval.

## Value

A one-row data frame: \`method\`, \`sensitivity\` (discharge units per
metre of drawdown, positive when a falling table reduces discharge),
\`sens_lcl\`, \`sens_ucl\`, \`n\`, \`r_squared\`.

## Details

Two estimators are offered. \`"endpoint"\` reproduces the published
method: the discharge difference between two nominated years is divided
by the drawdown between them, with the years chosen to have comparable
effective precipitation so that rainfall is held roughly constant. It
rests on two numbers and therefore has no sampling uncertainty to
report, and it inherits whatever was peculiar about those two years.
\`"regression"\` instead regresses period-mean discharge on period-mean
water level across the whole record, which uses every year and yields a
standard error and confidence interval. Where both can be computed,
report both: a large disagreement means the endpoint pair was not
representative.

## See also

\[death_time()\], \[gwl_trend()\]

## Examples

``` r
sim <- simulate_qanat(seed = 1)
discharge_sensitivity(sim$discharge, sim$levels)
#>       method sensitivity sens_lcl sens_ucl  n r_squared
#> 1 regression    7.870854 7.298367 8.443341 31   0.96462

# Twelve pooled boreholes: always identify the site
discharge_sensitivity(daris_q, boreholes, by = "borehole")
#>       method sensitivity sens_lcl sens_ucl  n r_squared
#> 1 regression    47.58342 38.18266 56.98417 38 0.7453686
```
