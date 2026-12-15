# Changelog

## clinicalRiskScores 0.1.0

### Initial release

This is the first release of clinicalRiskScores, an R package for
calculating clinical risk and comorbidity scores from International
Classification of Diseases (ICD) diagnosis codes.

### Clinical risk and comorbidity scores

#### Hospital Frailty Risk Score (HFRS)

- Added
  [`score_hfrs()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/score_hfrs.md)
  for calculating the Hospital Frailty Risk Score using ICD diagnosis
  codes.
- Added
  [`hfrs_matrix()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/hfrs_matrix.md)
  for generating binary HFRS diagnosis-category indicators.
- Added
  [`hfrs_categories()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/hfrs_categories.md)
  for classifying HFRS scores into low, intermediate, and high-risk
  categories.
- Included the Gilbert HFRS reference dataset containing 109 ICD-10
  categories and associated scoring weights.
- Added support for user-defined HFRS weights.

#### Charlson Comorbidity Index (CCI)

- Added
  [`charlson_matrix()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/charlson_matrix.md)
  for generating 17 binary Charlson comorbidity indicators.
- Added
  [`score_charlson()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/score_charlson.md)
  for calculating the Charlson Comorbidity Index.
- Supported established ICD-10 mappings, including the Australian ICD-10
  modification.
- Supported original Charlson and revised Quan weights.
- Added support for user-defined Charlson weights.
- Implemented relevant comorbidity hierarchy rules.

#### Elixhauser Comorbidity Score (ECS)

- Added
  [`elixhauser_matrix()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/elixhauser_matrix.md)
  for generating 31 binary Elixhauser comorbidity indicators.
- Added
  [`score_elixhauser()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/score_elixhauser.md)
  for calculating weighted Elixhauser scores.
- Supported van Walraven and Swiss weighting methods.
- Added support for user-defined Elixhauser weights, including positive,
  negative, and zero values.
- Implemented relevant comorbidity hierarchy rules.

### Combined clinical risk scoring

- Added
  [`score_all()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/score_all.md)
  for calculating HFRS, Charlson, and Elixhauser scores together.
- Supported independent mapping and weighting settings for each scoring
  method.
- Preserved the original identifier order.
- Retained individuals without valid diagnoses and assigned zero scores
  where appropriate.

### ICD diagnosis validation and mapping

- Added
  [`normalise_icd()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/normalise_icd.md)
  for standardising ICD codes.
- Added
  [`validate_diagnoses()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/validate_diagnoses.md)
  for validating long-format diagnosis data.
- Added
  [`validate_mapping()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/validate_mapping.md)
  for validating user-defined ICD mapping tables.
- Added
  [`map_diagnoses()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/map_diagnoses.md)
  for mapping diagnosis codes to clinical conditions.
- Supported exact and prefix ICD matching.
- Supported mapping individual diagnoses to multiple clinical
  conditions.
- Added tools for generating binary condition matrices.

### Flexible scoring framework

- Added
  [`condition_matrix()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/condition_matrix.md)
  for constructing binary condition indicators.
- Added
  [`validate_weights()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/validate_weights.md)
  for validating user-defined scoring weights.
- Added
  [`calculate_score()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/calculate_score.md)
  for calculating weighted scores from condition matrices.
- Supported alternative published and research-specific weighting
  methods.
- Supported positive, negative, and zero weights.

### Reference data

- Included the Gilbert Hospital Frailty Risk Score reference dataset.
- Provided a reproducible reference-data preparation script.
- Added validation tests for reference-data integrity.

### Documentation

- Added roxygen2 documentation for exported functions and reference
  datasets.
- Added a README with installation instructions and practical examples.
- Added three package vignettes:
  - Getting Started with clinicalRiskScores
  - Custom ICD Diagnosis Mappings
  - Custom Clinical Scoring Weights
- Published a pkgdown documentation website.

### Testing and quality assurance

- Added automated unit tests using testthat.
- Implemented regression tests against established Charlson and
  Elixhauser implementations.
- Added validation for missing diagnoses, condition indicators, and
  custom scoring weights.
- Configured automated R CMD checks using GitHub Actions.
- Validated the package on Windows, macOS, and Linux.
- Completed additional R-hub and Windows R-devel checks.
- Added automated spelling validation.

### Availability

- Source code is available on GitHub.
- Documentation is available through GitHub Pages.
- Version 0.1.0 is being prepared for its first submission to CRAN.
