
# clinicalRiskScores

<!-- badges: start -->

[![R-CMD-check](https://github.com/Edward-Ni/clinicalRiskScores/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Edward-Ni/clinicalRiskScores/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

`clinicalRiskScores` is an R package for calculating clinical risk and
comorbidity scores from International Classification of Diseases (ICD)
diagnosis codes.

The package currently supports three scoring methods:

1.  **Hospital Frailty Risk Score (HFRS)**
2.  **Charlson Comorbidity Index (CCI)**
3.  **Elixhauser Comorbidity Score (ECS)**

It provides reusable tools for diagnosis normalisation, custom ICD
mapping, binary condition indicators, and weighted score calculation.

## Features

- Calculate HFRS, Charlson, and Elixhauser scores individually or
  together.
- Use supported ICD-10 and ICD-10-AM mapping definitions.
- Define custom exact-match or prefix-match ICD mappings through the
  generic mapping engine.
- Apply established or user-defined scoring weights.
- Generate binary clinical condition matrices.
- Preserve identifiers without matching diagnoses and assign zero
  indicators or scores.
- Access 109 bundled Gilbert HFRS ICD-10 categories and weights.

**Scope:** Built-in Charlson and Elixhauser wrappers use mappings
provided by the `comorbidity` package. User-defined mapping tables are
supported by the generic mapping engine and by the HFRS interface; they
are not yet accepted directly by the Charlson or Elixhauser wrappers.
ICD-10-AM code validity is not independently checked against an
edition-specific code list.

## Installation

### Current release status

Version **0.1.0** is being prepared for its first CRAN submission. **It
is not yet available from CRAN.** Install the development version from
GitHub for now.

### Install the development version from GitHub using pak

``` r
install.packages("pak")
pak::pak("Edward-Ni/clinicalRiskScores")
```

### Alternative GitHub installation using remotes

``` r
install.packages("remotes")
remotes::install_github("Edward-Ni/clinicalRiskScores")
```

### Install from CRAN (after acceptance)

Once `clinicalRiskScores` is published on CRAN, users will be able to
run:

``` r
install.packages("clinicalRiskScores")
```

Alternatively, using `pak` with the CRAN package name:

``` r
pak::pak("clinicalRiskScores")
```

These two CRAN installation commands are **future options**, not
currently available installation methods.

## Getting started

``` r
library(clinicalRiskScores)
```

### Prepare diagnosis data

The package accepts long-format diagnosis data containing an identifier
and an ICD diagnosis code. Each identifier may have multiple diagnosis
records.

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002", "P003"),
  code = c("F000", "I500", "E119", NA_character_)
)
```

The examples use synthetic diagnosis data and do not represent real
patients.

### Calculate all three scores

``` r
results <- score_all(diagnoses)
print(results)
```

The output contains `id`, `HFRS`, `CHARLSON`, and `ELIXHAUSER`. Each
identifier appears once.

## Hospital Frailty Risk Score

Calculate HFRS using the bundled Gilbert weights:

``` r
hfrs <- score_hfrs(diagnoses)
```

Generate binary HFRS category indicators:

``` r
hfrs_indicators <- hfrs_matrix(diagnoses)
```

Classify scores:

``` r
hfrs$HFRS_CATEGORY <- hfrs_categories(hfrs$HFRS)
```

| Category     | HFRS score         |
|--------------|--------------------|
| Low          | \< 5               |
| Intermediate | 5 to 15, inclusive |
| High         | \> 15              |

Each three-character HFRS ICD category contributes its weight at most
once per identifier.

## Charlson Comorbidity Index

Calculate the Charlson score using the Australian ICD-10 modification
and revised Quan weights:

``` r
charlson <- score_charlson(
  diagnoses,
  map = "charlson_icd10_am",
  weights = "quan",
  assign0 = TRUE
)
```

Generate Charlson indicators:

``` r
charlson_indicators <- charlson_matrix(diagnoses)
```

The alternative built-in weighting method is `weights = "charlson"` for
the original Charlson weights. The `assign0` option applies relevant
severity hierarchies.

## Elixhauser Comorbidity Score

Calculate the Elixhauser score using van Walraven weights:

``` r
elixhauser <- score_elixhauser(
  diagnoses,
  map = "elixhauser_icd10_quan",
  weights = "vw",
  assign0 = TRUE
)
```

Generate Elixhauser indicators:

``` r
elixhauser_indicators <- elixhauser_matrix(diagnoses)
```

The alternative built-in weighting method is `weights = "swiss"`. Some
weighting systems assign negative weights.

## Custom ICD mappings

Define a mapping table with `code`, `condition`, and `match_type`
columns:

``` r
custom_mapping <- data.frame(
  code = c("I50", "E119"),
  condition = c("heart_failure", "diabetes"),
  match_type = c("prefix", "exact")
)

validated_mapping <- validate_mapping(custom_mapping)

matches <- map_diagnoses(
  diagnoses,
  mapping = validated_mapping
)

indicators <- condition_matrix(
  x = matches,
  ids = unique(diagnoses$id),
  conditions = unique(validated_mapping$condition)
)
```

These are illustrative definitions, not a complete validated comorbidity
classification. Prefix rules should be selected according to the
intended ICD classification and edition.

## Custom scoring weights

Define a complete weight table for the condition columns:

``` r
custom_weights <- data.frame(
  condition = c("heart_failure", "diabetes"),
  weight = c(2, 1)
)

custom_scores <- calculate_score(
  x = indicators,
  weights = custom_weights,
  score_name = "CUSTOM_SCORE"
)
```

These weights are illustrative, not published clinical weights.
`calculate_score()` requires a weight for every condition column and
accepts positive, negative, and zero values.

## Reference data

The package includes Gilbert HFRS reference weights for 109
three-character ICD-10 categories:

``` r
data("hfrs_weights", package = "clinicalRiskScores")
head(hfrs_weights)
```

The dataset contains `icd_code`, `icd_desc`, and `weight` columns. Its
provenance and suitability for the intended coding system should be
reviewed before research use.

## Documentation

The documentation website is live at:

[clinicalRiskScores
documentation](https://edward-ni.github.io/clinicalRiskScores/)

The website provides function reference pages and tutorials:

- [Getting
  Started](https://edward-ni.github.io/clinicalRiskScores/articles/getting-started.html)
- [Custom ICD Diagnosis
  Mappings](https://edward-ni.github.io/clinicalRiskScores/articles/custom-icd-mappings.html)
- [Custom Clinical Scoring
  Weights](https://edward-ni.github.io/clinicalRiskScores/articles/custom-scoring-weights.html)

## Development

The package is maintained at
[Edward-Ni/clinicalRiskScores](https://github.com/Edward-Ni/clinicalRiskScores).

Development uses:

- `testthat` for automated tests.
- `roxygen2` for function and dataset documentation.
- `R CMD check` for package validation.
- GitHub Actions for cross-platform checks and `pkgdown` deployment.

Version **0.1.0** is a pre-CRAN release candidate. CRAN availability
will be updated here after acceptance.

## References

Gilbert T, Neuburger J, Kraindler J, et al. (2018). Development and
validation of a Hospital Frailty Risk Score focusing on older people in
acute care settings using electronic hospital records: an observational
study. *The Lancet*, 391(10132), 1775–1782.

Charlson ME, Pompei P, Ales KL, MacKenzie CR. (1987). A new method of
classifying prognostic comorbidity in longitudinal studies: development
and validation. *Journal of Chronic Diseases*, 40(5), 373–383.

Quan H, Li B, Couris CM, et al. (2011). Updating and validating the
Charlson Comorbidity Index and Score for risk adjustment in hospital
discharge abstracts using data from six countries. *American Journal of
Epidemiology*, 173(6), 676–682.

van Walraven C, Austin PC, Jennings A, Quan H, Forster AJ. (2009). A
modification of the Elixhauser comorbidity measures into a point system
for hospital death using administrative data. *Medical Care*, 47(6),
626–633.

## License

MIT License. See `LICENSE.md`.
