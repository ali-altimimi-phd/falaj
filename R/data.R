# Purpose: roxygen documentation for the bundled datasets
# Author:  falaj package authors
# Date:    2026-11-29

#' Falaj Daris discharge
#'
#' Spot gaugings of discharge at Falaj Daris, a Dawudi-type qanat at Nizwa in
#' the Dakhiliyah governorate of Oman. The falaj is fed by two mother wells
#' tapping the wadi al-Abyadh alluvial aquifer, so discharge never falls to
#' zero. Sampling is irregular: the mean interval is about 31 days but the
#' record contains a gap over 1987-1988 with no observations and a single
#' measurement in 1989.
#'
#' The series combines two sources. Observations supplied by the Ministry of
#' Agriculture, Fisheries and Water Resources (`source == "Gov"`, n = 405) take
#' precedence; observations recovered from al-Habsi (1994) (`source ==
#' "Habsi"`, n = 41) fill dates the government record does not cover, chiefly
#' the 1987-1989 gap. Rows with a missing date or discharge are dropped at
#' ingest.
#'
#' @format A data frame with 446 rows and 9 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character); constant `"EA546021AB"`.}
#'   \item{local_id}{Site name as recorded by the ministry (character).}
#'   \item{easting, northing}{Site location, UTM zone 40N, metres (numeric).}
#'   \item{date}{Date of gauging (Date), 1982-03-02 to 2020-07-07.}
#'   \item{q_m3s}{Discharge in cubic metres per second (numeric), as stored by
#'     the ministry. Range 0.029 to 2.160.}
#'   \item{q_ls}{Discharge in litres per second (numeric); `q_m3s * 1000`,
#'     the unit used in the published literature. Range 29 to 2160.}
#'   \item{ec}{Electrical conductivity where recorded (numeric); mostly
#'     missing.}
#'   \item{source}{`"Gov"` or `"Habsi"` (character); see Details.}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman; gap-fill values from al-Habsi, S.N. (1994) "Falaj Daris: the maximum
#'   utilisation of the available groundwater in the Wadi Al-Abyadh Catchment in
#'   the Nizwa Region, Sultanate of Oman". Unpublished MS thesis, University of
#'   Wales, Cardiff.
#' @references Al-Rawahi, Z. and Houser, P.R. (2024) Preliminary Evidence for
#'   the Decline in Discharge at Falaj Daris, Nizwa, Oman. \emph{SQU Journal for
#'   Science} 29(1), 56-67. \doi{10.53539/squjs.vol29iss1pp56-67}
#' @examples
#' summary(daris_q$q_ls)
#' table(daris_q$source)
"daris_q"

#' Wadi al-Abyadh flash-flood discharge
#'
#' Daily gauged flood volume at the wadi al-Abyadh gauge, roughly 200 m
#' upstream of the first surface opening of Falaj Daris at Nizwa. The record is
#' dominated by zeros: 389 of 12851 days carry a non-zero volume, about 3 per
#' cent. Flash floods passing down the wadi recharge the alluvial aquifer by
#' transmission loss, so these events are the proximate driver of falaj
#' discharge variability.
#'
#' Values are the volume gauged at Nizwa and therefore exclude transmission
#' loss occurring upstream; the true flood volume of any event is larger.
#'
#' @format A data frame with 12851 rows and 7 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character); constant `"EA546034AD"`.}
#'   \item{local_id}{Gauge name (character).}
#'   \item{easting, northing}{Gauge location, UTM zone 40N, metres (numeric).}
#'   \item{elevation}{Gauge elevation, metres above mean sea level (numeric);
#'     constant 543.}
#'   \item{date}{Date (Date), 1984-10-01 to 2019-12-07.}
#'   \item{flood_m3d}{Flood volume in cubic metres per day (numeric).}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
#' @examples
#' sum(abyadh_flood$flood_m3d > 0)
"abyadh_flood"

