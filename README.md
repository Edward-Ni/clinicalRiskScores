
# clinicalRiskScores

<!-- badges: start -->

[![R-CMD-check](https://github.com/Edward-Ni/clinicalRiskScores/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Edward-Ni/clinicalRiskScores/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

`clinicalRiskScores` is an R package for calculating clinical risk and
comorbidity scores from International Classification of Diseases (ICD)
diagnosis codes.

The package currently supports:

- Hospital Frailty Risk Score (HFRS)
- Charlson Comorbidity Index (CCI)
- Elixhauser Comorbidity Score (ECI)

It provides a flexible framework for ICD diagnosis mapping, condition
classification, and weighted score calculation.

## Features

- Calculate HFRS, Charlson, and Elixhauser scores.
- Support ICD-10 and ICD-10-AM mappings where available.
- Accept custom ICD diagnosis mappings.
- Apply alternative published or user-defined scoring weights.
- Generate binary clinical condition matrices.
- Preserve individuals without matching diagnoses.
- Use built-in HFRS reference weights.
- Calculate multiple scores using a single function.

## Installation

The package is currently under development.

Once published on GitHub, it can be installed using:

``` r
# install.packages("pak")
pak::pak("YOUR_USERNAME/clinicalRiskScores")
```

Replace `YOUR_USERNAME` with the GitHub repository owner.

## Getting started

Load the package:

``` r
library(clinicalRiskScores)
```

### Prepare diagnosis data

The package accepts long-format diagnosis data containing an identifier
and an ICD diagnosis code.

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002", "P003"),
  code = c("F000", "I500", "E119", NA_character_)
)
```

Each individual may have multiple diagnosis records.

### Calculate all clinical scores

``` r
results <- score_all(diagnoses)

print(results)
```

The output contains:

- `id`
- `HFRS`
- `CHARLSON`
- `ELIXHAUSER`

## Hospital Frailty Risk Score

Calculate HFRS using the bundled Gilbert weights:

``` r
hfrs <- score_hfrs(diagnoses)
```

Generate binary HFRS diagnosis indicators:

``` r
hfrs_indicators <- hfrs_matrix(diagnoses)
```

Classify HFRS scores:

``` r
hfrs$HFRS_CATEGORY <- hfrs_categories(hfrs$HFRS)
```

The risk categories are:

| Category     | HFRS    |
|--------------|---------|
| Low          | \< 5    |
| Intermediate | 5 to 15 |
| High         | \> 15   |

## Charlson Comorbidity Index

Calculate the Charlson Comorbidity Index using Quan’s revised weights:

``` r
charlson <- score_charlson(
  diagnoses,
  map = "charlson_icd10_am",
  weights = "quan"
)
```

Generate Charlson condition indicators:

``` r
charlson_indicators <- charlson_matrix(diagnoses)
```

Alternative built-in weights include `"charlson"`.

## Elixhauser Comorbidity Score

Calculate the Elixhauser score using van Walraven weights:

``` r
elixhauser <- score_elixhauser(
  diagnoses,
  map = "elixhauser_icd10_quan",
  weights = "vw"
)
```

Generate Elixhauser condition indicators:

``` r
elixhauser_indicators <- elixhauser_matrix(diagnoses)
```

Alternative built-in weights include `"swiss"`.

## Custom ICD mappings

The package supports user-defined diagnosis mappings.

``` r
custom_mapping <- data.frame(
  code = c("I50", "E119"),
  condition = c("heart_failure", "diabetes"),
  match_type = c("prefix", "exact")
)
```

Validate the mapping:

``` r
validate_mapping(custom_mapping)
```

Map diagnoses to conditions:

``` r
matches <- map_diagnoses(
  diagnoses,
  mapping = custom_mapping
)
```

Generate condition indicators:

``` r
indicators <- condition_matrix(
  x = matches,
  ids = unique(diagnoses$id),
  conditions = unique(custom_mapping$condition)
)
```

## Custom scoring weights

Researchers can supply their own condition weights.

``` r
custom_weights <- data.frame(
  condition = c("heart_failure", "diabetes"),
  weight = c(2, 1)
)
```

Calculate weighted scores:

``` r
custom_scores <- calculate_score(
  x = indicators,
  weights = custom_weights,
  score_name = "CUSTOM_SCORE"
)
```

The weights above are illustrative and are not intended to represent a
published clinical scoring method.

## Reference data

The package includes the Gilbert HFRS reference weights.

``` r
data("hfrs_weights", package = "clinicalRiskScores")

head(hfrs_weights)
```

The dataset contains 109 ICD-10 categories and their corresponding HFRS
weights.

## Documentation

A full documentation website will be available through GitHub Pages
after publication.

## Development

The package is under active development.

Current development includes:

- Automated tests using `testthat`.
- Function documentation using `roxygen2`.
- Package checks using `R CMD check`.
- Website generation using `pkgdown`.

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

MIT License.
