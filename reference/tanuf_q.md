# Falaj Tanuf discharge

Spot gaugings at falaj Tanuf, in the same wadi system as Falaj Daris and
covering almost the same period, but fed differently: it rises at the
base of the Jebel Akhdar massif rather than from a dug mother well in
the wadi al-Abyadh alluvial aquifer. That difference makes it a useful
control. A decline shared with Falaj Daris points to a regional driver
such as rainfall; a decline at Daris alone points to something specific
to the alluvial aquifer, such as abstraction or the upstream recharge
dam.

## Usage

``` r
tanuf_q
```

## Format

A data frame with 387 rows and 10 columns:

- site_id:

  Ministry site code (character); constant \`"EA447972AB"\`.

- local_id:

  Site name (character).

- easting, northing:

  Site location, UTM zone 40N, metres (numeric).

- date:

  Date of gauging (Date), 1982-04-05 to 2021-04-22.

- q_m3s, q_ls:

  Discharge in cubic metres per second and in litres per second
  (numeric). Range 3 to 670 L/s.

- ec:

  Electrical conductivity where recorded (numeric).

- water_temp:

  Water temperature, degrees Celsius (numeric).

- method:

  Gauging method (character), or \`NA\`; see Details.

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman.

## Details

The record is smaller in magnitude than Daris throughout: median 32 L/s
against 238.5 L/s.

Alone among the bundled discharge records, this one reports how each
gauging was made. Three methods appear - a 0.6 m weir (\`Falaj-.6\`), a
float measurement (\`Falaj-Float\`) and a manual reading - and the
method is missing for 135 of the 387 observations. Because a change of
instrument can impose a step change that looks like a trend, this column
should be checked before any trend in this series is interpreted.

## See also

\[daris_q\], \[khatmain_q\]

## Examples

``` r
table(tanuf_q$method, useNA = "ifany")
#> 
#>    Falaj-.6 Falaj-Float      Manual        <NA> 
#>         175          73           4         135 
```