#' Wadi Tanuf flash-flood discharge
#'
#' Daily gauged flood volume at the wadi Tanuf gauge. Tanuf is one of four
#' wadis (with Swehriya, Kamah and Sumeyt) that rise in the Jebel Akhdar massif
#' and drain into wadi al-Abyadh, and is the only one of the four that is
#' gauged. The record is shorter than the al-Abyadh series and likewise
#' zero-dominated: 113 of 5353 days carry a non-zero volume.
#'
#' Note that this is a wadi gauge, not a falaj: the package contains no Falaj
#' Tanuf discharge record.
#'
#' @format A data frame with 5353 rows and 7 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character); constant `"EL459113AD"`.}
#'   \item{local_id}{Gauge name (character).}
#'   \item{easting, northing}{Gauge location, UTM zone 40N, metres (numeric).}
#'   \item{elevation}{Gauge elevation, metres above mean sea level (numeric);
#'     constant 801.}
#'   \item{date}{Date (Date), 2005-01-01 to 2019-08-28.}
#'   \item{flood_m3d}{Flood volume in cubic metres per day (numeric).}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
"tanuf_flood"

#' Monthly rainfall at Sayq
#'
#' Monthly rainfall totals at the Sayq meteorological station, high on the
#' Jebel Akhdar massif at about 1986 m above mean sea level. Because the four
#' wadis feeding wadi al-Abyadh rise in this massif, Sayq rainfall is the best
#' available proxy for the precipitation that generates flooding downstream.
#'
#' @format A data frame with 324 rows and 4 columns:
#' \describe{
#'   \item{station}{Station name (character); constant `"Sayq"`.}
#'   \item{elevation}{Station elevation, metres above mean sea level (numeric);
#'     constant 1986.}
#'   \item{date}{First day of the month (Date), 1979-01-01 to 2005-12-01.}
#'   \item{rain_mm}{Monthly rainfall total, millimetres (numeric).}
#' }
#' @source Directorate General of Civil Aviation and Meteorology, Sultanate of
#'   Oman.
"rain_sayq"

#' Monthly rainfall at Nizwa
#'
#' Monthly rainfall totals at Nizwa, on the piedmont plain below the Jebel
#' Akhdar massif. Paired with [rain_sayq], it gives a low-elevation
#' counterpart to the high-elevation record.
#'
#' @format A data frame with 204 rows and 4 columns:
#' \describe{
#'   \item{station}{Station name (character); constant `"Nizwa"`.}
#'   \item{elevation}{Station elevation (numeric); not supplied in the source,
#'     so `NA`.}
#'   \item{date}{First day of the month (Date), 1989-01-01 to 2005-12-01.}
#'   \item{rain_mm}{Monthly rainfall total, millimetres (numeric).}
#' }
#' @source Directorate General of Civil Aviation and Meteorology, Sultanate of
#'   Oman.
"rain_nizwa"

#' Daily rainfall at Mudayfy
#'
#' Daily rainfall at the Mudayfy gauge (600 m above mean sea level) in the wadi
#' al-Abyadh catchment. This is the only daily ground rainfall record bundled
#' here, and so the only one that can be aligned with daily flood volume
#' without temporal aggregation.
#'
#' Rows are present only for days the gauge reported; the series is not a
#' complete daily calendar.
#'
#' @format A data frame with 2132 rows and 5 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character); constant `"EL543536AF"`.}
#'   \item{station}{Station name (character).}
#'   \item{elevation}{Station elevation, metres above mean sea level (numeric);
#'     constant 600.}
#'   \item{date}{Date (Date), 1996-05-01 to 2020-05-31.}
#'   \item{rain_mm}{Daily rainfall total, millimetres (numeric).}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
"rain_mudayfy"

