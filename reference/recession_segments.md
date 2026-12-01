# Identify recession limbs in an irregular discharge record

Splits a gauging record into falling limbs: maximal runs of consecutive
observations in which discharge decreases monotonically. The local peak
that begins each fall is included as the first point of the limb.

## Usage

``` r
recession_segments(
  x,
  q = "q_ls",
  date = "date",
  min_n = 3,
  min_span = 0,
  min_drop = 0
)
```

## Arguments

- x:

  A data frame of discharge observations, or a numeric vector of
  discharges (in which case `date` must be supplied separately).

- q:

  Name of the discharge column. Default `"q_ls"`.

- date:

  Name of the date column, or a Date vector when `x` is numeric. Default
  `"date"`.

- min_n:

  Minimum number of gaugings in a limb, including the peak. Default 3;
  fewer than 3 cannot support a fitted slope with any residual.

- min_span:

  Minimum elapsed days from peak to last point. Default 0.

- min_drop:

  Minimum proportional fall from peak to last point, e.g. `0.2` for a
  20% drop. Default 0 (no filter).

## Value

A data frame, one row per limb, with columns `segment`, `start`, `end`,
`n`, `span_days`, `q_start`, `q_end` and `drop_frac`. Rows are ordered
by `start`. The attribute `"coverage"` gives the fraction of the
record's observations that fall inside a retained limb.

## Details

Aflaj are gauged irregularly - falaj Daris at a median interval of 30
days - so a "recession" here is a sequence of gaugings, not a continuous
curve. Short limbs carry almost no information about the decay rate,
hence `min_n`.

## References

Parks, Y.P. and Smith, P.J. (1983) Factors affecting the flow of aflaj
in Oman: a modelling study. *Journal of Hydrology* 65, 293-312.

## See also

[`recession_constant`](https://ziyana-alrawahi-phd.github.io/falaj/reference/recession_constant.md)
to fit decay rates to these limbs.

## Examples

``` r
seg <- recession_segments(daris_q, min_n = 4)
nrow(seg)
#> [1] 40
attr(seg, "coverage")
#> [1] 0.4887892
```
