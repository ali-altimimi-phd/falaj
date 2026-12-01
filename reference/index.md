# Package index

## Recession analysis

Aquifer properties and the active length of a falaj, inferred from the
discharge record alone (Parks & Smith 1983).

- [`recession_segments()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_segments.md)
  : Identify recession limbs in an irregular discharge record
- [`recession_constant()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_constant.md)
  : Fit exponential recession constants to a falaj discharge record
- [`aquifer_from_recession()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/aquifer_from_recession.md)
  : Aquifer storage and transmissivity from a falaj recession constant
- [`contributing_length()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/contributing_length.md)
  : Contributing length of a falaj from its peak discharge

## Water-balance analysis

Annual aquifer water-balance assessment and estimation of unmeasured
water-balance components.

- [`water_balance_year()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/water_balance_year.md)
  : Find candidate water balance years in a water-level record
- [`balance_closure()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/balance_closure.md)
  : Solve for an unknown water balance term by closing a near-stationary
  year

## Reading and validating a record

Getting an irregular gauging series into a shape the rest of the package
can work with, without inventing observations.

- [`read_falaj_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_falaj_discharge.md)
  : Read and merge a falaj discharge record
- [`validate_discharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/validate_discharge.md)
  : Validate a falaj discharge table
- [`daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daily_axis.md)
  : Build a canonical daily date axis
- [`align_to_daily_axis()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/align_to_daily_axis.md)
  : Align an irregular series onto a daily axis
- [`hydro_year()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_year.md)
  : Hydrological year
- [`hydro_season()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/hydro_season.md)
  : Hydrological season

## Describing discharge

- [`falaj_summary()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_summary.md)
  : Summary statistics for a falaj discharge record
- [`flow_duration()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/flow_duration.md)
  : Flow-duration curve
- [`fdc_quantile()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/fdc_quantile.md)
  : Discharge exceeded a given fraction of the time

## Is it changing?

Consecutive gaugings are not independent, and a monotonic test cannot
see a step. Use these in order.

- [`falaj_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/falaj_trend.md)
  : Non-parametric trend in a falaj discharge record
- [`mk_hamed_rao()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/mk_hamed_rao.md)
  : Mann-Kendall test corrected for serial correlation
- [`block_bootstrap_slope()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/block_bootstrap_slope.md)
  : Moving-block bootstrap interval for a Theil-Sen slope
- [`changepoint_test()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/changepoint_test.md)
  : Is the change a step or a trend?
- [`sen_slope_index()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/sen_slope_index.md)
  : Theil-Sen slope against observation index

## Recharge and the wadi

- [`antecedent_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/antecedent_recharge.md)
  : Antecedent rainfall or flood totals before each observation
- [`interval_total()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/interval_total.md)
  : Driver total between consecutive observations
- [`days_since_event()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/days_since_event.md)
  : Days since the most recent event
- [`transmission_loss()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/transmission_loss.md)
  : Transmission loss along a wadi reach
- [`channel_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/channel_recharge.md)
  : Convert transmission loss to aquifer recharge
- [`cmb_recharge()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/cmb_recharge.md)
  : Recharge by the classical chloride mass balance
- [`effective_precip()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/effective_precip.md)
  : Annual effective precipitation

## Groundwater and the end of a falaj

- [`gwl_trend()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gwl_trend.md)
  : Water-table drawdown rate
- [`discharge_sensitivity()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/discharge_sensitivity.md)
  : Discharge lost per metre of water-table drawdown
- [`death_time()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/death_time.md)
  : Time until a qanat ceases to flow
- [`simulate_qanat()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/simulate_qanat.md)
  : Simulate a qanat under a falling water table

## Water quality

Implemented from Al-Kalbani et al. (2016), Satyanarayana et al. (2017)
and Ghrefat et al. (2011), each with a test reproducing a published
value.

- [`as_meq()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/as_meq.md)
  : Convert ion concentrations from mg/L to meq/L
- [`eq_weights()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/eq_weights.md)
  : Equivalent weights used by \`as_meq()\`
- [`irrigation_indices()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_indices.md)
  : Irrigation water quality indicators
- [`irrigation_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/irrigation_class.md)
  : Classify irrigation indicators into suitability classes
- [`richards_class()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/richards_class.md)
  : Richards salinity and sodicity class
