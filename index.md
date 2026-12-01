# falaj

Data and methods for the study of Omani aflāj.

An *aflāj* (singular *falaj*) is a gravity-fed underground aqueduct,
known elsewhere as a qanat or karez, that has supplied water to the
settlements of Oman for more than two thousand years. This package
provides curated hydrological records for the wadi al-Abyadh catchment
at Nizwa, and functions for the descriptive, trend and death-point
analysis of irregularly sampled falaj discharge.

## Status

Distributed from GitHub, not CRAN. The package is shared in the first
instance so that the Ministry of Agriculture, Fisheries and Water
Resources can see what it holds and judge whether further records would
improve it.

The bundled datasets originate with agencies of the Government of the
Sultanate of Oman and carry no redistribution licence; see
`DATA-PROVENANCE.md`. The code is MIT-licensed, the data is not yet
cleared, and the repository should stay private until it is.

## Start here

**[`falaj_getting_started.md`](https://ziyana-alrawahi-phd.github.io/falaj/falaj_getting_started.md)**
is the guide to read first. It assumes no prior R experience, covers
installing R and RStudio, and is organised by *the data you hold*: a
section for a falaj discharge record alone, then one each for wadi flood
records, rainfall, borehole levels, water chemistry and satellite
rainfall. Every command in it has been executed against this version and
the outputs shown are the real ones.

Read backwards, it also tells you which single additional record would
unlock which analysis — useful when writing to the agency that holds it.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("ziyana-alrawahi-phd/falaj")
```

To build the vignette as well:

``` r

remotes::install_github("ziyana-alrawahi-phd/falaj", build_vignettes = TRUE)
```

## Data

| Dataset | Contents | Period |
|----|----|----|
| `daris_q` | Falaj Daris discharge, 446 gaugings | 1982–2020 |
| `tanuf_q` | Falaj Tanuf discharge, 387 gaugings | 1982–2021 |
| `khatmain_q` | Falaj Al-Khatmain discharge, 49 gaugings | 2015–2020 |
| `boreholes` | Water levels, 12 boreholes | 1982–2021 |
| `abyadh_flood` | Wadi al-Abyadh daily flood volume | 1984–2019 |
| `tanuf_flood` | Wadi Tanuf daily flood volume | 2005–2019 |
| `tanuf_dam` | Annual volumes at the wadi Tanuf recharge dam | 1989–2021 |
| `dams` | National register of 19 recharge structures | — |
| `rain_sayq`, `rain_nizwa` | Monthly rainfall | 1979–2005 |
| `rain_mudayfy` | Daily rainfall | 1996–2020 |
| `sites` | Site register for all of the above | — |

## Functions

**Reading and validating**

[`read_falaj_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_falaj_discharge.md),
[`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md),
[`daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daily_axis.md),
[`align_to_daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/align_to_daily_axis.md)

**Recharge**

[`antecedent_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/antecedent_recharge.md),
[`interval_total()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/interval_total.md),
[`days_since_event()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/days_since_event.md),
[`transmission_loss()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/transmission_loss.md),
[`channel_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/channel_recharge.md),
[`cmb_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/cmb_recharge.md)

**Description and trend**

[`falaj_summary()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_summary.md),
[`flow_duration()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/flow_duration.md),
[`fdc_quantile()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/fdc_quantile.md),
[`hydro_year()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_year.md),
[`hydro_season()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_season.md),
[`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md)

**Death point**

[`gwl_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md),
[`effective_precip()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/effective_precip.md),
[`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md),
[`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md),
[`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md)

## Example

``` r

library(falaj)

falaj_summary(daris_q, seed = 1)
fdc_quantile(flow_duration(daris_q), 0.95)
falaj_trend(daris_q)
```

See
[`vignette("falaj-daris")`](https://ziyana-alrawahi-phd.github.io/falaj/articles/falaj-daris.md)
for a worked analysis.

## References

Al-Rawahi, Z. and Houser, P.R. (2024) Preliminary Evidence for the
Decline in Discharge at Falaj Daris, Nizwa, Oman. *SQU Journal for
Science* 29(1), 56–67.

Mirani Moghadam, H., Karami, G.H., Bagheri, R. and Barati, R. (2021)
Death time estimation of water heritages in Gonabad Plain, Iran.
*Environmental Earth Sciences* 80, 127.

Şen, Z. (2008) *Wadi Hydrology*. CRC Press, Boca Raton.

Helsel, D.R., Hirsch, R.M., Ryberg, K.R., Archfield, S.A. and Gilroy,
E.J. (2020) *Statistical Methods in Water Resources*. USGS Techniques
and Methods 4-A3.
