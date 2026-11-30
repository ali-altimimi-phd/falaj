# Permissible limits for drinking and irrigation water

Four sets of limits, as a named list of named numeric vectors, for use
with
[`dwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md).
No default is offered anywhere in the package: which standard applies is
a regulatory question, and adopting one silently would be wrong.

## Usage

``` r
wq_standards
```

## Format

A named list of four named numeric vectors. The first three are named:
`ec`, `tds`, `hardness`, `na`, `ca`, `mg`, `f`, `cl`, `no3`, `so4`,
`turbidity`, `coliforms`, `ecoli`. The fourth is named for the columns
of
[`wq_nizwa`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_nizwa.md).

## Source

Al-Kalbani et al. (2016), Table 4; Satyanarayana et al. (2017), Tables
3-5.

## Details

- `omani_8_2006`:

  Omani Standard for Un-bottled Drinking Water (Ministerial Decision
  8/2006).

- `who_2011`:

  World Health Organization drinking water guidelines, 4th edition.

- `md_145_1993`:

  Omani Ministerial Decision 145/1993, wastewater discharge and reuse
  for irrigation.

- `is_10500_desirable`:

  Indian Standard IS 10500 desirable limits. Satyanarayana et al. (2017)
  do not name their standard, but all seven limits back-calculate
  exactly from their published `Wi = 1/Si` column and match IS 10500.
  Carried under that name so their result can be reproduced; its names
  match
  [`wq_nizwa`](https://ziyana-alrawahi-phd.github.io/falaj/reference/wq_nizwa.md).

Where a source gives a range, such as EC "160-1600" or chloride "\<=
250-600", the upper bound is taken, because that is the permissible
limit. `NA` marks a determinand the source records as "NG", no guideline
recommended. pH is deliberately absent from every vector: it is a
two-sided band, not a ceiling, so it cannot enter a `Ci/Si` ratio.

## See also

[`dwqi`](https://ziyana-alrawahi-phd.github.io/falaj/reference/dwqi.md)
