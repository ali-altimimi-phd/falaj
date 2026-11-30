# Purpose: Read, merge and validate falaj discharge records, and align
#          irregular series onto a canonical daily axis.
# Author:  falaj package authors
# Date:    2026-11-29

# ----------------------------------------------------------------
# Section: internal helpers
# ----------------------------------------------------------------

# Normalise spreadsheet headers to snake_case, dropping unit parentheticals.
.norm_names <- function(df) {
  n <- names(df)
  n <- gsub("\\(.*?\\)", "", n)
  n <- gsub("[^A-Za-z0-9]+", "_", n)
  names(df) <- tolower(gsub("^_+|_+$", "", n))
  df
}

.require_readxl <- function() {
  if (!requireNamespace("readxl", quietly = TRUE)) {
    stop("Package 'readxl' is required to read ministry spreadsheets. ",
         "Install it with install.packages('readxl').", call. = FALSE)
  }
}

.read_one_discharge <- function(path, source_label) {
  .require_readxl()
  if (!file.exists(path)) stop("File not found: ", path, call. = FALSE)
  df <- .norm_names(as.data.frame(readxl::read_excel(path)))
  need <- c("site_id", "local_id", "start_date", "discharge")
  missing <- setdiff(need, names(df))
  if (length(missing)) {
    stop("Spreadsheet is missing expected column(s): ",
         paste(missing, collapse = ", "), "\n  file: ", path, call. = FALSE)
  }
  out <- data.frame(
    site_id  = as.character(df$site_id),
    local_id = as.character(df$local_id),
    easting  = if ("easting"  %in% names(df)) as.numeric(df$easting)  else NA_real_,
    northing = if ("northing" %in% names(df)) as.numeric(df$northing) else NA_real_,
    date     = as.Date(df$start_date),
    q_m3s    = as.numeric(df$discharge),
    ec       = if ("ec" %in% names(df)) suppressWarnings(as.numeric(df$ec)) else NA_real_,
    source   = source_label,
    stringsAsFactors = FALSE
  )
  out[!is.na(out$date) & !is.na(out$q_m3s), , drop = FALSE]
}

# ----------------------------------------------------------------
# Section: exported functions
# ----------------------------------------------------------------

#' Read and merge a falaj discharge record
#'
#' Reads a ministry discharge spreadsheet and, optionally, a secondary
#' spreadsheet used to fill gaps in the primary record. Rows with a missing
#' date or discharge are dropped.
#'
#' The merge rule is deliberate and asymmetric: every observation in the
#' primary record is kept, and the secondary record contributes only those
#' dates the primary record does not already cover. This matters for Falaj
#' Daris, where the ministry series has no observations over 1987-1988 and a
#' single measurement in 1989; the gap-fill published by al-Habsi (1994)
#' restores 41 of those dates. Reading the primary spreadsheet alone yields
#' 405 observations; merging yields the 446 used in the published analysis.
#'
#' Discharge is stored in cubic metres per second as supplied, and a second
#' column in litres per second is added because the falaj literature reports
#' that unit. Both are always present so that no downstream code has to guess
#' which unit it holds.
#'
#' @param primary Path to the primary discharge spreadsheet (`.xls`/`.xlsx`).
#' @param secondary Optional path to a gap-fill spreadsheet, or `NULL`.
#' @param labels Length-2 character vector naming the two sources, recorded in
#'   the `source` column. Defaults to `c("Gov", "Habsi")`.
#' @param validate Logical; run [validate_discharge()] on the result.
#'
#' @return A data frame with columns `site_id`, `local_id`, `easting`,
#'   `northing`, `date`, `q_m3s`, `q_ls`, `ec` and `source`, sorted by date.
#' @seealso [validate_discharge()], [align_to_daily_axis()]
#' @export
#' @examples
#' # The bundled `daris_q` dataset is the result of this call on the
#' # ministry spreadsheets:
#' str(daris_q)
read_falaj_discharge <- function(primary, secondary = NULL,
                                 labels = c("Gov", "Habsi"), validate = TRUE) {
  stopifnot(is.character(labels), length(labels) == 2L)
  prim <- .read_one_discharge(primary, labels[1])
  prim <- prim[!duplicated(prim$date), , drop = FALSE]

  if (!is.null(secondary)) {
    sec <- .read_one_discharge(secondary, labels[2])
    sec <- sec[!duplicated(sec$date), , drop = FALSE]
    sec <- sec[!sec$date %in% prim$date, , drop = FALSE]
    out <- rbind(prim, sec)
  } else {
    out <- prim
  }

  out <- out[order(out$date), , drop = FALSE]
  out$q_ls <- out$q_m3s * 1000
  out <- out[, c("site_id", "local_id", "easting", "northing", "date",
                 "q_m3s", "q_ls", "ec", "source")]
  rownames(out) <- NULL
  if (validate) validate_discharge(out)
  out
}

