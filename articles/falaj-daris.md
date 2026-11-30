# Falaj Daris discharge: from ministry spreadsheet to summary statistics

``` r

library(falaj)
```

## The record

Falaj Daris is a Dāwūdī-type qanat at Nizwa, in the Dakhiliyah
governorate of Oman. Two mother wells at the foot of the Jebel Akhdar
massif tap the wadi al-Abyadh alluvial aquifer, and about 95% of what
they deliver irrigates the date palms of the Nizwa oasis.

``` r

str(daris_q)
#> Classes 'tbl_df', 'tbl' and 'data.frame':    446 obs. of  9 variables:
#>  $ site_id : chr  "EA546021AB" "EA546021AB" "EA546021AB" "EA546021AB" ...
#>  $ local_id: chr  "DARIS AT NIZWA" "DARIS AT NIZWA" "DARIS AT NIZWA" "DARIS AT NIZWA" ...
#>  $ easting : num  556200 556200 556200 556200 556200 ...
#>  $ northing: num  2540100 2540100 2540100 2540100 2540100 ...
#>  $ date    : Date, format: "1982-03-02" "1982-04-10" ...
#>  $ q_m3s   : num  1.254 0.946 0.735 1.361 1.08 ...
#>  $ q_ls    : num  1254 946 735 1361 1080 ...
#>  $ ec      : num  NA NA NA NA NA 495 NA 460 410 NA ...
#>  $ source  : chr  "Gov" "Gov" "Gov" "Gov" ...
range(daris_q$date)
#> [1] "1982-03-02" "2020-07-07"
```

The record is irregular. Gaugings average about one a month, but they
are not taken on a fixed date, and the ministry series contains no
observations at all through 1987 and 1988.

``` r

table(daris_q$source)
#> 
#>   Gov Habsi 
#>   405    41
```

The 41 `Habsi` rows are values recovered from a 1994 thesis, filling
dates the ministry record does not cover. Reading the ministry
spreadsheet alone yields 405 observations; the published analysis of
this falaj used 446. Keeping the `source` column means the distinction
stays visible rather than being buried in a merge.

## Descriptive statistics

``` r

s <- falaj_summary(daris_q, seed = 1)
s[, c("n", "min", "q1", "median", "mean", "q3", "max")]
#>     n min  q1 median     mean  q3  max
#> 1 446  29 121  238.5 298.3996 350 2160
```

The mean sits well above the median because the distribution is strongly
right-skewed: flood pulses lift discharge far above its usual level for
short periods.

``` r

s[, c("sd", "cv_pct", "skewness", "kurtosis")]
#>         sd   cv_pct skewness kurtosis
#> 1 278.0211 93.17075 3.050033 13.85203
```

A coefficient of variation above 90% is the headline fact about this
falaj. For that reason the median is reported with a bias-corrected and
accelerated bootstrap interval rather than as a bare point estimate.

``` r

s[, c("median", "median_lcl", "median_ucl")]
#>   median median_lcl median_ucl
#> 1  238.5        217        261
```

## What flow can actually be relied on

A median is a poor guide to what an irrigator can count on. The
flow-duration curve answers the operational question instead.

``` r

fdc <- flow_duration(daris_q)
fdc_quantile(fdc, c(0.5, 0.9, 0.95))
#> [1] 238.5  68.0  51.7
```

``` r

plot(fdc, ylab = "Discharge (L/s)")
```

![](falaj-daris_files/figure-html/unnamed-chunk-8-1.png)

Flow equalled or exceeded 95% of the time is about a fifth of the
median. Any allocation built on the median assumes water that is absent
one year in five.

## Hydrological calendar

Oman’s rain arrives from two unrelated systems — mid-latitude westerlies
in winter, and occasional incursions of the summer monsoon — so the year
is split accordingly, beginning in November.

``` r

table(hydro_season(daris_q$date))
#> 
#>        Winter Interpluvial1       Khareef Interpluvial2 
#>           151            83           142            70
length(unique(hydro_year(daris_q$date)))
#> [1] 39
```

## Trend

``` r

tr <- falaj_trend(daris_q)
tr[, c("n", "tau", "z", "p_value")]
#>     n        tau         z      p_value
#> 1 446 -0.1153286 -3.634822 0.0002781726
```

The Mann-Kendall test rejects a stable record. The slope is reported per
year, with its confidence interval:

``` r

tr[, c("slope_per_year", "slope_lcl", "slope_ucl", "years", "total_change")]
#>   slope_per_year slope_lcl slope_ucl    years total_change
#> 1      -2.537194 -4.004896  -1.12523 38.34908    -97.29904
```

This distinction matters. The slope is about −2.5 L/s **per year**;
expressed as a daily volume that is roughly 219,000 L/day, a figure that
is easy to mistake for the total decline. The decline over the whole
38-year record is the `total_change` column: about −97 L/s, or some 41%
of the median flow.

``` r

plot(daris_q$date, daris_q$q_ls, log = "y", pch = 20, cex = 0.5,
     xlab = "Year", ylab = "Discharge (L/s)")
abline(lm(q_ls ~ date, data = daris_q), col = "firebrick", lwd = 2)
```

![](falaj-daris_files/figure-html/unnamed-chunk-12-1.png)

## A caution on this trend

[`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md)
runs the standard Mann-Kendall test, which assumes observations are
independent. They are not: a single flood pulse raises several
successive gaugings. The p-value should therefore be read as a lower
bound, and the test takes no account of how much recharge preceded each
measurement. A defensible trend estimate for a falaj needs a variance
correction, a seasonal formulation, and adjustment for antecedent
recharge — for which
[`antecedent_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/antecedent_recharge.md)
supplies the covariates.

## Comparison with a differently-fed falaj

The package bundles a second, nearby falaj that is fed from the mountain
base rather than from the alluvial aquifer.

``` r

rbind(
  Daris = falaj_summary(daris_q, R = 200, seed = 1)[, c("n", "median", "cv_pct")],
  Tanuf = falaj_summary(tanuf_q, R = 200, seed = 1)[, c("n", "median", "cv_pct")]
)
#>         n median    cv_pct
#> Daris 446  238.5  93.17075
#> Tanuf 387   32.0 131.85510
```

Because the two share a catchment and almost the same period of record
but not their source of water, comparing their trends separates a
regional driver from one specific to the wadi al-Abyadh aquifer. Note
that `tanuf_q` records the gauging method, and that it is missing for a
third of its observations — worth checking before reading any trend in
that series.