#' Borehole water levels in wadi al-Abyadh
#'
#' Water levels in the twelve monitored boreholes of the wadi al-Abyadh
#' alluvial aquifer, the aquifer tapped by the mother wells of Falaj Daris.
#' Boreholes are sampled irregularly and over differing periods: two reach back
#' to 1982, while most begin in 1992.
#'
#' Three defects in the source data are preserved rather than silently
#' corrected, and should be allowed for in analysis:
#' \itemize{
#'   \item `elevation` is 601 m for every row. This is the catchment mean
#'     elevation of wadi al-Abyadh, not a site-specific value, and should not be
#'     used as a per-borehole elevation.
#'   \item Boreholes NSA-15A and TF-4 are recorded at identical coordinates
#'     (easting 549500, northing 2547400), which cannot both be correct.
#'   \item The file `NSA-16B.xls` carries the internal label `"NTF-16B"`. The
#'     file stem is used for `borehole` because published work refers to the
#'     site as NSA-16B; the internal label is kept in `local_id`.
#' }
#'
#' Rows where `water_level_m` is missing are retained. Analyses reproducing
#' published borehole counts should drop them, which yields 490, 485, 433, 431,
#' 434, 435, 286, 288, 283, 454, 437 and 299 observations respectively.
#'
#' @format A data frame with 4808 rows and 10 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character).}
#'   \item{borehole}{Borehole name taken from the source file stem
#'     (character); one of NSA-15A, NSA-16B, NTF-5, NTF-06, NTF-07, NTF-08,
#'     TF-3, TF-4, TF-5, TN-1, TN-3, WNZ-19.}
#'   \item{local_id}{Borehole label as recorded inside the source file
#'     (character); differs from `borehole` for NSA-16B.}
#'   \item{easting, northing}{Borehole location, UTM zone 40N, metres
#'     (numeric).}
#'   \item{elevation}{Elevation as supplied, metres (numeric); constant 601,
#'     see Details.}
#'   \item{date}{Date of measurement (Date), 1982-11-01 to 2021-01-26.}
#'   \item{water_level_m}{Depth to water below the measuring point, metres
#'     (numeric).}
#'   \item{wl_mamsl}{Water level in metres above mean sea level (numeric).}
#'   \item{ec}{Electrical conductivity where recorded (numeric).}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
#' @examples
#' table(boreholes$borehole)
"boreholes"

#' Site register
#'
#' One row per monitoring site appearing in the bundled datasets, giving its
#' ministry code, name, type and location. Provided so that sites can be joined
#' and mapped without parsing each measurement table.
#'
#' @format A data frame with 16 rows and 6 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character).}
#'   \item{name}{Site name (character).}
#'   \item{type}{One of `"falaj"`, `"wadi gauge"`, `"rain gauge"` or
#'     `"borehole"` (character).}
#'   \item{easting, northing}{Location, UTM zone 40N, metres (numeric); `NA`
#'     where the source does not supply coordinates.}
#'   \item{elevation}{Elevation, metres above mean sea level (numeric); `NA`
#'     where the source value is not site-specific.}
#' }
#' @source Compiled from the ministry datasets bundled in this package.
"sites"

#' Falaj Tanuf discharge
#'
#' Spot gaugings at falaj Tanuf, in the same wadi system as Falaj Daris and
#' covering almost the same period, but fed differently: it rises at the base
#' of the Jebel Akhdar massif rather than from a dug mother well in the wadi
#' al-Abyadh alluvial aquifer. That difference makes it a useful control. A
#' decline shared with Falaj Daris points to a regional driver such as
#' rainfall; a decline at Daris alone points to something specific to the
#' alluvial aquifer, such as abstraction or the upstream recharge dam.
#'
#' The record is smaller in magnitude than Daris throughout: median 32 L/s
#' against 238.5 L/s.
#'
#' Alone among the bundled discharge records, this one reports how each
#' gauging was made. Three methods appear - a 0.6 m weir (`Falaj-.6`), a
#' float measurement (`Falaj-Float`) and a manual reading - and the method is
#' missing for 135 of the 387 observations. Because a change of instrument can
#' impose a step change that looks like a trend, this column should be checked
#' before any trend in this series is interpreted.
#'
#' @format A data frame with 387 rows and 10 columns:
#' \describe{
#'   \item{site_id}{Ministry site code (character); constant `"EA447972AB"`.}
#'   \item{local_id}{Site name (character).}
#'   \item{easting, northing}{Site location, UTM zone 40N, metres (numeric).}
#'   \item{date}{Date of gauging (Date), 1982-04-05 to 2021-04-22.}
#'   \item{q_m3s, q_ls}{Discharge in cubic metres per second and in litres per
#'     second (numeric). Range 3 to 670 L/s.}
#'   \item{ec}{Electrical conductivity where recorded (numeric).}
#'   \item{water_temp}{Water temperature, degrees Celsius (numeric).}
#'   \item{method}{Gauging method (character), or `NA`; see Details.}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
#' @seealso [daris_q], [khatmain_q]
#' @examples
#' table(tanuf_q$method, useNA = "ifany")
"tanuf_q"

