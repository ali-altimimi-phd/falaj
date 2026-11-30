# Wadi Tanuf recharge dam, annual volumes

Annual water volumes at the recharge dam near the downstream end of wadi
Tanuf, upstream of its confluence with wadi al-Abyadh. A recharge dam is
built to detain flood flow long enough for it to infiltrate, rather than
to store water at the surface; flow in excess of what it detains spills
over and continues into wadi al-Abyadh.

## Usage

``` r
tanuf_dam
```

## Format

A data frame with 33 rows and 2 columns:

- year:

  Calendar year (integer), 1989 to 2021.

- volume_mm3:

  Annual volume, million cubic metres (numeric). Range 0.009 to 14.838,
  median 2.24.

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

The dam matters for Falaj Daris in two ways. It is a recharge
enhancement for the wadi Tanuf bed, and simultaneously an interception
that reduces what reaches wadi al-Abyadh. It is also a confounder for
any analysis that differences the wadi Tanuf and wadi al-Abyadh gauges
to estimate transmission loss, because a storage element sits between
them.

The annual volumes average 3.08 Mm3, roughly five times the dam's
storage capacity, so the structure evidently fills and drains repeatedly
within a year. The two available sources disagree on that capacity: the
national register in \[dams\] gives 0.60 Mm3 while the ministry sheet
from which this series was taken gives 0.68 Mm3.

## See also

\[dams\], \[tanuf_flood\]

## Examples

``` r
plot(tanuf_dam$year, tanuf_dam$volume_mm3, type = "h")
```
