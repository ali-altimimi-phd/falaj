# Register of Omani recharge dams

Design characteristics of nineteen recharge and flood-control structures
across Oman, compiled from a dissertation. Included so that the wadi
Tanuf dam can be placed in national context, and so that its design
capacity is available alongside the annual volumes in \[tanuf_dam\].

## Usage

``` r
dams
```

## Format

A data frame with 19 rows and 6 columns:

- dam:

  Structure name (character).

- region:

  Region of Oman (character).

- storage_mm3:

  Storage volume, million cubic metres (numeric).

- height_m:

  Maximum dam height, metres (numeric).

- design_flood_m3s:

  Design flood, cubic metres per second (numeric).

- overflow_length_m:

  Overflow length, metres (numeric).

## Source

Compiled from a doctoral dissertation; see DATA-PROVENANCE.md.

## Details

Four rows are spillways rather than dams and carry no storage volume or
height.

## See also

\[tanuf_dam\]

## Examples

``` r
dams[dams$dam == "Wadi Tanuf", ]
#>          dam   region storage_mm3 height_m design_flood_m3s overflow_length_m
#> 4 Wadi Tanuf Interior         0.6       17             3000               118
```