#' Falaj Al-Khatmain discharge
#'
#' Spot gaugings at falaj Al-Khatmain, which serves Birkat al-Mawz, some 20 km
#' east of Nizwa. Like Falaj Daris it is on the UNESCO World Heritage List.
#' The record is short and recent, so it supports comparison of flow regime
#' and water quality rather than long-term trend analysis.
#'
#' The source file contains one impossible air temperature, 2502 degrees
#' Celsius on 2020-01-06. That row reports no discharge and so does not survive
#' into this dataset, but the error is recorded here because it bears on the
#' quality of the wider source: air temperatures in this file are not
#' range-checked at origin. Within the bundled rows, air temperature spans a
#' plausible 20.7 to 42.1 degrees.
#'
#' @format A data frame with 49 rows and 8 columns:
#' \describe{
#'   \item{site_id, local_id}{Site identifiers (character).}
#'   \item{date}{Date of gauging (Date), 2015-01-29 to 2020-05-21.}
#'   \item{q_m3s, q_ls}{Discharge in cubic metres per second and litres per
#'     second (numeric). Range 11 to 936 L/s, median 138.}
#'   \item{ec}{Electrical conductivity, microsiemens per centimetre (numeric).}
#'   \item{water_temp}{Water temperature, degrees Celsius (numeric).}
#'   \item{air_temp}{Air temperature, degrees Celsius (numeric); contains one
#'     impossible value, see Details.}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
#' @seealso [daris_q], [tanuf_q]
"khatmain_q"

#' Wadi Tanuf recharge dam, annual volumes
#'
#' Annual water volumes at the recharge dam near the downstream end of wadi
#' Tanuf, upstream of its confluence with wadi al-Abyadh. A recharge dam is
#' built to detain flood flow long enough for it to infiltrate, rather than to
#' store water at the surface; flow in excess of what it detains spills over
#' and continues into wadi al-Abyadh.
#'
#' The dam matters for Falaj Daris in two ways. It is a recharge enhancement
#' for the wadi Tanuf bed, and simultaneously an interception that reduces what
#' reaches wadi al-Abyadh. It is also a confounder for any analysis that
#' differences the wadi Tanuf and wadi al-Abyadh gauges to estimate
#' transmission loss, because a storage element sits between them.
#'
#' The annual volumes average 3.08 Mm3, roughly five times the dam's storage
#' capacity, so the structure evidently fills and drains repeatedly within a
#' year. The two available sources disagree on that capacity: the national
#' register in [dams] gives 0.60 Mm3 while the ministry sheet from which this
#' series was taken gives 0.68 Mm3.
#'
#' @format A data frame with 33 rows and 2 columns:
#' \describe{
#'   \item{year}{Calendar year (integer), 1989 to 2021.}
#'   \item{volume_mm3}{Annual volume, million cubic metres (numeric). Range
#'     0.009 to 14.838, median 2.24.}
#' }
#' @source Ministry of Agriculture, Fisheries and Water Resources, Sultanate of
#'   Oman.
#' @seealso [dams], [tanuf_flood]
#' @examples
#' plot(tanuf_dam$year, tanuf_dam$volume_mm3, type = "h")
"tanuf_dam"

