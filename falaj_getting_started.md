# Getting Started with the falaj R Package

**Version:** 0.3.0 **Data and Methods for the Study of Omani Aflāj**
**Authors:** Ziyana Al-Rawahi and Ali Al-Timimi

------------------------------------------------------------------------

## Who this guide is for

You study a falaj, or a qanat, or any gravity-fed gallery that drains an
aquifer. You have some records — perhaps only a sheaf of discharge
gaugings from the ministry, perhaps a great deal more. You want to know
what can be done with them.

The guide is organised around that question. After installation, **every
section begins with the data you hold and tells you what you can do with
it.** Start at the section that matches your records and stop when you
run out of data. Section 5 assumes nothing but a discharge record, which
is the one record the water ministries hold for essentially every falaj,
and it is by itself the longest section in the guide.

The guide also runs in the other direction. If a section describes an
analysis you want but you lack one input, that input is a concrete thing
to request from the ministry that holds it. Section 14 collects those
requests.

No Git or command-line experience is needed. Every command below was
executed against falaj 0.3.0 and the outputs shown are the real ones.

------------------------------------------------------------------------

## Contents

1.  [What you need](#id_1-what-you-need)
2.  [Installing the package](#id_2-installing-the-package)
3.  [Checking that it works](#id_3-checking-that-it-works)
4.  [Start here: what data do you
    have?](#id_4-start-here-what-data-do-you-have)
5.  [You have a falaj discharge
    record](#id_5-you-have-a-falaj-discharge-record)
6.  [You also have wadi flood
    records](#id_6-you-also-have-wadi-flood-records)
7.  [You also have rain gauge
    records](#id_7-you-also-have-rain-gauge-records)
8.  [You also have borehole water
    levels](#id_8-you-also-have-borehole-water-levels)
9.  [You also have water chemistry](#id_9-you-also-have-water-chemistry)
10. [You also have satellite
    rainfall](#id_10-you-also-have-satellite-rainfall)
11. [You have no data yet](#id_11-you-have-no-data-yet)
12. [Using your own data](#id_12-using-your-own-data)
13. [Saving results](#id_13-saving-results)
14. [What to ask your ministry
    for](#id_14-what-to-ask-your-ministry-for)
15. [Troubleshooting](#id_15-troubleshooting)
16. [Data provenance and citation](#id_16-data-provenance-and-citation)

------------------------------------------------------------------------

## 1. What you need

Install **R** (version 4.1 or later) and **RStudio**. Both are free.

- R: <https://cran.r-project.org/>
- RStudio Desktop: <https://posit.co/download/rstudio-desktop/>

Install R first, then RStudio. RStudio finds R automatically.

An internet connection is needed for installation. Once installed, the
bundled data and ordinary local analyses work offline.

Type the commands below into the **Console** pane in RStudio, or save
them in an R script (`.R`) so your work can be repeated. When copying a
command, do not include the console’s `>` prompt.

If you have never used R: a command is a line you type followed by
Enter. A `#` begins a comment, which R ignores. `<-` stores a result
under a name, so `x <- 5` means “let x be 5”. Nothing you type in the
Console can damage your data files.

## 2. Installing the package

`falaj` is distributed through GitHub rather than CRAN, so one helper
package is needed first. Install it once:

``` r

install.packages("remotes")
```

Then install `falaj`:

``` r

remotes::install_github("ali-altimimi-phd/falaj")
```

To install the worked vignettes as well:

``` r

remotes::install_github(
  "ali-altimimi-phd/falaj",
  dependencies    = TRUE,
  build_vignettes = TRUE
)
```

Vignette building needs Pandoc, which RStudio normally supplies. If the
vignette build fails, install without it — nothing in this guide
requires vignettes.

A public repository needs no GitHub account. A private repository needs
authorised access and a credential; see
[Troubleshooting](#id_15-troubleshooting).

Installation is needed once per R library, and again when you update.
[`library(falaj)`](https://github.com/ziyana-alrawahi-phd/falaj) is
needed in every new R session.

## 3. Checking that it works

``` r

library(falaj)
packageVersion("falaj")
```

This guide describes **0.3.0**. To see what is inside:

``` r

help(package = "falaj")       # all help pages
ls("package:falaj")           # all 41 functions
data(package = "falaj")       # all 20 datasets
```

Help for any single function or dataset:

``` r

?falaj_summary
?recession_constant
?daris_q
```

The bundled datasets come from falaj Daris and its catchment at Nizwa.
They are there so that every function has a worked example you can run
before touching your own records.

| Category | Datasets |
|----|----|
| Falaj discharge | `daris_q`, `tanuf_q`, `khatmain_q` |
| Wadi flood | `abyadh_flood`, `tanuf_flood`, `abyadh_flood_annual` |
| Rainfall | `rain_sayq`, `rain_nizwa`, `rain_mudayfy` |
| Groundwater | `boreholes`, `borehole_recession` |
| Recharge infrastructure | `dams`, `tanuf_dam` |
| Annual totals and water balance | `daris_annual`, `water_balance` |
| Site register | `sites` |
| Water quality | `wq_nizwa`, `wq_jabal_akhdar`, `wq_standards`, `iwqi_ratings` |

------------------------------------------------------------------------

## 4. Start here: what data do you have?

Find your records in the left column. Each section stands alone; you do
not need the ones above it except Section 5, which everything else
builds on.

| What you hold | Go to | What it gives you |
|----|----|----|
| Falaj discharge gaugings, however irregular | [§5](#id_5-you-have-a-falaj-discharge-record) | Descriptive statistics, flow-duration curve, trend tested properly, step detection, **aquifer storage and transmissivity, and the falaj’s contributing length** |
| Wadi flood or runoff records | [§6](#id_6-you-also-have-wadi-flood-records) | Links discharge to recharge events; channel recharge; transmission loss between two gauges |
| Rain gauge records | [§7](#id_7-you-also-have-rain-gauge-records) | Effective (recharge-producing) rainfall; chloride mass-balance recharge |
| Borehole water levels | [§8](#id_8-you-also-have-borehole-water-levels) | Basin drawdown; how much discharge is lost per metre of water table; time to failure |
| Major-ion water chemistry | [§9](#id_9-you-also-have-water-chemistry) | Nine irrigation indices with classes, Richards and Piper diagrams, Gibbs field, drinking and irrigation water quality indices |
| Satellite rainfall (NASA POWER) | [§10](#id_10-you-also-have-satellite-rainfall) | Grid-resolution check; honest gauge-versus-satellite bias |
| None yet | [§11](#id_11-you-have-no-data-yet) | A simulated falaj to learn the whole workflow on |

Throughout, boxes marked **Trap** flag a mistake that produces a
plausible but wrong number. They are the main reason this guide is
longer than a list of function names.

------------------------------------------------------------------------

## 5. You have a falaj discharge record

This is the minimum, and it is enough for sixteen of the package’s
forty-one functions. The examples use `daris_q`, 446 gaugings of falaj
Daris between 1982 and 2020. Substitute your own record once you reach
[Section 12](#id_12-using-your-own-data).

### 5.1 Load and check the record

``` r

library(falaj)
data("daris_q", package = "falaj")
str(validate_discharge(daris_q))
```

    Classes 'tbl_df', 'tbl' and 'data.frame':   446 obs. of  9 variables:
     $ site_id : chr  "EA546021AB" "EA546021AB" ...
     $ local_id: chr  "DARIS AT NIZWA" "DARIS AT NIZWA" ...
     $ easting : num  556200 556200 ...
     $ northing: num  2540100 2540100 ...
     $ date    : Date, format: "1982-03-02" "1982-04-10" ...
     $ q_m3s   : num  1.254 0.946 0.735 1.361 1.08 ...
     $ q_ls    : num  1254 946 735 1361 1080 ...
     $ ec      : num  NA NA NA NA NA 495 NA 460 410 NA ...
     $ source  : chr  "Gov" "Gov" "Gov" "Gov" ...

[`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)
checks units, ranges and duplicate dates and stops with a readable
message if something is wrong. Run it on your own data before anything
else.

These are **gaugings**, not a continuous daily series. The gaps are real
and the package never fills them silently.

### 5.2 Describe the record

``` r

falaj_summary(daris_q, seed = 1)
```

        n min  q1 median     mean  q3  max iqr       sd   cv_pct skewness kurtosis
    1 446  29 121  238.5 298.3996 350 2160 229 278.0211 93.17075 3.050033 13.85203
      median_lcl median_ucl conf
    1        217        261 0.95

A coefficient of variation of 93% and a skewness of 3.05 say what every
falaj record says: the distribution is strongly right-skewed, a few
flood-fed gaugings dominate the mean, and **the median is the honest
summary**. The confidence interval around the median is a bootstrap
interval; `seed` makes it reproducible.

### 5.3 Flow-duration curve

``` r

fdc <- flow_duration(daris_q)
plot(fdc)
fdc_quantile(fdc, c(0.5, 0.9, 0.95))
```

    [1] 238.5  68.0  51.7

Read these as: the falaj exceeds 238.5 L/s half the time, 68 L/s nine
tenths of the time, and 51.7 L/s in all but the driest 5% of gaugings.
Q95 is the usual design figure for how much water the community can
actually rely on.

> **Trap.** These quantiles are over *gaugings*, not over days. If your
> record is sampled more often in wet periods, the curve is biased wet.
> Check your sampling before quoting a design flow.

### 5.4 Trend — and why the first answer is usually wrong

``` r

falaj_trend(daris_q)
```

        n        tau         z      p_value slope_per_year slope_lcl slope_ucl
    1 446 -0.1153286 -3.634822 0.0002781726      -2.537194 -4.004896 -1.125230
      total_change    years conf
    1    -97.29904 38.34908 0.95

A Mann-Kendall test and a Theil-Sen slope: the falaj appears to be
losing 2.54 L/s every year, 97 L/s over the record, at p = 0.0003.

That p-value is wrong, because Mann-Kendall assumes each observation is
independent and consecutive monthly gaugings of a falaj are nothing of
the sort. Check:

``` r

mk_hamed_rao(daris_q$q_ls)
```

        n     lag1 n_signif_lags variance_inflation  z_naive      p_naive
    1 446 0.756804            69           5.680785 -3.634822 0.0002781726
      z_corrected p_corrected
    1   -1.525032   0.1272511

Lag-1 autocorrelation is 0.76 and the true variance of the test
statistic is **5.7 times** what Mann-Kendall assumed. Corrected, p goes
from 0.0003 to 0.13 — **not significant**. The apparent trend does not
survive contact with the serial correlation in the data.

A confidence interval for the slope that respects the same problem:

``` r

block_bootstrap_slope(daris_q$q_ls, block = 12, R = 1000, seed = 1)
```

           slope        lcl        ucl block    R conf              type
    1 -0.2186495 -0.5111819 0.08188416    12 1000 0.95 confidence interval

The interval includes zero, agreeing with the corrected test.

> **Trap.**
> [`block_bootstrap_slope()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/block_bootstrap_slope.md)
> works on a plain vector, so its slope is **per observation**, not per
> year. The same is true of
> [`sen_slope_index()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/sen_slope_index.md),
> the bare Theil-Sen estimator used inside it:
> `sen_slope_index(daris_q$q_ls)` returns −0.2186. Multiply by about
> 11.6 gaugings a year and you recover the −2.54 L/s/yr that
> [`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md)
> reports. Do not quote the two as though they were the same quantity.

### 5.5 Is it a trend, or a step?

A monotonic trend is only one way a falaj can decline. Test for an
abrupt change before you accept a gradual one:

``` r

changepoint_test(daris_q$q_ls, dates = daris_q$date)
```

        n pettitt_k      p_value index changepoint median_before median_after
    1 446     19300 2.425456e-11   198  1999-09-28         321.5          199
      pct_change mk_z_before  mk_p_before mk_z_after   mk_p_after
    1  -38.10264    3.474807 0.0005112206   3.543673 0.0003945947

This is a different story from Section 5.4. Falaj Daris did not drift
downward: it **stepped down by 38% in September 1999** and the step is
overwhelming (p = 2 × 10⁻¹¹). Note the last four columns — within each
period the falaj is *rising*, significantly, on both sides of the step.

A gradual decline and a sudden one call for completely different
responses. A step points at an event — a tunnel collapse, a desilting, a
new well field, a dam — and the first thing to do after seeing one is to
ask the ministry what happened in that month.

### 5.6 Aquifer properties from the discharge record alone

This is the part with no equivalent elsewhere. Parks and Smith (1983)
showed that falaj flow in wadi gravels recedes exponentially, and that
the rate of recession is set by the aquifer, not by the falaj. So the
discharge record *is* an aquifer test — one you already have, for a test
nobody has to pay for.

If you want to see the limbs themselves before fitting anything — to
check that they look like recessions, or to tighten the filters — use
the lower-level function:

``` r

head(recession_segments(daris_q, min_n = 4, min_drop = 0.3), 4)
```

      segment      start        end n span_days q_start q_end drop_frac
    1       1 1982-05-03 1983-03-05 8       306    1361   298 0.7810434
    2       2 1983-08-21 1984-06-23 8       307     444   118 0.7342342
    3       3 1984-09-22 1985-04-16 7       206     235    81 0.6553191
    4       4 1985-05-08 1985-07-29 4        82     400    80 0.8000000

Here `min_drop = 0.3` keeps only limbs that fell by at least 30%, which
removes the shallow ones where a small recharge event would dominate the
fit. `attr(seg, "coverage")` reports what fraction of your gaugings
survived.

Then fit:

``` r

rec <- recession_constant(daris_q, min_n = 3)
rec
```

    Falaj recession analysis (Parks & Smith 1983)
      62 recession limbs, covering 64% of the gauging record
      median limb: 4 gaugings over 91 days

    Recession constant kappa (days):
          set  n  min   q25 median   q75   max
          all 62 44.2 89.67  122.9 179.4 432.3
     resolved 27 44.2 86.81  114.6 166.8 432.3

      'resolved' = R-squared >= 0.90 and at least 4 gaugings
      kappa is an UPPER bound: recharge during a limb flattens the fall.

Sixty-two falling limbs, covering nearly two thirds of the record, with
a median decay constant of 123 days. `plot(rec)` shows the spread
against limb length.

Now convert that into aquifer properties. The relation is κ = 4R²S /
(π²T), where R is the distance from the falaj to the edge of the wadi
aquifer, S the storage coefficient and T the transmissivity. R is
normally the least certain, so sweep it:

``` r

aquifer_from_recession(kappa = 123, half_width = c(800, 1200, 2000),
                       transmissivity = 400)
```

      half_width kappa_days     s_over_t transmissivity    storage
    1        800        123 4.742036e-04            400 0.18968146
    2       1200        123 2.107572e-04            400 0.08430287
    3       2000        123 7.587258e-05            400 0.03034903

A 1992 pumping test gave the wadi al-Abyadh aquifer T = 400 m²/day and S
= 0.01. The recession says S must be between 0.03 and 0.19 — **three to
nineteen times larger**. Either the pumping test’s storage coefficient
is an early-time value rather than a long-term specific yield, which is
common in unconfined gravels, or the wadi is far wider than assumed.
Either way the discharge record has told you something no one measured.

You can also recover the **contributing length** — the part of the
tunnel actually draining the aquifer, as against the section merely
carrying water to the village. It cannot be measured without entering
the falaj:

``` r

contributing_length(q0 = 300 * 86.4, half_width = 1000,
                    transmissivity = 400, wt_slope = 0.01)
```

    [1] 2031

About 2 km of active gallery behind a 300 L/s peak. (`q0` is in m³/day;
multiply litres per second by 86.4.)

> **Trap.** κ from an irregular record is an **upper bound**. Recharge
> arriving mid-limb flattens the fall, and a falaj fed by continuous
> mountain-front baseflow never reaches pure drainage. Report the
> distribution, not one number, and treat a derived storage as a
> ceiling.

### 5.7 Hydrological years and seasons

``` r

table(hydro_year(daris_q$date, origin_month = 10))
table(hydro_season(daris_q$date))
```

    1982 1983 1984 1985 1986
       7    8    9   12   12

          Winter Interpluvial1       Khareef Interpluvial2
             151            83           142            70 

`origin_month` sets where your hydrological year begins;
[`hydro_season()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_season.md)
takes a `seasons` list you can redefine for your own region. Both return
labels you can group by.

------------------------------------------------------------------------

## 6. You also have wadi flood records

A falaj in wadi gravels is recharged chiefly by flood water infiltrating
through the channel. If the ministry gauges the wadi, you can connect
each discharge observation to the recharge that preceded it.

The bundled `abyadh_flood` is a daily flood-volume series for wadi
al-Abyadh. The flood record begins in 1984, after the falaj record, so
the examples use gaugings from 1985 onward.

``` r

dq <- daris_q[daris_q$date >= as.Date("1985-01-01"), ]

head(antecedent_recharge(dq, abyadh_flood, "flood_m3d",
                         windows = c(10, 30))[, c("date", "q_ls",
     "flood_m3d_10d", "flood_m3d_30d")], 4)
```

             date q_ls flood_m3d_10d flood_m3d_30d
    27 1985-01-28  109             0             0
    28 1985-02-27   96             0             0
    29 1985-03-19   85             0             0
    30 1985-04-16   81             0        141670

Each gauging now carries the flood volume in the preceding 10 and 30
days. That April gauging follows 141,670 m³ of flood within a month but
nothing in the previous ten days — exactly the lag structure you want to
model. Add as many windows as you like; the default is 3, 10, 21, 30 and
45 days. Companion columns ending `_cov` report what fraction of each
window actually had data, so you never mistake “no flood” for “no
record”.

Two related framings:

``` r

head(interval_total(dq, abyadh_flood, "flood_m3d")[, c("date", "q_ls",
     "flood_m3d_interval", "flood_m3d_interval_days")], 4)
```

             date q_ls flood_m3d_interval flood_m3d_interval_days
    27 1985-01-28  109                 NA                      NA
    28 1985-02-27   96                  0                      30
    29 1985-03-19   85                  0                      20
    30 1985-04-16   81             141670                      28

[`interval_total()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/interval_total.md)
sums everything between *consecutive gaugings* rather than over a fixed
window — the right choice when sampling is irregular, because it has no
arbitrary window length.

``` r

head(days_since_event(dq, abyadh_flood, "flood_m3d", threshold = 1000), 4)
```

    [1] NA NA NA 16

How long since the last flood above a threshold. `NA` means no
qualifying event had yet occurred in the record.

### Transmission loss between two gauges

Where a wadi is gauged upstream and downstream, the difference is water
lost to the bed — which is to say, recharge.

``` r

tl <- transmission_loss(tanuf_flood, abyadh_flood, "flood_m3d")
f  <- tl[!is.na(tl$loss) & tl$upstream > 0, ]
c(flowing_days = nrow(f), total_loss_m3 = round(sum(f$loss)),
  median_loss_m3d = round(median(f$loss)))
```

       flowing_days   total_loss_m3 median_loss_m3d
                 64         9595325           64454 

Then convert loss to recharge with an infiltration fraction:

``` r

channel_recharge(9595325, fraction = 0.75)
```

    [1] 7196494

> **Trap.** A reach balance is only a transmission loss if nothing else
> enters or leaves between the gauges. On this reach a recharge dam sits
> between the two, so the figure mixes true bed loss, ungauged tributary
> inflow and change in dam storage. Check your reach on a map before
> calling the difference “recharge”. The `fraction` argument is a
> judgement, not a measurement — state the value you used.

If you need a regular daily grid (for plotting, or to join series):

``` r

head(daily_axis(as.Date("2000-01-01"), as.Date("2000-01-05")))
```

            date
    1 2000-01-01
    2 2000-01-02
    3 2000-01-03
    4 2000-01-04
    5 2000-01-05

[`align_to_daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/align_to_daily_axis.md)
places an irregular record on that grid without interpolating — gaps
stay `NA`.

------------------------------------------------------------------------

## 7. You also have rain gauge records

``` r

head(effective_precip(rain_mudayfy, rain_col = "rain_mm", threshold = 20), 4)
```

      year effective_mm total_mm n_days
    1 1996            0    104.3      0
    2 1997          301    495.8      8
    3 1998          128    355.0      4
    4 1999            0     31.8      0

In an arid catchment most rain evaporates; only intense days generate
runoff and recharge.
[`effective_precip()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/effective_precip.md)
totals the rain on days above a threshold. At Mudayfy in 1997, 301 mm of
the 495.8 mm annual total fell on just 8 days — and 1996 and 1999
produced no qualifying day at all. That is the difference between annual
rainfall and rainfall that matters, and it is why annual totals
correlate so poorly with falaj discharge.

Choose `threshold` for your own catchment and say what you chose.

If you have chloride in rainfall and in groundwater, the chloride mass
balance gives a recharge depth:

``` r

cmb_recharge(rainfall_mm = 150, cl_rain = 3, cl_groundwater = 150)
```

    [1] 3

3 mm of the 150 mm reaches the water table — 2%, a plausible arid-zone
figure. The method assumes chloride is conservative and that there is no
chloride source other than rainfall; near irrigation return flow or
sabkha both assumptions fail.

------------------------------------------------------------------------

## 8. You also have borehole water levels

``` r

gwl_trend(boreholes, by = "borehole")
```

      borehole   n slope_m_per_year  slope_lcl    slope_ucl  r_squared    years
    1  NSA-15A 490      -0.06447149 -0.1199223 -0.009020722 0.01058117 38.22313
    2  NSA-16B 485      -0.14541655 -0.2013670 -0.089466092 0.05122835 38.22313
    3   NTF-06 431      -0.18818874 -0.2246448 -0.151732641 0.19352266 28.68172
    4   NTF-07 434      -0.24688792 -0.2918256 -0.201950202 0.21254568 28.50650
    5   NTF-08 435      -0.24592227 -0.2899260 -0.201918580 0.21792437 28.50650
    6    NTF-5 433      -0.18532920 -0.2178664 -0.152791965 0.22528405 28.70089
    ...

Every borehole is falling, between 0.06 and 0.25 m a year.

> **Trap — the most expensive one in the package.** Omit `by` and the
> function pools all boreholes into one regression. Boreholes sit at
> different elevations and enter the record in different years, so the
> pooled average is dominated by *which* boreholes were being measured
> rather than by the water table. Always pass `by`. The same applies to
> [`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md),
> where pooling changes the answer by a factor of nearly three.

How much discharge does the falaj lose per metre of water table?

``` r

discharge_sensitivity(daris_q, boreholes, by = "borehole")
```

          method sensitivity sens_lcl sens_ucl  n r_squared
    1 regression    47.58342 38.18266 56.98417 38 0.7453686

47.6 L/s for every metre the water table falls, with 75% of the variance
explained — a strong and directly useful relationship.

Combine the two for a time to failure:

``` r

death_time(current_q = 186, sensitivity = 47.58,
           drawdown_rate = 0.1896, from_year = 2021)
```

      drawdown_to_death    years years_lcl years_ucl year_of_death
    1          3.909206 20.61817        NA        NA      2041.618

A further 3.9 m of drawdown, about 21 years, reaching zero around 2042.

> **Trap.** This extrapolates a straight line. Falaj Daris does not
> decline in a straight line — Section 5.5 showed it stepped. Run
> [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
> first; if there is a step, a linear extrapolation is not a forecast.
> Report the method and a range, never a single date.

------------------------------------------------------------------------

## 9. You also have water chemistry

Nine functions, and the largest single gain from one round of laboratory
analysis. All of them run on a single sample.

### Units first

``` r

round(c(ca = as_meq(48.98, "ca"), mg = as_meq(27.34, "mg"),
        na = as_meq(19.68, "na")), 3)
```

       ca    mg    na
    2.444 2.250 0.856 

> **Trap.**
> [`irrigation_indices()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md)
> and
> [`piper_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/piper_data.md)
> expect **milliequivalents per litre**, not mg/L. A laboratory sheet is
> almost always in mg/L. Convert first with
> [`as_meq()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/as_meq.md),
> one ion at a time, or every index will be wrong by a different factor.
> [`eq_weights()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/eq_weights.md)
> lists the equivalent weights used.

``` r

ch <- data.frame(ca   = as_meq(48.98, "ca"), mg  = as_meq(27.34, "mg"),
                 na   = as_meq(19.68, "na"), k   = as_meq(3.79,  "k"),
                 hco3 = as_meq(240,   "hco3"), cl = as_meq(26.29, "cl"),
                 so4  = as_meq(26.59, "so4"))
```

### Irrigation suitability

``` r

irrigation_indices(ch)
```

        sar na_pct    rsc    ssp  rsbc     pi    ps    ki     mh
    1 0.559 16.876 -0.761 15.159 1.489 51.158 1.018 0.182 47.928

Sodium adsorption ratio, sodium percentage, residual sodium carbonate,
soluble sodium percentage, residual sodium bicarbonate, permeability
index, potential salinity, Kelly’s ratio and magnesium hazard. Then the
verdicts:

``` r

irrigation_class(irrigation_indices(ch))
```

      na_pct_class ssp_class rsc_class ki_class mh_class pi_class
    1    Excellent Excellent      Good Suitable Suitable Class II

``` r

richards_class(ec = 564, sar = 1.3)
```

       ec sar c_class s_class class suitability
    1 564 1.3      C2      S1 C2-S1        Good

The US Salinity Laboratory classification: medium salinity, low sodium.

### Water type and origin

``` r

piper_data(ch)
```

        ca_pct mg_pct  nak_pct hco3_pct  so4_pct   cl_pct     cat_x     cat_y
    1 43.28418  39.84 16.87582 75.22889 10.58836 14.18275 0.3679582 0.3450245
           an_x       an_y     dia_x     dia_y water_type
    1 0.1947693 0.09169787 0.7813637 0.6513739 mixed-HCO3

Percentages plus plotting coordinates for a Piper trilinear diagram, and
the water type named.
[`gibbs_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gibbs_data.md)
asks where the chemistry comes from:

``` r

gibbs_data(data.frame(tds = 345, na = 19.68, ca = 48.98,
                      cl = 26.29, hco3 = 240))
```

      tds  na_ratio   cl_ratio                     field
    1 345 0.2866298 0.09872695 Rock weathering dominance

Rock weathering, rather than evaporation or precipitation — the
signature of water that has moved through carbonate rock, which is what
a Jabal Akhdar falaj should show.

### Composite indices

``` r

head(dwqi(wq_nizwa, wq_standards$is_10500_desirable), 4)
```

      n_used      wqi        class
    1      7 56.18833 Good quality
    2      7 57.46242 Good quality
    3      7 59.25664 Good quality
    4      7 45.44636    Excellent

Four standards ship with the package — `omani_8_2006`, `who_2011`,
`md_145_1993` and `is_10500_desirable`. Name the one you used in any
result.

``` r

iwqi(ec = 564, sar = 1.3, cl = 26.29, b = 0.1,
     no3_n = 1.48, hco3 = 3.93, ph = 7.8)
```

      g1 g2 g3 g4 g5 n_trace iwqi              class
    1 15  8  9  0  3       0   35 Medium suitability

The irrigation water quality index with its five group scores.
`n_trace = 0` records that no trace elements were supplied; supplying
them through `trace` raises the score. **The index is not comparable
between samples measured on different suites** — always report
`n_trace`.

------------------------------------------------------------------------

## 10. You also have satellite rainfall

Before using a satellite product as a substitute for a gauge, check
whether your sites are even distinguishable in it:

``` r

grid_resolution_check(lon = c(57.65, 57.53), lat = c(23.07, 22.93),
                      resolution = 0.5,
                      labels = c("Sayq", "Mudayfy"))
```

        label   lon   lat cell_x cell_y   cell shares_cell
    1    Sayq 57.65 23.07    115     46 115_46       FALSE
    2 Mudayfy 57.53 22.93    115     45 115_45       FALSE

`shares_cell` is the thing to look at. If two of your stations fall in
one cell, the product returns the *same numbers* for both and any
analysis treating them as independent is using one series twice.

> **Trap.** A `FALSE` here is necessary, not sufficient. These two
> stations are nominally in different cells yet NASA POWER returns
> identical precipitation for them on all 16,436 days — they are 14 km
> apart with 1,386 m of elevation between them. **Always compare the
> downloaded series as well**, with
> [`identical()`](https://rdrr.io/r/base/identical.html) or
> [`all.equal()`](https://rdrr.io/r/base/all.equal.html).

To read a downloaded POWER export and quantify its bias against a gauge:

``` r

power <- read_power("POWER_Point_Daily_19810101_20251231.csv")
gauge_satellite_bias(rain_mudayfy, power, by = "month")
```

These two need a file you have downloaded from
<https://power.larc.nasa.gov/data-access-viewer/>, so they are not run
here. No function in the package reaches the network.

**There is deliberately no `bias_correct()`.** It was tested on this
catchment and omitted: split-sample correction fitted on 1979–95 and
tested on 1996–2005 turned a 53% underestimate into a 43%
*over*estimate, and quantile mapping performed worse than no correction
at all. See
[`?gauge_satellite_bias`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md),
section “Why there is no bias_correct()”. If your product is finer, test
it the same way before trusting it.

------------------------------------------------------------------------

## 11. You have no data yet

Learn the whole workflow on a simulated falaj whose true answer is
known:

``` r

sim <- simulate_qanat(n_years = 20, seed = 42)
str(sim, max.level = 1)
```

    List of 4
     $ discharge:'data.frame':  240 obs. of  4 variables:
     $ levels   :'data.frame':  240 obs. of  3 variables:
     $ rain     :'data.frame':  7306 obs. of  2 variables:
     $ truth    :'data.frame':  1 obs. of  5 variables:

Discharge, water levels and rainfall — and `truth`, the parameters used
to build them, so you can check whether a method recovers what you know
is there.

``` r

falaj_trend(sim$discharge)
```

        n        tau         z      p_value slope_per_year  slope_lcl  slope_ucl
    1 240 -0.5773361 -13.31811 1.816581e-40     -0.8221324 -0.9134008 -0.7332302
      total_change years conf
    1    -16.44265    20  0.95

The simulated output satisfies
[`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)
exactly as a real record must, so every function in this guide can be
practised on it.

------------------------------------------------------------------------

## 12. Using your own data

Everything above works on any falaj. Here is how to get your own records
in.

### 12.1 Prepare a CSV

Create an RStudio project for your work (File → New Project) and save
your file in the project folder. The minimum is a date and a discharge:

``` csv
observation_date,discharge_l_s
2020-01-15,120
2020-03-10,115
2020-06-02,98
2020-10-20,105
2021-02-12,110
```

Rules that matter:

- ISO dates, `YYYY-MM-DD`.
- One observation per row, one consistent unit.
- **Missing is not zero.** Leave a missing discharge blank, never `0`.
- Do not interpolate to make the series regular. Every function here
  handles irregular sampling; filling gaps invents data and biases trend
  tests.
- Investigate duplicate dates, negatives and outliers rather than
  deleting them. Record the site, units, gauging method and source in
  your notes.

### 12.2 Import it

``` r

raw <- read.csv("my_falaj_discharge.csv", stringsAsFactors = FALSE)
raw$observation_date <- as.Date(raw$observation_date, format = "%Y-%m-%d")
str(raw)
```

If the file is elsewhere, `read.csv(file.choose())` opens a file
browser. For Excel:

``` r

install.packages("readxl")                               # once
raw <- as.data.frame(readxl::read_excel(file.choose()))
```

Check the dates after import — Excel may have converted them already.

### 12.3 Check before you analyse

``` r

stopifnot(inherits(raw$observation_date, "Date"))
stopifnot(is.numeric(raw$discharge_l_s))
stopifnot(!anyNA(raw$observation_date))
stopifnot(!anyDuplicated(raw$observation_date))
raw <- raw[order(raw$observation_date), ]
```

These stop on the first problem rather than letting it through silently.

### 12.4 Rename to the package’s columns

The functions default to a `date` column and a `q_ls` column in litres
per second. Confirm against the bundled record and your own help pages:

``` r

names(daris_q)
?daris_q
?validate_discharge
```

Then:

``` r

my_q <- data.frame(date = raw$observation_date,
                   q_ls = raw$discharge_l_s)
my_q$q_m3s <- my_q$q_ls / 1000        # if a function asks for m3/s
validate_discharge(my_q)
```

If your discharge is in m³/s, multiply by 1,000 for `q_ls`. If it is in
m³/day, divide by 86.4. Never copy metadata — site codes, coordinates,
elevations — from a bundled falaj into your own frame.

### 12.5 Merging two sources for one falaj

Ministry records often have gaps that an older study covers.
[`read_falaj_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_falaj_discharge.md)
merges two **files** — note it takes paths, not data frames — under an
asymmetric rule: the primary record always wins, and the secondary fills
only dates the primary does not cover.

``` r

merged <- read_falaj_discharge(
  primary   = "ministry_gaugings.csv",
  secondary = "older_study.csv",
  labels    = c("Ministry", "Thesis")
)
table(merged$source)
```

The `source` column records where every observation came from, so a
reviewer can see exactly which values are not the ministry’s. This is
how `daris_q` is built: 405 ministry gaugings plus 41 from al-Habsi
(1994) covering 1987–1992, where no ministry observation exists.

> **Trap.** Never merge symmetrically, and never average two sources for
> the same date. If both cover a date, one of them is authoritative and
> you must say which.

Alternatively, every function takes a column-name argument, so you can
keep your own names:

``` r

falaj_summary(raw, value_col = "discharge_l_s")
falaj_trend(raw, value_col = "discharge_l_s", date_col = "observation_date")
```

### 12.6 Then run Section 5

``` r

falaj_summary(my_q, seed = 1)
plot(flow_duration(my_q))
falaj_trend(my_q)
mk_hamed_rao(my_q$q_ls)
changepoint_test(my_q$q_ls, dates = my_q$date)
recession_constant(my_q, min_n = 3)
```

A short record will not support every estimator. Trend inference needs
years, and recession analysis needs enough falling limbs —
[`recession_constant()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_constant.md)
reports how many it found and what fraction of your record they cover.
If coverage is low, say so rather than quoting the median anyway.

------------------------------------------------------------------------

## 13. Saving results

``` r

dir.create("results", showWarnings = FALSE)

write.csv(falaj_summary(my_q, seed = 1), "results/summary.csv", row.names = FALSE)
write.csv(recession_constant(my_q)$segments, "results/recessions.csv", row.names = FALSE)

png("results/flow_duration.png", width = 1800, height = 1200, res = 200)
plot(flow_duration(my_q))
dev.off()

writeLines(capture.output(sessionInfo()), "results/session_info.txt")
```

[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) records the
R and package versions you used. Keep it with your results — it is what
makes the analysis reproducible a year later. Keep the input file and
the script too.

------------------------------------------------------------------------

## 14. What to ask your ministry for

Read this table in reverse: each row is an analysis you cannot currently
run, and the one record that would unlock it. This is the practical
reason to read a function’s help page before writing to the ministry —
it tells you precisely what to request.

| If you obtain | You can then run | Why it matters |
|----|----|----|
| **The falaj’s maintenance and desilting log** | Interpretation of [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md) | A step with no explanation is a mystery; with a dated maintenance record it becomes a cause. Needs no instrument — the log already exists. |
| **A survey of the wadi aquifer width** | [`aquifer_from_recession()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/aquifer_from_recession.md) | The one uncertain input. Without it, storage is a range over assumed widths; with it, a number. |
| **One pumping test, or the old one’s full report** | [`aquifer_from_recession()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/aquifer_from_recession.md) | Supplies T so the recession gives S directly, and lets you check the two against each other. |
| **One round of major-ion chemistry at the sharia** | All nine functions in [§9](#id_9-you-also-have-water-chemistry) | A single laboratory round unlocks the largest block of unused capability in the package. |
| **Wadi gauging upstream and downstream of a reach** | [`transmission_loss()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/transmission_loss.md), [`channel_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/channel_recharge.md) | Turns a flood record into a recharge estimate. |
| **Daily recharge-dam storage and overflow** | A closed reach balance | Without it a reach containing a dam cannot be balanced at all. |
| **Borehole levels near the falaj** | [§8](#id_8-you-also-have-borehole-water-levels) entire | Converts discharge decline into aquifer drawdown and a time to failure. |
| **The falaj’s long profile and invert level** | [`contributing_length()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/contributing_length.md) validation | Lets you test an inferred active length against the tunnel as built. |

None of these needs a new instrument or a field campaign. Every one is a
record that either already exists in a ministry file or costs a single
day’s work.

------------------------------------------------------------------------

## 15. Troubleshooting

- **`there is no package called 'remotes'`** — run
  `install.packages("remotes")`.
- **`Repository not found` or access denied** — check the owner and
  repository name, and whether it is private. For a private repository,
  install `gitcreds` and run `gitcreds::gitcreds_set()`, or set
  `GITHUB_PAT` securely. Never put a token in a shared script.
- **Dependency installation fails** — read the *first* error in the
  console, not the last. Source packages may need build tools: Rtools on
  Windows, Xcode command line tools on macOS.
- **Vignette building fails** — install without
  `build_vignettes = TRUE`; nothing in this guide needs them.
- **`could not find function`** — run
  [`library(falaj)`](https://github.com/ziyana-alrawahi-phd/falaj), then
  check `packageVersion("falaj")`. Functions in Section 5.6 need 0.3.0
  or later.
- **Your data fail
  [`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)**
  — read the message; it names the column and the row. Common causes are
  discharge in the wrong unit, dates imported as text, and zeros
  standing in for missing values.
- **An index looks absurd** — check units. In Section 9, mg/L passed
  where meq/L is expected is the usual cause.

To update:

``` r

# restart the R session first (Session -> Restart R)
remotes::install_github("ali-altimimi-phd/falaj")
```

To reproduce an exact revision, request the commit:

``` r

remotes::install_github("ali-altimimi-phd/falaj", ref = "bb2f507")
```

Record the version and commit you used in any publication. If repository
ownership transfers, install from the new address; the package name and
all commands stay the same.

------------------------------------------------------------------------

## 16. Data provenance and citation

The bundled data originate with Omani government agencies and with
doctoral and published research. `DATA-PROVENANCE.md` in the repository
gives the source, transformations and known limitations of every
dataset, including defects that were preserved rather than silently
corrected.

The MIT licence covers the package **source code**. Redistribution terms
for the underlying government datasets have not been separately
established. Do not assume that access to the repository grants any
right to redistribute the data.

``` r

citation("falaj")
```

Cite the original sources alongside the package:

Al-Rawahi, Z. and Houser, P. (2024) Preliminary evidence for the decline
in discharge at falaj Daris. *SQU Journal for Science* 29(1), 56–67.

al-Rawahi, Z.H. (2023) *The sustainability of an ancestral water
acquisition system: a study on falaj Daris, Nizwa, Oman*. PhD
dissertation, George Mason University.

al-Habsi, S.N. (1994) *Falaj Daris: the maximum utilisation of the
available groundwater in the Wadi Al-Abyadh Catchment in the Nizwa
Region, Sultanate of Oman*. Unpublished MS thesis, University of Wales,
Cardiff.

Methods implemented from:

Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow of aflaj
in Oman: a modelling study. *Journal of Hydrology* 65, 293–312. —
Section 5.6

Hamed, K.H. and Rao, A.R. (1998) A modified Mann-Kendall trend test for
autocorrelated data. *Journal of Hydrology* 204, 182–196. — Section 5.4

Pettitt, A.N. (1979) A non-parametric approach to the change-point
problem. *Applied Statistics* 28, 126–135. — Section 5.5

Şen, Z. (2008) *Wadi Hydrology*. CRC Press, ch. 5.3. — Section 6

Richards, L.A. (1954), Doneen (1964), Kelley (1951), Piper (1944), Gibbs
(1970), Al-Kalbani et al. (2016), Satyanarayana et al. (2017). — Section
9

------------------------------------------------------------------------

*Guide verified against falaj 0.3.0. Every command shown was executed
and the outputs are the actual returned values. Figures quoted for falaj
Daris are specific to that record and are not defaults for any other
falaj.*
