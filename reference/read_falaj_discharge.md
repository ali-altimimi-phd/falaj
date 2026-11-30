# Read and merge a falaj discharge record

Reads a ministry discharge spreadsheet and, optionally, a secondary
spreadsheet used to fill gaps in the primary record. Rows with a missing
date or discharge are dropped.

## Usage

``` r
read_falaj_discharge(
  primary,
  secondary = NULL,
  labels = c("Gov", "Habsi"),
  validate = TRUE
)
```

## Arguments

- primary:

  Path to the primary discharge spreadsheet (\`.xls\`/\`.xlsx\`).

- secondary:

  Optional path to a gap-fill spreadsheet, or \`NULL\`.

- labels:

  Length-2 character vector naming the two sources, recorded in the
  \`source\` column. Defaults to \`c("Gov", "Habsi")\`.

- validate:

  Logical; run \[validate_discharge()\] on the result.

## Value

A data frame with columns \`site_id\`, \`local_id\`, \`easting\`,
\`northing\`, \`date\`, \`q_m3s\`, \`q_ls\`, \`ec\` and \`source\`,
sorted by date.

## Details

The merge rule is deliberate and asymmetric: every observation in the
primary record is kept, and the secondary record contributes only those
dates the primary record does not already cover. This matters for Falaj
Daris, where the ministry series has no observations over 1987-1988 and
a single measurement in 1989; the gap-fill published by al-Habsi (1994)
restores 41 of those dates. Reading the primary spreadsheet alone yields
405 observations; merging yields the 446 used in the published analysis.

Discharge is stored in cubic metres per second as supplied, and a second
column in litres per second is added because the falaj literature
reports that unit. Both are always present so that no downstream code
has to guess which unit it holds.

## See also

\[validate_discharge()\], \[align_to_daily_axis()\]

## Examples

``` r
# The bundled `daris_q` dataset is the result of this call on the
# ministry spreadsheets:
str(daris_q)
#> tibble [446 × 9] (S3: tbl_df/tbl/data.frame)
#>  $ site_id : chr [1:446] "EA546021AB" "EA546021AB" "EA546021AB" "EA546021AB" ...
#>  $ local_id: chr [1:446] "DARIS AT NIZWA" "DARIS AT NIZWA" "DARIS AT NIZWA" "DARIS AT NIZWA" ...
#>  $ easting : num [1:446] 556200 556200 556200 556200 556200 ...
#>  $ northing: num [1:446] 2540100 2540100 2540100 2540100 2540100 ...
#>  $ date    : Date[1:446], format: "1982-03-02" "1982-04-10" ...
#>  $ q_m3s   : num [1:446] 1.254 0.946 0.735 1.361 1.08 ...
#>  $ q_ls    : num [1:446] 1254 946 735 1361 1080 ...
#>  $ ec      : num [1:446] NA NA NA NA NA 495 NA 460 410 NA ...
#>  $ source  : chr [1:446] "Gov" "Gov" "Gov" "Gov" ...
```
