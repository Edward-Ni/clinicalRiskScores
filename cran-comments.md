## Submission

This is the first CRAN submission of clinicalRiskScores,
version 0.1.0.

## R CMD check results

Local checks were performed on:

- Windows 11 x64
- R 4.6.1
- R CMD check --as-cran

Results:

0 errors | 0 warnings | 1 NOTE

The NOTE concerns the first CRAN submission.

## Windows R-devel check

The package was checked using CRAN win-builder on:

- Windows Server 2022 x64
- R-devel (2026-12-14 r91093)

Results:

0 errors | 0 warnings | 1 NOTE

The NOTE concerns:

- New CRAN submission.
- Possibly misspelled technical terms in DESCRIPTION:
  Charlson, Elixhauser, HFRS, and ICD.

These are established clinical scoring names and
abbreviations, not spelling errors.

The package also passed its local spelling check
using the spelling package and a custom dictionary.

## GitHub Actions checks

Automated R CMD checks passed on:

- Windows, R release
- macOS, R release
- Ubuntu, R development
- Ubuntu, R release
- Ubuntu, R previous release

All five jobs completed successfully.

## R-hub checks

Additional checks were performed using R-hub 2.0.1.

Platforms:

- Windows
- Linux

Both checks passed.

## Package validation

The package has been validated for:

- Package installation and loading
- R code and dependencies
- Function documentation
- Automated unit tests
- Reference datasets
- Documentation examples
- Vignette building
- PDF and HTML documentation

The package includes automated tests using testthat
and three vignettes.

## Package functionality

clinicalRiskScores provides functions for calculating:

- Hospital Frailty Risk Score (HFRS)
- Charlson Comorbidity Index (CCI)
- Elixhauser Comorbidity Score (ECS)

The package supports:

- ICD-10 and supported ICD-10-AM mappings
- User-defined ICD diagnosis mappings
- Exact and prefix diagnosis matching
- Binary condition indicators
- Alternative published scoring weights
- User-defined scoring weights
- Combined clinical risk scoring

The package includes 109 ICD-10 categories and
associated Hospital Frailty Risk Score reference weights.

## Downstream dependencies

There are no known reverse dependencies because
this is the first CRAN submission.

## Additional information

Package version: 0.1.0

License: MIT

Repository:
https://github.com/Edward-Ni/clinicalRiskScores

Documentation:
https://edward-ni.github.io/clinicalRiskScores/
