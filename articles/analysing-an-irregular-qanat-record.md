# Analysing an irregular qanat discharge record

This vignette uses only synthetic data, so it runs with no bundled
dataset and on any machine. The methods are the ones used on falaj
Daris; the point is the order they are used in, and what each one is
protecting you from.

``` r

library(falaj)
sim <- simulate_qanat(n_years = 35, obs_per_year = 12, seed = 42)
str(sim$discharge)
#> 'data.frame':    420 obs. of  4 variables:
#>  $ date  : Date, format: "1990-01-01" "1990-02-01" ...
#>  $ q_m3s : num  0.123 0.114 0.12 0.117 0.123 ...
#>  $ q_ls  : num  123 114 120 117 123 ...
#>  $ source: chr  "simulated" "simulated" "simulated" "simulated" ...
```

[`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md)
returns a discharge record and a matching set of borehole water levels.
It is **synthetic**: useful for examples and tests, never to be
presented as observation.

## 1. Validate before anything else

``` r

q <- validate_discharge(sim$discharge)
nrow(q)
#> [1] 420
```

[`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)
refuses a record whose two unit columns disagree, and refuses
non-positive discharge. A groundwater-fed Dāwūdī falaj does not stop
flowing; a zero in such a record is a data error, not an observation,
and silently averaging it in understates every statistic downstream.

## 2. Describe it

``` r

falaj_summary(q, seed = 1)
#>     n      min       q1   median    mean      q3      max      iqr       sd
#> 1 420 83.05452 98.28931 105.7597 105.665 113.006 129.3249 14.71666 9.284902
#>     cv_pct   skewness  kurtosis median_lcl median_ucl conf
#> 1 8.787113 0.02006827 -0.760293   104.3102   107.5523 0.95
```

Kurtosis here is **excess** kurtosis. That convention is worth stating
whenever the number is quoted: for falaj Daris the excess value is 13.85
and the unsubtracted moment coefficient is 16.85, which look like
different distributions.

``` r

fdc <- flow_duration(q)
plot(fdc)
```

![Flow-duration
curve](analysing-an-irregular-qanat-record_files/figure-html/unnamed-chunk-4-1.png)

``` r

fdc_quantile(fdc, c(0.05, 0.50, 0.95))
#> [1] 120.07050 105.75965  90.87874
```

## 3. Ask whether it is changing — carefully

The conventional answer:

``` r

falaj_trend(q)
#>     n        tau         z       p_value slope_per_year  slope_lcl  slope_ucl
#> 1 420 -0.7338788 -22.46608 8.912878e-112     -0.8240774 -0.8640112 -0.7867008
#>   total_change    years conf
#> 1    -28.84327 35.00068 0.95
```

Now the same question allowing for the fact that consecutive gaugings
are not independent. A falaj drains an aquifer slowly, so this month’s
flow is largely last month’s continuing:

``` r

mk_hamed_rao(q$q_ls)
#>     n        lag1 n_signif_lags variance_inflation   z_naive p_naive
#> 1 420 -0.01502742             4          0.9668635 -22.46608       0
#>   z_corrected p_corrected
#> 1   -22.84781           0
```

Compare `p_naive` with `p_corrected`. On real falaj Daris data the
`variance_inflation` is 5.7 and the p-value moves from 0.0003 to 0.13 —
the difference between a published finding and none.

An honest interval for the slope:

``` r

block_bootstrap_slope(q$q_ls, block = 12, R = 300, seed = 1)
#>         slope         lcl         ucl block   R conf                type
#> 1 -0.06883836 -0.07159994 -0.06565663    12 300 0.95 confidence interval
```

This resamples blocks of the **detrended residuals** and adds the trend
back. Block-resampling the series itself is the obvious thing to do and
it is wrong: blocks return in random order, which destroys the trend, so
the quantiles describe the slope under the null of no trend. Pass
`null = TRUE` if that is what you want.

## 4. Step, or trend?

A monotonic test cannot tell a slow slide from one sudden drop. Both
make it significant; they mean entirely different things.

``` r

changepoint_test(q$q_ls, q$date)
#>     n pettitt_k      p_value index changepoint median_before median_after
#> 1 420     41769 1.217023e-61   215  2007-11-17      112.9467     98.16574
#>   pct_change mk_z_before  mk_p_before mk_z_after   mk_p_after
#> 1  -13.08667   -11.12217 9.786412e-29  -11.27883 1.669578e-29
```

Read `pct_change` together with `mk_p_before` and `mk_p_after`. If the
segments show no trend and the step is large, the record is a step — and
on falaj Daris that is exactly the answer: a 38% drop in September 1999
with discharge *rising* on both sides of it.

## 5. Only now, death time

``` r

sens <- discharge_sensitivity(q, sim$levels, by = "borehole")
sens
#>       method sensitivity sens_lcl sens_ucl  n r_squared
#> 1 regression    8.244511 7.766949 8.722074 36 0.9731203
```

`by = "borehole"` converts each site’s levels to anomalies about its own
mean before averaging. Without it, raw elevations from boreholes at
different ground levels are averaged together, and the result is biased
— on the real twelve-borehole panel, by a factor of 2.8.

``` r

rate <- mean(gwl_trend(sim$levels, by = "borehole")$drawdown_m_per_year)
current <- mean(tail(q$q_ls, 36))
death_time(current, sens$sensitivity, rate, from_year = 2020)
#>   drawdown_to_death    years years_lcl years_ucl year_of_death
#> 1          11.21648 112.0519        NA        NA      2132.052
```

**Check the changepoint result before quoting this.**
[`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md)
extrapolates a steady drawdown. If the record is a step, there is no
steady drawdown to extrapolate and the answer has no support.

## 6. Bringing in rainfall or flood

``` r

set.seed(7)
flood <- data.frame(
  date      = seq(min(q$date), max(q$date), by = "day"),
  flood_m3d = rgamma(as.integer(diff(range(q$date))) + 1, 0.02, 1e-5)
)
qf <- antecedent_recharge(q, flood, "flood_m3d",
                          windows = c(3, 15, 45), prefix = "flood")
head(qf[, c("date", "q_ls", "flood_3d", "flood_3d_cov", "flood_45d")])
#>         date     q_ls     flood_3d flood_3d_cov flood_45d
#> 1 1990-01-01 123.1838 8.260496e+04    0.3333333 82604.962
#> 2 1990-02-01 114.1180 1.823890e-01    1.0000000 87064.346
#> 3 1990-03-03 120.2600 5.675247e-10    1.0000000 20503.542
#> 4 1990-04-03 117.4234 1.842391e-02    1.0000000  1954.512
#> 5 1990-05-03 123.2859 4.616032e+01    1.0000000  5342.187
#> 6 1990-06-03 119.8772 2.328306e-10    1.0000000  2310.428
```

Each window carries a `_cov` column giving the fraction of it the source
record actually covers. A half-covered window totals low; without the
coverage column that is indistinguishable from a dry spell.

## In short

1.  [`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)
    before anything.
2.  [`falaj_summary()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_summary.md)
    and
    [`flow_duration()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/flow_duration.md)
    to describe.
3.  [`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md),
    then
    [`mk_hamed_rao()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md)
    to see whether it survives.
4.  [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
    to ask whether it is a step at all.
5.  `discharge_sensitivity(by = ...)` and
    [`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md)
    last, and only if step four says the decline is a trend.