#' Register of Omani recharge dams
#'
#' Design characteristics of nineteen recharge and flood-control structures
#' across Oman, compiled from a dissertation. Included so that the wadi Tanuf
#' dam can be placed in national context, and so that its design capacity is
#' available alongside the annual volumes in [tanuf_dam].
#'
#' Four rows are spillways rather than dams and carry no storage volume or
#' height.
#'
#' @format A data frame with 19 rows and 6 columns:
#' \describe{
#'   \item{dam}{Structure name (character).}
#'   \item{region}{Region of Oman (character).}
#'   \item{storage_mm3}{Storage volume, million cubic metres (numeric).}
#'   \item{height_m}{Maximum dam height, metres (numeric).}
#'   \item{design_flood_m3s}{Design flood, cubic metres per second (numeric).}
#'   \item{overflow_length_m}{Overflow length, metres (numeric).}
#' }
#' @source Compiled from a doctoral dissertation; see DATA-PROVENANCE.md.
#' @seealso [tanuf_dam]
#' @examples
#' dams[dams$dam == "Wadi Tanuf", ]
"dams"


#' Water balance of the wadi al-Abyadh alluvial aquifer
#'
#' Component-level water balances for the alluvial aquifer that feeds falaj
#' Daris, from the two studies that have attempted one. Both are reproduced
#' here on a common schema so that they can be compared directly.
#'
#' al-Habsi (1994) modelled a single calendar year, 1992. al-Rawahi (2023)
#' re-estimated every component from 27 hydrological years (1993-2019) and
#' reports medians. al-Rawahi nets evapotranspiration at Tanuf village against
#' the falaj Tanuf irrigation returns, giving a single inflow of 0.70 MCM; here
#' the two are separated (gross falaj Tanuf 1.72 inflow, ET 1.02 outflow) to
#' match al-Habsi's schema. The net balance is unaffected.
#'
#' Component totals reproduce both publications exactly: al-Habsi inflow
#' 12.8824 and outflow 18.0955 MCM; al-Rawahi inflow 7.54, outflow 8.95 and net
#' -1.41 MCM.
#'
#' @section Known discrepancies in the sources:
#' These are preserved, not corrected.
#' \itemize{
#'   \item al-Habsi's Figure 4.6 states a change in storage of 5.2480 MCM, but
#'     his own components give 18.0955 - 12.8824 = 5.2131 MCM, a residual of
#'     0.0349 MCM.
#'   \item al-Rawahi (2023, p. 212) quotes al-Habsi's balance as -5.159 MCM,
#'     which matches neither 5.2480 nor 5.2131.
#'   \item al-Rawahi (2023, p. 212) dates al-Habsi's balance to April 1993 -
#'     April 1994; his figure is captioned 1992 and her own p. 213 states he
#'     used calendar year 1992.
#' }
#'
#' @format A data frame with 16 rows and 7 columns:
#' \describe{
#'   \item{study}{Source study, \code{"al-Habsi 1994"} or \code{"al-Rawahi 2023"}.}
#'   \item{period}{Period the figure refers to.}
#'   \item{component}{Common component name used across both studies.}
#'   \item{direction}{\code{"inflow"} or \code{"outflow"} with respect to the aquifer.}
#'   \item{volume_mcm}{Volume in million cubic metres per year.}
#'   \item{label}{The component's name as printed in the source.}
#'   \item{source}{Table or figure the value was taken from.}
#' }
#' @source al-Habsi, S.N. (1994) "Falaj Daris: the maximum utilisation of the
#'   available groundwater in the Wadi Al-Abyadh Catchment in the Nizwa
#'   Region, Sultanate of Oman". Unpublished MS thesis, University of Wales,
#'   Cardiff, Figure 4.6, p. 87. al-Rawahi, Z.H. (2023) PhD dissertation,
#'   George Mason University, Tables 74-75, pp. 241-242.
#' @seealso \code{\link{tanuf_dam}} for the annual volumes held by the recharge
#'   dam, which supplies the \code{tanuf_dam_infiltration} term.
"water_balance"