- [`iwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi.md)
  : Irrigation water quality index
- [`dwqi()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md)
  : Drinking water quality index
- [`piper_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/piper_data.md)
  : Piper diagram coordinates and water type
- [`gibbs_data()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gibbs_data.md)
  : Gibbs diagram ratios and dominance field

## Satellite rainfall and soil moisture

Satellite data ingestion, comparison with ground observations, rainfall
diagnostics, and detection of wadi flow events using soil moisture
observations.

- [`read_power()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_power.md)
  : Read a NASA POWER daily export
- [`grid_resolution_check()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/grid_resolution_check.md)
  : Do two points fall in the same satellite grid cell?
- [`gauge_satellite_bias()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md)
  : Compare a gauge record against a gridded rainfall product
- [`detect_flow_from_sm()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/detect_flow_from_sm.md)
  : Detect flood occurrence in a wadi from satellite soil moisture

## Falaj and wadi records

Discharge, flood and rainfall records supplied by Omani agencies.

- [`daris_q`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daris_q.md)
  : Falaj Daris discharge
- [`tanuf_q`](https://ziyana-alrawahi-phd.github.io/falaj/reference/tanuf_q.md)
  : Falaj Tanuf discharge
- [`khatmain_q`](https://ziyana-alrawahi-phd.github.io/falaj/reference/khatmain_q.md)
  : Falaj Al-Khatmain discharge
- [`abyadh_flood`](https://ziyana-alrawahi-phd.github.io/falaj/reference/abyadh_flood.md)
  : Wadi al-Abyadh flash-flood discharge
- [`tanuf_flood`](https://ziyana-alrawahi-phd.github.io/falaj/reference/tanuf_flood.md)
  : Wadi Tanuf flash-flood discharge
- [`rain_sayq`](https://ziyana-alrawahi-phd.github.io/falaj/reference/rain_sayq.md)
  : Monthly rainfall at Sayq
- [`rain_nizwa`](https://ziyana-alrawahi-phd.github.io/falaj/reference/rain_nizwa.md)
  : Monthly rainfall at Nizwa
- [`rain_mudayfy`](https://ziyana-alrawahi-phd.github.io/falaj/reference/rain_mudayfy.md)
  : Daily rainfall at Mudayfy
- [`sites`](https://ziyana-alrawahi-phd.github.io/falaj/reference/sites.md)
  : Site register

## Groundwater and infrastructure

- [`boreholes`](https://ziyana-alrawahi-phd.github.io/falaj/reference/boreholes.md)
  : Borehole water levels in wadi al-Abyadh
- [`borehole_recession`](https://ziyana-alrawahi-phd.github.io/falaj/reference/borehole_recession.md)
  : Net water level change at twelve wadi al-Abyadh boreholes
- [`tanuf_dam`](https://ziyana-alrawahi-phd.github.io/falaj/reference/tanuf_dam.md)
  : Wadi Tanuf recharge dam, annual volumes
- [`dams`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dams.md)
  : Register of Omani recharge dams

## Published series and water balances

Transcribed from the two theses that have attempted a water balance.

- [`water_balance`](https://ziyana-alrawahi-phd.github.io/falaj/reference/water_balance.md)
  : Water balance of the wadi al-Abyadh alluvial aquifer
- [`daris_annual`](https://ziyana-alrawahi-phd.github.io/falaj/reference/daris_annual.md)
  : Annual discharge volume of falaj Daris
- [`abyadh_flood_annual`](https://ziyana-alrawahi-phd.github.io/falaj/reference/abyadh_flood_annual.md)
  : Annual flood volume in wadi al-Abyadh

## Water quality reference data

- [`wq_nizwa`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_nizwa.md)
  : Water chemistry of three Nizwa aflaj
- [`wq_jabal_akhdar`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_jabal_akhdar.md)
  : Nine aflaj of Al Jabal Al Akhdar with their published quality
  classes
- [`wq_standards`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_standards.md)
  : Permissible limits for drinking and irrigation water
- [`iwqi_ratings`](https://ziyana-alrawahi-phd.github.io/falaj/reference/iwqi_ratings.md)
  : Trace element rating thresholds for the irrigation water quality
  index
