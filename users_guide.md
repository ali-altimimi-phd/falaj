# falaj: a user’s guide

**An R package for the study of aflāj and other qanats.**

Version 0.2.0 · Ziyana Al-Rawahi, PhD · Ali Al-Timimi, PhD

------------------------------------------------------------------------

## 1. What this package is

A falaj is a gravity-fed channel that taps groundwater and carries it,
without pumping, to where it is used. Oman has thousands of them.
Studying one means working with a particular kind of record: a discharge
series gauged by hand every few weeks for decades, a handful of
boreholes, a rain gauge that may be tens of kilometres away and at quite
the wrong elevation, and a wadi that flows a few days a year.

That record defeats most hydrological software, which expects continuous
instrumented series. `falaj` is built for what Omani aflāj records
actually look like.

**It is not specific to one falaj.** Falaj Daris at Nizwa is the worked
example throughout, because it is the system the authors know best and
the only one whose published results can be checked. But every function
takes data you supply. Nothing requires a dataset from this package, and
nothing assumes a Dāwūdī falaj, a particular aquifer, or Oman. A qanat
in Iran, a karez in Afghanistan or a foggara in Algeria has the same
shape of problem.

**It is not specific to one study either.** Where this package
implements a published method it says whose, and it carries a test that
reproduces a number from that paper. Where a method could not be made to
reproduce its source, or could not be shown to work on a real catchment,
it is not here — and the help page says why.

### What it deliberately does not do

- **No satellite rainfall correction.** NASA POWER was tested against
  all three gauges in this package before any code was written. Its
  half-degree cell cannot separate a mountain station at 1,986 m from a
  wadi-floor station at 600 m, and a bias correction fitted on one
  period fails on the next. The diagnostics ship; the correction does
  not.
- **No interpolation of discharge.** Filling the gaps in an irregular
  gauging record manufactures observations. The package aligns records
  to a common daily axis and reports coverage; it does not invent
  values.
- **No automatic statistics.** Nothing chooses a test for you. The
  functions that matter take an explicit argument and document the
  consequence.

------------------------------------------------------------------------

## 2. Installation

``` r

# install.packages("remotes")
remotes::install_github("ziyana-alrawahi-phd/falaj")
remotes::install_github("ziyana-alrawahi-phd/falaj", build_vignettes = TRUE)
```

R 4.1 or later. The package imports only `stats`, `utils` and
`graphics`. `boot` and `trend` are suggested and are needed by three
functions, which say so if they are missing.

``` r

library(falaj)
```

------------------------------------------------------------------------

## 3. The five-minute tour

``` r

# a synthetic qanat, so this runs anywhere
sim <- simulate_qanat(n_years = 30, seed = 1)

falaj_summary(sim$discharge)          # distribution, with a bootstrap median CI
plot(flow_duration(sim$discharge))    # flow-duration curve

falaj_trend(sim$discharge)            # Mann-Kendall and Theil-Sen
mk_hamed_rao(sim$discharge$q_ls)      # the same test, corrected for persistence
changepoint_test(sim$discharge$q_ls, sim$discharge$date)   # step, or trend?
```

That last pair is the heart of the package. Run them in that order on
any falaj record before quoting a decline.

------------------------------------------------------------------------

## 4. The functions, by task

### Getting your data in

