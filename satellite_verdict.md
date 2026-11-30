# Can satellite rainfall stand in for the gauges at wadi al-Abyadh?

A test, run before any function was written, because a method that
cannot be shown to work here should not ship with the package’s name on
it.

**Short answer: no for volumes, no for daily events, and only as a
relative index for year-to-year variation.**

------------------------------------------------------------------------

## What was tested

NASA POWER daily precipitation (`PRECTOTCORR`), 1981–2025, from the
extracts already in `data/external/nasapower/`, against all three gauges
the package holds:

| Gauge   | Elevation | Record                      |     n |
|---------|----------:|-----------------------------|------:|
| Sayq    |   1,986 m | monthly, 1979-01 to 2005-12 |   324 |
| Nizwa   |    ~500 m | monthly, 1989-01 to 2005-12 |   204 |
| Mudayfy |     600 m | daily, 1996-05 to 2020-05   | 2,132 |

Mudayfy records true zeros — 1,857 of its 2,132 days are dry — so
detection statistics are meaningful there. It covers only 24% of the
days in its span, so monthly totals were used only where at least 25
days are present.

CHIRPS was not tested: no CHIRPS extract exists in the project, and the
sandbox has no network access to download one.

------------------------------------------------------------------------

## Finding 1 — POWER cannot resolve this catchment at all

The project’s two POWER extracts, one requested at Mudayfy and one at
Sayq, are **identical in every data column** — precipitation, both
temperatures and humidity, to the last decimal, on all 16,436 days. The
two points are 14.1 km apart and differ by 1,386 m in elevation, and
POWER’s 0.5° grid puts them in one cell.

That matters because the gauges do not agree with each other at all:

|                |  Observed | POWER / gauge |
|----------------|----------:|--------------:|
| Sayq, 1,986 m  | 331 mm/yr |     **0.38×** |
| Mudayfy, 600 m | 266 mm/yr |         1.02× |
| Nizwa, ~500 m  |  92 mm/yr |     **1.43×** |

Sayq receives 3.6 times the rain of Nizwa. One POWER value of 198 mm/yr
is asked to serve both, and it under-predicts the mountain by 62% while
over-predicting the town by 43%. The orographic gradient up Jebel Akhdar
is the single most important spatial feature of rainfall in this
catchment, and it is precisely what a half-degree cell cannot see.

Any analysis that treats POWER-at-Sayq and POWER-at-Mudayfy as two
independent series is using the same numbers twice.

## Finding 2 — daily events are not usable

At Mudayfy, against 2,132 paired days:

| Threshold | Gauge days | POWER days | Hits | Misses | False alarms | POD | FAR |
|----|---:|---:|---:|---:|---:|---:|---:|
| any rain \> 0.1 mm | 275 | 316 | 144 | 131 | 172 | 0.52 | 0.54 |
| \> 10 mm | 59 | 43 | 16 | 43 | 27 | 0.27 | 0.63 |
| **\> 20 mm** | **19** | **16** | **4** | **15** | **12** | **0.21** | **0.75** |

Daily Pearson r is 0.33.

The long-run total is nevertheless almost right: bias −0.03 mm/day,
ratio 0.96. POWER reproduces the volume while getting nearly every
individual event wrong, which is the signature of a reanalysis smearing
rainfall across days.

The \> 20 mm days are the ones that generate wadi flash floods and
therefore channel recharge. POWER finds four of the nineteen that
happened and invents twelve that did not. It cannot be used to build
antecedent-recharge covariates, and it cannot gap-fill the Mudayfy daily
record.

## Finding 3 — monthly timing tracks well, magnitude does not

At Sayq, 299 paired months: Pearson r = 0.867, so POWER explains 75% of
the month-to-month variance, and 72% of the annual variance. The
relationship is strong and almost linear.

But the slope is wrong: POWER delivers 38% of the observed rain. Knowing
the shape of a series is not the same as knowing its size.

## Finding 4 — bias correction does not transfer

The obvious response to Finding 3 is to fit a correction. It was fitted
on 1979–1995 and tested on the held-out 1996–2005, which is the only
honest way to assess it.

| Method               | Mean (mm/month) |       Bias |      RMSE |     r |
|----------------------|----------------:|-----------:|----------:|------:|
| Uncorrected          |           12.47 |     −14.09 |     33.33 | 0.904 |
| Mean ratio, k = 3.05 |           38.10 | **+11.54** |     28.58 | 0.904 |
| Linear scaling       |           35.46 |      +8.90 | **21.82** | 0.904 |
| Quantile mapping     |           37.46 |     +10.90 |     34.27 | 0.736 |

Observed mean over the validation months is 26.6 mm.

Every correction overshoots. The mean-ratio factor turns a 53%
under-estimate into a 43% over-estimate: annual totals run **+137 mm/yr
high on an observed mean of 316 mm**. Linear scaling gives the best
error of the four and still leaves a systematic +33%. Quantile mapping
is worse than doing nothing.

The reason is visible in the validation years: 1997 was extreme (901 mm
observed) and POWER’s ratio is not the same in extreme years as in
ordinary ones. A single multiplicative factor cannot hold across both.

------------------------------------------------------------------------

## Verdict

| Proposed use | Supported? | Why |
|----|----|----|
| Substitute for a missing gauge | **No** | 0.38× at Sayq, 1.43× at Nizwa, from one cell |
| Extend the Sayq record past 2005 as mm | **No** | correction fails out of sample by +43% |
| Rank years wet or dry, Sayq | **Yes, with care** | r = 0.944 on annual totals after scaling; the ordering is reliable even though the magnitude is not |
| Gap-fill Mudayfy daily | **No** | POD 0.52 for any rain, r = 0.33 |
| Detect recharge-generating events | **No** | POD 0.21, FAR 0.75 at \> 20 mm |
| Distinguish mountain from wadi floor | **No** | one cell covers both |

## What this means for the package

Ships, because each is useful whatever the data turns out to say:

- [`read_power()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/read_power.md)
  — parse a POWER daily export correctly.
- [`gauge_satellite_bias()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/gauge_satellite_bias.md)
  — compute and report every diagnostic above.
- [`grid_resolution_check()`](https://ziyana-alrawahi-phd.github.io/falaj/reference/grid_resolution_check.md)
  — warn when two requested points fall in one satellite cell. This
  finding is exactly the silent error it catches.

Does not ship:

- `bias_correct()` — the split-sample test does not support it here. The
  diagnostics are reported instead, so a user with a different catchment
  or a finer product can make their own judgement.
- Any daily gap-filling or series-extension function.

## What would change the answer

A finer product. CHIRPS is 0.05° (about 5.5 km), which would put Sayq
and Mudayfy in different cells; IMERG is 0.1°. Neither was testable here
without network access. The test in this document is written as a
reusable script, so re-running it on CHIRPS is a small job once the data
is to hand — and until somebody does, no satellite rainfall should enter
a falaj water balance for this catchment.

The cheaper answer is a gauge. One daily recording gauge on the Jebel
Akhdar plateau, reporting past 2005, would settle more than any
reanalysis can.
