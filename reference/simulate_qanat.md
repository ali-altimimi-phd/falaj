# Simulate a qanat under a falling water table

Generates a synthetic discharge record, water-level record and daily
rainfall series for a qanat whose aquifer is being drawn down at a
constant rate. Provided so that the death-time functions can be tested
and demonstrated without ministry data, and so that the behaviour of the
estimators under known truth can be examined.

## Usage

``` r
simulate_qanat(
  n_years = 30,
  q0 = 120,
  level0 = 600,
  drawdown_rate = 0.1,
  sensitivity = 8,
  q_noise = 4,
  level_noise = 0.15,
  obs_per_year = 12,
  start = as.Date("1990-01-01"),
  seed = NULL
)
```

## Arguments

- n_years:

  Length of the simulated record.

- q0:

  Discharge at the start, in litres per second.

- level0:

  Water level at the start, metres above datum.

- drawdown_rate:

  Rate of water-table fall, metres per year.

- sensitivity:

  Discharge lost per metre of drawdown.

- q_noise, level_noise:

  Standard deviations of the observation noise.

- obs_per_year:

  Observations per year for discharge and levels.

- start:

  Date of the first observation.

- seed:

  Optional seed.

## Value

A list of three data frames: \`discharge\`, \`levels\` and \`rain\`,
plus a \`truth\` row recording the parameters used.

## Details

The output is synthetic. It is not a model of any real qanat and must
never be presented as observations of one.

## Examples

``` r
sim <- simulate_qanat(seed = 1)
str(sim$truth)
#> 'data.frame':    1 obs. of  5 variables:
#>  $ q0            : num 120
#>  $ level0        : num 600
#>  $ drawdown_rate : num 0.1
#>  $ sensitivity   : num 8
#>  $ years_to_death: num 150
```