#' Validate a falaj discharge table
#'
#' Checks the structural assumptions every downstream function relies on and
#' fails loudly rather than letting a malformed table propagate. Specifically:
#' required columns are present; `date` is a `Date`; there are no duplicated
#' dates; discharge is positive and finite; and the two unit columns agree to
#' within floating-point tolerance.
#'
#' A falaj fed by groundwater does not stop flowing, so a non-positive
#' discharge indicates a data error rather than a dry falaj, and is treated as
#' such. The upper bound is a sanity limit, not a physical one.
#'
#' @param x A data frame as returned by [read_falaj_discharge()].
#' @param max_q_m3s Upper sanity bound on discharge, in cubic metres per
#'   second. Values above it raise an error.
#'
#' @return `x`, invisibly, if every check passes; otherwise an error.
#' @export
#' @examples
#' validate_discharge(daris_q)
validate_discharge <- function(x, max_q_m3s = 10) {
  if (!is.data.frame(x)) stop("`x` must be a data frame.", call. = FALSE)
  need <- c("date", "q_m3s", "q_ls", "source")
  missing <- setdiff(need, names(x))
  if (length(missing)) {
    stop("Missing required column(s): ", paste(missing, collapse = ", "),
         call. = FALSE)
  }
  if (!inherits(x$date, "Date")) {
    stop("`date` must be of class Date, not ", class(x$date)[1], ".",
         call. = FALSE)
  }
  dup <- x$date[duplicated(x$date)]
  if (length(dup)) {
    stop("Duplicated date(s) in discharge record: ",
         paste(format(utils::head(dup, 5)), collapse = ", "),
         if (length(dup) > 5) sprintf(" (and %d more)", length(dup) - 5) else "",
         call. = FALSE)
  }
  if (any(!is.finite(x$q_m3s))) {
    stop("Discharge contains non-finite values.", call. = FALSE)
  }
  if (any(x$q_m3s <= 0)) {
    stop("Discharge contains non-positive values; a groundwater-fed falaj ",
         "does not cease to flow, so these indicate data errors.", call. = FALSE)
  }
  if (any(x$q_m3s > max_q_m3s)) {
    stop("Discharge exceeds the sanity bound of ", max_q_m3s, " m3/s. ",
         "Check the units of the source file.", call. = FALSE)
  }
  if (!isTRUE(all.equal(x$q_ls, x$q_m3s * 1000))) {
    stop("`q_ls` and `q_m3s` disagree; the unit contract is broken.",
         call. = FALSE)
  }
  invisible(x)
}

#' Build a canonical daily date axis
#'
#' Returns the complete sequence of days spanning a record. Analyses that join
#' several irregular series must agree on one axis; defining it in a single
#' place prevents the silent misalignment that follows from each script
#' inventing its own span.
#'
#' @param from,to Start and end dates, as `Date` or as anything `as.Date()`
#'   accepts.
#'
#' @return A data frame with a single `date` column.
#' @export
#' @examples
#' nrow(daily_axis("1982-01-01", "1982-12-31"))
daily_axis <- function(from, to) {
  # as.Date() signals its own error on an unparseable string; convert that
  # into this function's contract so callers see one consistent message.
  .as_date <- function(v) tryCatch(as.Date(v), error = function(e) as.Date(NA))
  from <- .as_date(from); to <- .as_date(to)
  if (is.na(from) || is.na(to)) stop("`from` and `to` must be valid dates.", call. = FALSE)
  if (to < from) stop("`to` must not precede `from`.", call. = FALSE)
  data.frame(date = seq(from, to, by = "day"))
}

#' Align an irregular series onto a daily axis
#'
#' Left-joins an irregularly sampled record onto a complete daily sequence,
#' adding a logical flag marking the days that carry an observation. The axis
#' defaults to the span of the data itself, so no observation can fall outside
#' it; pass `from`/`to` to align several series onto a common axis.
#'
#' Alignment does not interpolate. Days without an observation are `NA`, and
#' `is_observed` records that fact explicitly so later code cannot mistake a
#' filled value for a measured one.
#'
#' @param x A data frame containing a `date` column.
#' @param from,to Optional axis bounds; default to the range of `x$date`.
#' @param observed_col Name of the column whose non-missingness defines
#'   `is_observed`. Defaults to the first non-`date` column.
#'
#' @return `x` left-joined onto the daily axis, with an added logical
#'   `is_observed` column, sorted by date.
#' @seealso [daily_axis()]
#' @export
#' @examples
#' a <- align_to_daily_axis(daris_q)
#' c(days = nrow(a), observed = sum(a$is_observed))
align_to_daily_axis <- function(x, from = NULL, to = NULL, observed_col = NULL) {
  if (!is.data.frame(x) || !"date" %in% names(x)) {
    stop("`x` must be a data frame with a `date` column.", call. = FALSE)
  }
  if (!inherits(x$date, "Date")) stop("`x$date` must be of class Date.", call. = FALSE)
  if (is.null(observed_col)) observed_col <- setdiff(names(x), "date")[1]
  if (!observed_col %in% names(x)) {
    stop("`observed_col` not found in `x`: ", observed_col, call. = FALSE)
  }
  axis <- daily_axis(from %||% min(x$date, na.rm = TRUE),
                     to   %||% max(x$date, na.rm = TRUE))
  out <- merge(axis, x, by = "date", all.x = TRUE, sort = TRUE)
  out$is_observed <- !is.na(out[[observed_col]])
  rownames(out) <- NULL
  out
}

`%||%` <- function(a, b) if (is.null(a)) b else a