#' Annual discharge volume of falaj Daris
#'
#' Estimated annual discharge volume for hydrological years 1983-2019. Derived
#' by al-Rawahi (2023) from the irregular gauged series by Stineman
#' interpolation to monthly values, linear interpolation to daily values, and
#' summation.
#'
#' The hydrological year is labelled by the year in which it ends: 1985 covers
#' 1 October 1984 to 30 September 1985.
#'
#' Summary statistics reproduce her Table 63 exactly: minimum 2.3, first
#' quartile 4.92, median 7.465, mean 8.94, third quartile 10.94, maximum 28.95
#' MCM. The median corresponds to 236.6 L/s, against a median of 238.5 L/s
#' computed directly from the 446 gaugings in \code{\link{daris_q}}.
#'
#' @format A data frame with 37 rows and 2 columns:
#' \describe{
#'   \item{hydro_year}{Hydrological year, labelled by its end year.}
#'   \item{volume_mcm}{Discharge volume in million cubic metres.}
#' }
#' @source al-Rawahi, Z.H. (2023) PhD dissertation, George Mason
#'   University, Table 62, pp. 213-214.
#' @seealso \code{\link{daris_q}} for the underlying gaugings.
"daris_annual"

#' Annual flood volume in wadi al-Abyadh
#'
#' Annual volume of wadi flash flooding gauged at Nizwa town for hydrological
#' years 1984-2019. The 1984 row is the start of the record (1 October) and the
#' 2019 row ends on 7 December.
#'
#' These volumes are reproducible from the daily record in
#' \code{\link{abyadh_flood}}: aggregating \code{flood_m3d} by hydrological year
#' labelled by its end year gives a Pearson correlation of 0.978 against this
#' table, with grand totals of 162.91 MCM published against 162.48 MCM computed.
#' Individual years differ by up to 3.02 MCM, most likely from events spanning
#' the 30 September boundary.
#'
#' Two years recorded no flooding at all: 1991 and 2018. al-Rawahi uses the 1991
#' zero to isolate mountain front recharge, on the argument that with no channel
#' recharge the whole of falaj Daris discharge that year must be baseflow.
#'
#' @format A data frame with 36 rows and 2 columns:
#' \describe{
#'   \item{hydro_year}{Hydrological year, labelled by its end year.}
#'   \item{volume_mcm}{Flood volume in million cubic metres.}
#' }
#' @source al-Rawahi, Z.H. (2023) PhD dissertation, George Mason
#'   University, Table 71, p. 238.
#' @seealso \code{\link{abyadh_flood}} for the daily record.
"abyadh_flood_annual"

#' Net water level change at twelve wadi al-Abyadh boreholes
#'
#' Overall change in water level at each of the twelve boreholes between 1993
#' and 2019, as reported by al-Rawahi (2023). These are endpoint-to-endpoint
#' differences, not fitted slopes, so they are not directly comparable with a
#' Theil-Sen or ordinary least squares drawdown rate; \code{rate_m_per_yr} is
#' the difference divided by 27 years and is provided only for scale.
#'
#' Eleven of the twelve boreholes fell. TF-3 is the single exception at
#' +0.3 m. NSA-15A is nearly flat at -0.86 m, which is consistent with its
#' non-monotonic history: its water levels were elevated through the 1990s and
#' a Mann-Kendall test on the full record returns a rising trend while ordinary
#' least squares returns a falling one.
#'
#' @format A data frame with 12 rows and 3 columns:
#' \describe{
#'   \item{borehole}{Borehole identifier, matching \code{\link{boreholes}}.}
#'   \item{recession_m}{Change in water level over 1993-2019, metres; negative is a fall.}
#'   \item{rate_m_per_yr}{Fall per year, metres, as \code{-recession_m / 27}.}
#' }
#' @source al-Rawahi, Z.H. (2023) PhD dissertation, George Mason
#'   University, Table 61, pp. 205-206.
#' @seealso \code{\link{boreholes}} for the underlying water level record and
#'   \code{\link{gwl_trend}} for anomaly-based trend estimation.
"borehole_recession"


