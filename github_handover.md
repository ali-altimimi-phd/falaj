# Publishing falaj to GitHub

Everything below runs on your machine. I have not run git against your
repository: a sandboxed git can change how git behaves there, and the
first commit of this work is yours to make.

Target: **<https://github.com/ziyana-alrawahi-phd/falaj>**

------------------------------------------------------------------------

## 1. Create the repository

On GitHub, create `falaj` under the `ziyana-alrawahi-phd` account.

**Make it private to begin with.** The bundled datasets originate with
agencies of the Government of the Sultanate of Oman and carry no
redistribution licence. `DATA-PROVENANCE.md` records this. Make it
public only once the Ministry has approved redistribution in writing.

Add `ali-altimimi-phd` as a collaborator with write access.

## 2. Unpack and push

Unpack `falaj_pkg_source.tar.gz`; it contains the complete `falaj/`
directory.

``` bash
cd falaj

git init
git branch -M main
git config user.name  "Ali Al-Timimi"
git config user.email "274135163+ali-altimimi-phd@users.noreply.github.com"

git add -A
git status --short | head -40          # look before you commit

git commit -m "falaj 0.2.0

R package for the study of Omani aflaj: ingest, antecedent recharge,
trend inference corrected for serial correlation, changepoint detection,
water quality indices, satellite rainfall diagnostics, and 20 datasets."

git remote add origin https://github.com/ziyana-alrawahi-phd/falaj.git
git push -u origin main
```

Check before pushing that no ministry spreadsheet has crept in:

``` bash
git ls-files | grep -iE '\.(xlsx?|duckdb)$'      # expect nothing
git ls-files | grep -iE '\.(csv|rds)$'           # expect only data-raw/source/
```

The `.rda` files under `data/` **are** meant to be there — they are the
package’s datasets — which is exactly why the repository stays private
until the Ministry approves.

## 3. Turn on the two workflows

Both are already in `.github/workflows/`:

- **`R-CMD-check.yaml`** runs `R CMD check` on Linux, Windows and macOS
  on every push.
- **`pkgdown.yaml`** builds the documentation site and pushes it to a
  `gh-pages` branch.

They run automatically on the first push. After `pkgdown` succeeds once,
set the site live: **Settings → Pages → Source: Deploy from a branch →
`gh-pages` → `/ (root)`**. The site then appears at
`https://ziyana-alrawahi-phd.github.io/falaj/`, which is already
declared in `DESCRIPTION`.

I could not build the site here: pkgdown fetches its Bootstrap and
JavaScript assets from a CDN, and this sandbox has no outbound network.
The workflow does it on GitHub in about three minutes. If you would
rather build it locally:

``` r

# install.packages("pkgdown")
pkgdown::build_site()
```

`_pkgdown.yml` is written and groups the reference index into ten themed
sections, so either route gives the same site.

## 4. Install and check

``` r

# install.packages("remotes")
remotes::install_github("ziyana-alrawahi-phd/falaj")
```

For a private repository, each collaborator needs a personal access
token:

``` r

remotes::install_github("ziyana-alrawahi-phd/falaj",
                        auth_token = Sys.getenv("GITHUB_PAT"))
```

## 5. What to send the Ministry

Three documents, in this order:

1.  **`users_guide.md`** — what the package is, and that it is not
    specific to falaj Daris or to one study.
2.  **`ministry_data_request.md`** — the five open questions and the
    twelve records that would close them, with the three we would ask
    for first.
3.  **`DATA-PROVENANCE.md`** — every dataset’s origin, every
    transformation, every known defect. This is the document that asks
    for permission to redistribute.

`code_review_report.md` and `satellite_verdict.md` are supporting
material if they want the detail.

------------------------------------------------------------------------

## Check status, for the record

`R CMD check --as-cran` on this build: **1 WARNING, 2 NOTEs**, all three
environmental to the machine it ran on.

| Message | Cause |
|----|----|
| WARNING: `qpdf` is needed for checks on size reduction of PDFs | `qpdf` is not installed here. The package ships no PDFs; the vignettes are HTML. |
| NOTE: CRAN incoming feasibility — possibly invalid URLs | No outbound network, so the GitHub URLs could not be resolved. They will resolve once the repository exists. |
| NOTE: unable to verify current time | No outbound network. |

Everything substantive passed: installation, Rd files and
cross-references, `\usage` sections, code and documentation consistency,
contents of `data`, non-ASCII checks, LazyData, compressed saves, all
examples, the full test suite of 431 assertions, and both vignettes
built and re-built.

The `R-CMD-check` workflow will give you a clean three-platform result
with network available, which is the one worth showing anybody.

## When you are ready for CRAN

`cran-comments.md` currently states that the package is not ready to
submit, which is correct while the data has no redistribution licence.
When that changes, the only blockers remaining are the two environmental
messages above, both of which disappear on a normal machine.
