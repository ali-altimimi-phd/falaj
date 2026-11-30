# Purpose: Build the second and third falaj records, the Tanuf recharge-dam
#          series and the national dam register.
# Author:  falaj package authors
# Date:    2026-11-29
#
# Unlike make_datasets.R, these four source files are small enough to live
# with the package, under data-raw/source/, so this script is self-contained.

library(readxl)

src <- file.path(Sys.getenv("FALAJ_PKG_ROOT", "."), "data-raw", "source")
stopifnot(dir.exists(src))

# ----------------------------------------------------------------
# Section: falaj Tanuf
# ----------------------------------------------------------------
# The sheet carries two header lines: a metadata banner naming the site, then
# the column names. Site identity is therefore hard-coded from that banner
# rather than parsed out of it.

tf <- as.data.frame(read_excel(file.path(src, "falaj_tanuf_discharge.xls"),
                               skip = 2, col_names = FALSE))
names(tf) <- c("start_date", "method", "meter", "discharge_ls", "ec",
               "water_temp", "air_temp", "remarks")[seq_len(ncol(tf))]

tanuf_q <- data.frame(
  site_id    = "EA447972AB",
  local_id   = "TANUF AT TANUF",
  easting    = 547700,
  northing   = 2549200,
  date       = as.Date(tf$start_date, format = "%d-%b-%y"),
  q_ls       = suppressWarnings(as.numeric(tf$discharge_ls)),
  ec         = suppressWarnings(as.numeric(tf$ec)),
  water_temp = suppressWarnings(as.numeric(tf$water_temp)),
  method     = trimws(as.character(tf$method)),
  stringsAsFactors = FALSE
)
tanuf_q <- tanuf_q[!is.na(tanuf_q$date) & !is.na(tanuf_q$q_ls), ]
tanuf_q$method[tanuf_q$method %in% c("Method", "NA", "")] <- NA_character_
tanuf_q$q_m3s <- tanuf_q$q_ls / 1000
tanuf_q <- tanuf_q[order(tanuf_q$date),
                   c("site_id", "local_id", "easting", "northing", "date",
                     "q_m3s", "q_ls", "ec", "water_temp", "method")]
rownames(tanuf_q) <- NULL

# ----------------------------------------------------------------
# Section: falaj Khatmain
# ----------------------------------------------------------------

kh <- as.data.frame(read_excel(file.path(src, "falaj_khatmain_discharge.xlsx")))
khatmain_q <- data.frame(
  site_id    = "FALAJ_KHATMAIN",
  local_id   = "AL-KHATMAIN AT BIRKAT AL-MAWZ",
  date       = as.Date(kh$START_DATE),
  q_ls       = as.numeric(kh[["DISCHARGE(l/s)"]]),
  ec         = as.numeric(kh$EC),
  water_temp = as.numeric(kh$WATER_TEMP),
  air_temp   = as.numeric(kh$AIR_TEMP),
  stringsAsFactors = FALSE
)
khatmain_q <- khatmain_q[!is.na(khatmain_q$date) & !is.na(khatmain_q$q_ls), ]
khatmain_q$q_m3s <- khatmain_q$q_ls / 1000
khatmain_q <- khatmain_q[order(khatmain_q$date),
                         c("site_id", "local_id", "date", "q_m3s", "q_ls",
                           "ec", "water_temp", "air_temp")]
rownames(khatmain_q) <- NULL

# ----------------------------------------------------------------
# Section: Tanuf recharge dam, annual volumes
# ----------------------------------------------------------------
# The sheet is wide: one column per year, with the values on the second row
# and four Arabic metadata fields naming the dam, its capacity, governorate
# and wilayat.

dm <- as.data.frame(read_excel(file.path(src, "tanuf_dam_annual.xlsx")))
yr_cols <- names(dm)[!is.na(suppressWarnings(as.numeric(names(dm))))]
tanuf_dam <- data.frame(
  year      = as.integer(yr_cols),
  volume_mm3 = as.numeric(unlist(dm[2, yr_cols])),
  stringsAsFactors = FALSE
)
tanuf_dam <- tanuf_dam[order(tanuf_dam$year), ]
rownames(tanuf_dam) <- NULL

# ----------------------------------------------------------------
# Section: national recharge-dam register
# ----------------------------------------------------------------

rd <- as.data.frame(read_excel(file.path(src, "recharge_dams_register.xlsx")))
names(rd) <- c("dam", "region", "storage_mm3", "height_m",
               "design_flood_m3s", "overflow_length_m")[seq_len(ncol(rd))]
dams <- rd[!is.na(rd$dam), ]
rownames(dams) <- NULL

# ----------------------------------------------------------------
# Section: write
# ----------------------------------------------------------------

pkg_root <- Sys.getenv("FALAJ_PKG_ROOT", ".")
for (nm in c("tanuf_q", "khatmain_q", "tanuf_dam", "dams")) {
  save(list = nm, file = file.path(pkg_root, "data", paste0(nm, ".rda")),
       compress = "xz", version = 3)
}

message("tanuf_q: ", nrow(tanuf_q), " rows ",
        format(min(tanuf_q$date)), " to ", format(max(tanuf_q$date)))
message("khatmain_q: ", nrow(khatmain_q), " rows")
message("tanuf_dam: ", nrow(tanuf_dam), " years")
message("dams: ", nrow(dams), " structures")
