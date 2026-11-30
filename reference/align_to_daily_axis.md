# Align an irregular series onto a daily axis

Left-joins an irregularly sampled record onto a complete daily sequence,
adding a logical flag marking the days that carry an observation. The
axis defaults to the span of the data itself, so no observation can fall
outside it; pass \`from\`/\`to\` to align several series onto a common
axis.

## Usage

``` r
align_to_daily_axis(x, from = NULL, to = NULL, observed_col = NULL)
```

## Arguments

- x:

  A data frame containing a \`date\` column.

- from, to:

  Optional axis bounds; default to the range of \`x\$date\`.

- observed_col:

  Name of the column whose non-missingness defines \`is_observed\`.
  Defaults to the first non-\`date\` column.

## Value

\`x\` left-joined onto the daily axis, with an added logical
\`is_observed\` column, sorted by date.

## Details

Alignment does not interpolate. Days without an observation are \`NA\`,
and \`is_observed\` records that fact explicitly so later code cannot
mistake a filled value for a measured one.

## See also

\[daily_axis()\]

## Examples

``` r
a <- align_to_daily_axis(daris_q)
c(days = nrow(a), observed = sum(a$is_observed))
#>     days observed 
#>    14008      446 
```
