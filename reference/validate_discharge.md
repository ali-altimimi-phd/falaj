# Validate a falaj discharge table

Checks the structural assumptions every downstream function relies on
and fails loudly rather than letting a malformed table propagate.
Specifically: required columns are present; \`date\` is a \`Date\`;
there are no duplicated dates; discharge is positive and finite; and the
two unit columns agree to within floating-point tolerance.

## Usage

``` r
validate_discharge(x, max_q_m3s = 10)
```

## Arguments

- x:

  A data frame as returned by \[read_falaj_discharge()\].

- max_q_m3s:

  Upper sanity bound on discharge, in cubic metres per second. Values
  above it raise an error.

## Value

\`x\`, invisibly, if every check passes; otherwise an error.

## Details

A falaj fed by groundwater does not stop flowing, so a non-positive
discharge indicates a data error rather than a dry falaj, and is treated
as such. The upper bound is a sanity limit, not a physical one.

## Examples

``` r
validate_discharge(daris_q)
```
