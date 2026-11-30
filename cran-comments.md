# Release notes

`falaj` is a data-and-methods package for the study of Omani aflāj (qanats).

## Distribution plan

**CRAN submission is deferred.** The package is distributed from GitHub so that
the Ministry of Agriculture, Fisheries and Water Resources can install it,
review what it contains, and judge whether further records would improve it.

The datasets originate with agencies of the Government of the Sultanate of Oman
and do not yet carry permission for redistribution; see `DATA-PROVENANCE.md`.
CRAN submission should follow only once that permission is granted in writing.

The package is nevertheless kept to CRAN standard, because the checks catch the
class of defect this project was set up to eliminate, and because a package
that already passes them is a stronger thing to put in front of a ministry.
The check results below are therefore maintained as a standing quality gate
rather than as a submission record.

## Test environments

- Windows, R 4.5.3 (local), `R CMD check --as-cran --no-manual`

## R CMD check results

Status: 1 WARNING, 1 NOTE. Both arise from the checking environment rather than
from the package.

**WARNING — `'qpdf' is needed for checks on size reduction of PDFs`**

`qpdf` is not installed on the checking machine. The package ships no PDFs of
its own; its single vignette is HTML. This check cannot run here and is
expected to pass on a machine with `qpdf` available.

**NOTE — `checking for future file timestamps ... unable to verify current time`**

The checking machine has no outbound network access, so R cannot reach the
time server used to validate file timestamps. Not a property of the package.

Every other check returned OK, including: package installation, S3 method
registration, dependencies in R code, Rd completeness and cross-references,
code/documentation consistency, `\usage` sections, contents of `data`, non-ASCII
characters in code and data, LazyData, compressed saves, all examples, the full
test suite, and the building and re-building of the vignette.

## Package size

The installed `data/` directory is 43.3 KB across 12 datasets, stored with xz
compression. No dataset required relocation to `inst/extdata`.

## Downstream dependencies

None; this is a first submission.
