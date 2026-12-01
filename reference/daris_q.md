# Falaj Daris discharge

Spot gaugings of discharge at Falaj Daris, a Dawudi-type qanat at Nizwa
in the Dakhiliyah governorate of Oman. The falaj is fed by two mother
wells tapping the wadi al-Abyadh alluvial aquifer, so discharge never
falls to zero. Sampling is irregular: the mean interval is about 31 days
but the record contains a gap over 1987-1988 with no observations and a
single measurement in 1989.

## Usage

``` r
daris_q
```

## Format

A data frame with 446 rows and 9 columns:

- site_id:

  Ministry site code (character); constant \`"EA546021AB"\`.

- local_id:

  Site name as recorded by the ministry (character).

- easting, northing:

  Site location, UTM zone 40N, metres (numeric).

- date:

  Date of gauging (Date), 1982-03-02 to 2020-07-07.

- q_m3s:

  Discharge in cubic metres per second (numeric), as stored by the
  ministry. Range 0.029 to 2.160.

- q_ls:

  Discharge in litres per second (numeric); \`q_m3s \* 1000\`, the unit
  used in the published literature. Range 29 to 2160.

- ec:

  Electrical conductivity where recorded (numeric); mostly missing.

- source:

  \`"Gov"\` or \`"Habsi"\` (character); see Details.

## Source

Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
Oman; gap-fill values from al-Habsi, S.N. (1994) "Falaj Daris: the
maximum utilisation of the available groundwater in the Wadi Al-Abyadh
Catchment in the Nizwa Region, Sultanate of Oman". Unpublished MS
thesis, University of Wales, Cardiff.

## Details

The series combines two sources. Observations supplied by the Ministry
of Agriculture, Fisheries and Water Resources (\`source == "Gov"\`, n =
405) take precedence; observations recovered from al-Habsi (1994)
(\`source == "Habsi"\`, n = 41) fill dates the government record does
not cover, chiefly the 1987-1989 gap. Rows with a missing date or
discharge are dropped at ingest.

## References

Al-Rawahi, Z. and Houser, P.R. (2024) Preliminary Evidence for the
Decline in Discharge at Falaj Daris, Nizwa, Oman. *SQU Journal for
Science* 29(1), 56-67.
[doi:10.53539/squjs.vol29iss1pp56-67](https://doi.org/10.53539/squjs.vol29iss1pp56-67)

## Examples

``` r
summary(daris_q$q_ls)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>    29.0   121.0   238.5   298.4   350.0  2160.0 
table(daris_q$source)
#> 
#>   Gov Habsi 
#>   405    41 
```