#' Water chemistry of three Nizwa aflaj
#'
#' Three samples each from falaj Daris, falaj Al-Khatmayn and falaj
#' Al-Muyassar, as published by Satyanarayana et al. (2017), Table 1. All
#' determinands in mg/L.
#'
#' This is the only published ion chemistry for falaj Daris known to this
#' package, and it is thin: three samples, seven determinands, no sodium,
#' magnesium or potassium, and no sampling date. It is enough for
#' \code{\link{dwqi}} and not enough for \code{\link{irrigation_indices}},
#' which needs the full major-ion suite.
#'
#' \code{\link{dwqi}} reproduces the paper's Table 7 from this dataset when
#' given \code{wq_standards$is_10500_desirable}.
#'
#' @format A data frame with 9 rows and 9 columns:
#' \describe{
#'   \item{falaj}{\code{"Daris"}, \code{"Al-Khatmayn"} or \code{"Al-Muyassar"}.}
#'   \item{sample}{Sample number, 1 to 3.}
#'   \item{tds}{Total dissolved solids, mg/L.}
#'   \item{ca}{Calcium, mg/L.}
#'   \item{alkalinity}{Total alkalinity, mg/L.}
#'   \item{cl}{Chloride, mg/L.}
#'   \item{so4}{Sulphate, mg/L.}
#'   \item{no3}{Nitrate as NO3, mg/L.}
#'   \item{hardness}{Total hardness, mg/L.}
#' }
#' @source Satyanarayana, S.V., Joodi, N. and Yahyai, H. (2017) Water quality
#'   index and its variation among aflaj water resources in Nizwa area.
#'   International Journal of Current Research 9(12), 62212-62215, Table 1.
#' @seealso \code{\link{dwqi}}, \code{\link{wq_standards}}
"wq_nizwa"

#' Nine aflaj of Al Jabal Al Akhdar with their published quality classes
#'
#' Site characteristics and irrigation suitability classes for the nine aflaj
#' sampled by Al-Kalbani et al. (2016) across two seasons in 2012-2013.
#' Coordinates are UTM.
#'
#' The class columns are the paper's Table 6 assignments, reproduced as
#' published. Eight of the nine are 'ayni-type, fed from springs at the
#' mountain base, and one is ghayli; none is Dawudi. Magnesium hazard is the
#' only indicator on which any falaj fails, and it fails for two.
#'
#' The paper does not publish per-falaj index \emph{values}, only these class
#' assignments and the pooled descriptive statistics of its Table 5, so this
#' dataset cannot be used to check \code{\link{irrigation_indices}} sample by
#' sample. The package tests instead put the paper's mean chemistry through
#' the formulae and require every result to fall inside the published Table 5
#' range.
#'
#' @format A data frame with 9 rows and 16 columns:
#' \describe{
#'   \item{code}{Paper's falaj code, F1 to F9.}
#'   \item{falaj}{Falaj name as published.}
#'   \item{village}{Village served.}
#'   \item{type}{\code{"Ayni"} or \code{"Ghayli"}.}
#'   \item{length_m}{Channel length, metres.}
#'   \item{northing}{Mother-well northing, UTM.}
#'   \item{easting}{Mother-well easting, UTM.}
#'   \item{altitude_m}{Mother-well altitude, metres.}
#'   \item{n_demand_areas}{Number of irrigation demand areas served.}
#'   \item{demand_area_m2}{Total demand area, square metres.}
#'   \item{annual_demand_m3}{Total annual water demand, cubic metres.}
#'   \item{na_pct_class}{Percent-sodium class, Table 6.}
#'   \item{rsc_class}{Residual sodium carbonate class, Table 6.}
#'   \item{ssp_class}{Soluble sodium percentage class, Table 6.}
#'   \item{ki_class}{Kelley's index class, Table 6.}
#'   \item{mh_class}{Magnesium hazard class, Table 6.}
#' }
#' @source Al-Kalbani, M.S. et al. (2016) Water quality assessment of aflaj in
#'   the mountains of Oman. Environment and Natural Resources Research 6(2),
#'   98-115, Tables 1 and 6. Site data originally from the National Aflaj
#'   Inventory (MWR, 1999).
#' @seealso \code{\link{irrigation_indices}}, \code{\link{irrigation_class}}
"wq_jabal_akhdar"