| Function | What it does |
|----|----|
| [`read_falaj_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_falaj_discharge.md) | Read one or two discharge spreadsheets and merge them under a documented rule |
| [`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md) | Refuse a record whose units disagree, or whose discharge is non-positive |
| [`daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daily_axis.md) | Build a complete daily index with no gaps |
| [`align_to_daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/align_to_daily_axis.md) | Put an irregular record onto that index |
| [`hydro_year()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_year.md), [`hydro_season()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_season.md) | Group by hydrological year or season |
| [`read_power()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_power.md) | Read a NASA POWER daily export |

### Describing a discharge record

| Function | What it does |
|----|----|
| [`falaj_summary()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_summary.md) | n, quartiles, IQR, SD, CV, skewness, excess kurtosis, bootstrap median interval |
| [`flow_duration()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/flow_duration.md), [`fdc_quantile()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/fdc_quantile.md) | Flow-duration curve and its quantiles (Q95 and the rest) |
| [`plot()`](https://rdrr.io/r/graphics/plot.default.html) on a `falaj_fdc` | Draw the curve |

### Asking whether it is changing

| Function | What it does |
|----|----|
| [`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md) | Mann-Kendall and Theil-Sen, the conventional pair |
| [`mk_hamed_rao()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md) | The same test with the variance corrected for serial correlation |
| [`block_bootstrap_slope()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/block_bootstrap_slope.md) | A slope interval that does not assume independence |
| [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md) | Pettitt’s test, plus the trend on each side of the step |
| [`sen_slope_index()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/sen_slope_index.md) | The Theil-Sen slope on its own |

### Recharge and the wadi

| Function | What it does |
|----|----|
| [`antecedent_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/antecedent_recharge.md) | Rain or flood totals over windows before each observation, with coverage |
| [`interval_total()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/interval_total.md), [`days_since_event()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/days_since_event.md) | Totals between observations; time since the last event |
| [`transmission_loss()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/transmission_loss.md) | Difference two gauges along a reach |
| [`channel_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/channel_recharge.md) | Convert a reach loss to aquifer recharge |
| [`cmb_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/cmb_recharge.md) | Chloride mass balance |
| [`effective_precip()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/effective_precip.md) | Rainfall above a threshold, by year |

### Groundwater and the end of a falaj

| Function | What it does |
|----|----|
| [`gwl_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md) | Water-level trend, per borehole or pooled on anomalies |
| [`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md) | Discharge lost per metre of drawdown |
| [`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md) | Years until flow ceases, given a drawdown rate |
| [`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md) | Synthetic discharge and water levels, clearly labelled as such |

### Water quality

| Function | What it does |
|----|----|
| [`as_meq()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/as_meq.md), [`eq_weights()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/eq_weights.md) | mg/L to meq/L, which every ratio index needs |
| [`irrigation_indices()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md) | SAR, %Na, RSC, SSP, RSBC, PI, PS, KI, MH |
| [`irrigation_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_class.md), [`richards_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/richards_class.md) | Suitability classes; [`richards_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/richards_class.md) works on conductivity alone |
| [`iwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md), [`dwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md) | Irrigation and drinking indices (they run in opposite directions) |
| [`piper_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/piper_data.md), [`gibbs_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gibbs_data.md) | Piper and Gibbs coordinates and classification |

### Satellite rainfall

| Function | What it does |
|----|----|
| [`gauge_satellite_bias()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md) | Bias, ratio, RMSE, correlation, detection skill |
| [`grid_resolution_check()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/grid_resolution_check.md) | Warn when two points fall in one grid cell |

------------------------------------------------------------------------

## 5. Bringing your own falaj

Nothing above needs a dataset from this package. A worked example on a
falaj that is not Daris:

``` r

# your gauging record: a date and a discharge, however you read it in
mine <- data.frame(
  date  = as.Date(c("2015-03-11", "2015-04-08", "2015-05-13", "2015-06-10")),
  q_ls  = c(142, 131, 118, 109)
)
mine$q_m3s <- mine$q_ls / 1000

mine <- validate_discharge(mine)      # errors if the two unit columns disagree
falaj_summary(mine)
```

With a longer record you can ask the questions that matter:

``` r

falaj_trend(mine)                             # is it declining?
mk_hamed_rao(mine$q_ls)                       # does that survive persistence?
changepoint_test(mine$q_ls, mine$date)        # is it a step instead?
```

And with a rainfall or flood record alongside it:

``` r

mine <- antecedent_recharge(mine, my_flood_record, value_col = "flood_m3d",
                            windows = c(3, 7, 15, 45), prefix = "flood")
```

Each window gains a `_cov` column giving the fraction of that window the
source record actually covers. A window only half covered will total
low; the coverage column is there so that is never mistaken for a dry
spell.

### The merge rule, stated once

[`read_falaj_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_falaj_discharge.md)
takes a primary and an optional secondary source and is deliberately
asymmetric: **every primary observation is kept, and the secondary fills
only dates the primary does not cover.** For falaj Daris that recovers
41 observations from a 1994 thesis which fill the 1987-1989 gap, with no
primary observation displaced. The `source` column records where each
row came from, so the secondary can be excluded again at any time.

------------------------------------------------------------------------

## 6. The bundled data

Twenty datasets. The discharge, flood, rainfall and borehole records
come from agencies of the Government of the Sultanate of Oman; the rest
are transcribed from published work. **None carries a redistribution
licence yet** — see `DATA-PROVENANCE.md`, which records for every
dataset where it came from, what was done to it, and what is known to be
wrong with it.

| Dataset | Contents |
|----|----|
| `daris_q` | Falaj Daris discharge, 446 gaugings 1982-2020 |
| `tanuf_q` | Falaj Tanuf discharge, 387 gaugings, with gauging method |
| `khatmain_q` | Falaj Al-Khatmain discharge, 49 gaugings |
| `abyadh_flood`, `tanuf_flood` | Daily wadi flood volumes |
| `rain_sayq`, `rain_nizwa` | Monthly rainfall |
| `rain_mudayfy` | Daily rainfall |
| `boreholes` | Water levels at twelve boreholes |
| `sites` | Gauge and borehole locations |
| `tanuf_dam`, `dams` | Recharge dam volumes; the national register |
| `water_balance` | Two aquifer water balances on a common schema |
| `daris_annual`, `abyadh_flood_annual`, `borehole_recession` | Published annual series |
| `wq_nizwa`, `wq_jabal_akhdar` | Published falaj water chemistry |
| `wq_standards`, `iwqi_ratings` | Permissible limits and rating thresholds |

Known defects in the source records are **preserved and documented,
never silently corrected**. Borehole elevation is a single catchment
mean in all rows; two boreholes share coordinates; one file’s internal
label differs from its name; conductivity was recorded as zero where it
was not measured. Each is on the relevant help page.

------------------------------------------------------------------------

## 7. Three things worth knowing before you publish a result

**Consecutive gaugings are not independent.** A falaj drains an aquifer
slowly, so this month’s flow is largely last month’s continuing. On
falaj Daris the lag-1 autocorrelation is 0.76 and the ordinary
Mann-Kendall variance is too small by a factor of 5.7 — enough to move a
published decline from p = 0.0003 to p = 0.13. Use
[`mk_hamed_rao()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md).

**A trend test cannot see a step.** Both a slow slide and one sudden
drop make a monotonic test significant, and they mean entirely different
things: a slide extrapolates, a step does not. Falaj Daris turns out to
have stepped down 38% in September 1999 and risen on both sides of that.
Use
[`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
before
[`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md).

**Averaging across sites can reverse a sign.** Averaging raw water-level
elevations across the twelve wadi al-Abyadh boreholes gives a *rising*
basin trend while every individual borehole falls, because the boreholes
sit at different ground levels and enter the record in different years.
Pass `by = "borehole"` to
[`gwl_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md)
and
[`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md)
so that each site is converted to an anomaly about its own mean first.

------------------------------------------------------------------------

## 8. Where to look next

- [`vignette("falaj-daris")`](https://ziyana-alrawahi-phd.github.io/falaj/articles/falaj-daris.md)
  — the worked analysis of falaj Daris.
- [`vignette("analysing-an-irregular-qanat-record")`](https://ziyana-alrawahi-phd.github.io/falaj/articles/analysing-an-irregular-qanat-record.md)
  — the same methods on synthetic data, so it runs with no bundled
  dataset.
- `DATA-PROVENANCE.md` — every dataset’s origin and defects.
- `NEWS.md` — what changed, and what was tested and rejected.
- [`?falaj_trend`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md),
  [`?mk_hamed_rao`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md),
  [`?changepoint_test`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
  — each help page states what the method assumes and when it fails.

## 9. Citing and contact

Cite the package together with the paper it was built to check:

> Al-Rawahi, Z. & Houser, P. (2024) Preliminary evidence for the decline
> in discharge at falaj Daris. SQU Journal for Science 29(1), 56-67.
> <doi:10.53539/squjs.vol29iss1pp56-67>

Maintainer: Ali Al-Timimi, PhD — <dr.ali.m.altimimi@gmail.com>

The data is credited to the Ministry of Agriculture, Fisheries and Water
Resources and the Directorate General of Civil Aviation and Meteorology,
Sultanate of Oman, who collected the records this package depends on.