#' Permissible limits for drinking and irrigation water
#'
#' Four sets of limits, as a named list of named numeric vectors, for use with
#' \code{\link{dwqi}}. No default is offered anywhere in the package: which
#' standard applies is a regulatory question, and adopting one silently would
#' be wrong.
#'
#' \describe{
#'   \item{\code{omani_8_2006}}{Omani Standard for Un-bottled Drinking Water
#'     (Ministerial Decision 8/2006).}
#'   \item{\code{who_2011}}{World Health Organization drinking water
#'     guidelines, 4th edition.}
#'   \item{\code{md_145_1993}}{Omani Ministerial Decision 145/1993, wastewater
#'     discharge and reuse for irrigation.}
#'   \item{\code{is_10500_desirable}}{Indian Standard IS 10500 desirable
#'     limits. Satyanarayana et al. (2017) do not name their standard, but all
#'     seven limits back-calculate exactly from their published
#'     \code{Wi = 1/Si} column and match IS 10500. Carried under that name so
#'     their result can be reproduced; its names match \code{\link{wq_nizwa}}.}
#' }
#'
#' Where a source gives a range, such as EC "160-1600" or chloride
#' "<= 250-600", the upper bound is taken, because that is the permissible
#' limit. \code{NA} marks a determinand the source records as "NG", no
#' guideline recommended. pH is deliberately absent from every vector: it is a
#' two-sided band, not a ceiling, so it cannot enter a \code{Ci/Si} ratio.
#'
#' @format A named list of four named numeric vectors. The first three are
#'   named: \code{ec}, \code{tds}, \code{hardness}, \code{na}, \code{ca},
#'   \code{mg}, \code{f}, \code{cl}, \code{no3}, \code{so4}, \code{turbidity},
#'   \code{coliforms}, \code{ecoli}. The fourth is named for the columns of
#'   \code{\link{wq_nizwa}}.
#' @source Al-Kalbani et al. (2016), Table 4; Satyanarayana et al. (2017),
#'   Tables 3-5.
#' @seealso \code{\link{dwqi}}
"wq_standards"

#' Trace element rating thresholds for the irrigation water quality index
#'
#' The seventeen trace elements of Appendix III of Al-Kalbani et al. (2016),
#' after Simsek & Gunduz (2007), with the concentrations separating the three
#' suitability ratings. A concentration below \code{lower} rates 3 (least
#' hazardous), between \code{lower} and \code{upper} rates 2, and above
#' \code{upper} rates 1.
#'
#' Supplied as data rather than buried inside \code{\link{iwqi}} so that the
#' thresholds can be inspected, cited, or replaced.
#'
#' @format A data frame with 17 rows and 4 columns:
#' \describe{
#'   \item{element}{Lower-case element symbol, as expected by \code{iwqi()}.}
#'   \item{name}{Element name.}
#'   \item{lower}{Concentration below which the rating is 3, mg/L.}
#'   \item{upper}{Concentration above which the rating is 1, mg/L.}
#' }
#' @source Al-Kalbani et al. (2016), Appendix III, after Simsek & Gunduz (2007).
#' @seealso \code{\link{iwqi}}
"iwqi_ratings"
