# Custom Clinical Scoring Weights

## Introduction

`clinicalRiskScores` supports established and user-defined weighting
methods for calculating clinical risk and comorbidity scores.

Researchers can customise scoring weights independently of ICD diagnosis
mappings.

This is useful for:

- Reproducing published scoring methods.
- Comparing alternative weighting systems.
- Applying weights developed for different populations.
- Developing and evaluating research-specific scores.

Custom weights should be validated against the intended clinical
methodology before use.

## Load the package

``` r

library(clinicalRiskScores)
```

## Understanding weighted clinical scores

A weighted clinical score is calculated as:

``` math
S_i = \sum_{j=1}^{m} X_{ij} w_j
```

Where:

- $`S_i`$ is the score for individual $`i`$.
- $`X_{ij}`$ indicates whether condition $`j`$ is present.
- $`w_j`$ is the weight assigned to condition $`j`$.

Each condition contributes its weight at most once per individual.

## Prepare a condition matrix

Consider the following synthetic data:

``` r

indicators <- data.frame(
  id = c("P001", "P002", "P003"),
  heart_failure = c(1L, 1L, 0L),
  diabetes = c(1L, 0L, 0L),
  renal_disease = c(0L, 1L, 0L)
)

indicators
#>     id heart_failure diabetes renal_disease
#> 1 P001             1        1             0
#> 2 P002             1        0             1
#> 3 P003             0        0             0
```

Each condition is represented by a binary indicator.

## Define custom weights

Custom weights must be supplied as a data frame containing two columns:

- `condition`: Condition identifier.
- `weight`: Numeric scoring weight.

``` r

custom_weights <- data.frame(
  condition = c(
    "heart_failure",
    "diabetes",
    "renal_disease"
  ),
  weight = c(2, 1, 3)
)

custom_weights
#>       condition weight
#> 1 heart_failure      2
#> 2      diabetes      1
#> 3 renal_disease      3
```

These weights are illustrative.

## Validate custom weights

Before calculating scores, validate the weighting table.

``` r

validated_weights <- validate_weights(custom_weights)

validated_weights
#>       condition weight
#> 1 heart_failure      2
#> 2      diabetes      1
#> 3 renal_disease      3
```

The function checks:

- Required columns.
- Missing condition names.
- Duplicate conditions.
- Numeric weight values.
- Missing or infinite weights.

## Calculate weighted scores

``` r

results <- calculate_score(
  x = indicators,
  weights = validated_weights,
  score_name = "CUSTOM_SCORE"
)

results
#>     id CUSTOM_SCORE
#> 1 P001            3
#> 2 P002            5
#> 3 P003            0
```

Expected scores:

| ID   | Score |
|------|------:|
| P001 |     3 |
| P002 |     5 |
| P003 |     0 |

## Weight alignment

The scoring engine matches weights by condition name, not by row
position.

``` r

reordered_weights <- custom_weights[c(3, 1, 2), ]

calculate_score(
  x = indicators,
  weights = reordered_weights
)
#>     id score
#> 1 P001     3
#> 2 P002     5
#> 3 P003     0
```

Reordering the weight table does not change the scores.

## Negative and zero weights

Some clinical scoring systems allow negative weights.

For example, certain Elixhauser weighting methods include negative
values.

``` r

negative_weights <- data.frame(
  condition = c(
    "heart_failure",
    "diabetes",
    "renal_disease"
  ),
  weight = c(3, -2, 0)
)

calculate_score(
  x = indicators,
  weights = negative_weights
)
#>     id score
#> 1 P001     1
#> 2 P002     3
#> 3 P003     0
```

Negative and zero weights are accepted.

## Missing weights

Every condition column in the indicator matrix must have a corresponding
weight.

For example:

``` r

incomplete_weights <- data.frame(
  condition = "heart_failure",
  weight = 2
)

calculate_score(
  x = indicators,
  weights = incomplete_weights
)
```

This produces an error because weights for `diabetes` and
`renal_disease` are missing.

The package does not silently replace missing weights with zero.

## Custom HFRS weights

The package includes Gilbert’s HFRS weights.

``` r

data("hfrs_weights", package = "clinicalRiskScores")

head(hfrs_weights)
#>   icd_code
#> 1      F00
#> 2      G81
#> 3      G30
#> 4      I69
#> 5      R29
#> 6      N39
#>                                                                                              icd_desc
#> 1                                                                     Dementia in Alzheimer's disease
#> 2                                                                                          Hemiplegia
#> 3                                                                                 Alzheimer's disease
#> 4                                               Sequelae of cerebrovascular disease (secondary codes)
#> 5 Other symptoms and signs involving the nervous and musculoskeletal systems (R29·6 Tendency to fall)
#> 6       Other disorders of urinary system (includes urinary tract infection and urinary incontinence)
#>   weight
#> 1    7.1
#> 2    4.4
#> 3    4.0
#> 4    3.7
#> 5    3.6
#> 6    3.2
```

Researchers can supply alternative HFRS weights.

``` r

diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("F000", "G810", "F001")
)

custom_hfrs_weights <- data.frame(
  icd_code = c("F00", "G81"),
  weight = c(5, 2)
)

score_hfrs(
  x = diagnoses,
  weights = custom_hfrs_weights
)
#>     id HFRS
#> 1 P001    7
#> 2 P002    5
```

These weights are illustrative.

When using alternative HFRS weights, researchers should ensure the ICD
category definitions are consistent with the intended scoring method.

## Charlson weighting methods

The package supports two established Charlson weighting systems through
the `comorbidity` package:

- Original Charlson weights (1987).
- Revised Quan weights (2011).

``` r

score_charlson(
  x = diagnoses,
  weights = "charlson"
)
#>     id CHARLSON
#> 1 P001        3
#> 2 P002        1

score_charlson(
  x = diagnoses,
  weights = "quan"
)
#>     id CHARLSON
#> 1 P001        4
#> 2 P002        2
```

Custom Charlson weights can also be supplied.

A complete custom weighting table must include all 17 Charlson
conditions.

``` r

charlson_conditions <- names(charlson_matrix(diagnoses))[-1]

charlson_custom_weights <- data.frame(
  condition = charlson_conditions,
  weight = rep(0, length(charlson_conditions))
)

charlson_custom_weights$weight[
  charlson_custom_weights$condition == "chf"
] <- 2

score_charlson(
  x = diagnoses,
  weights = charlson_custom_weights
)
#>     id CHARLSON
#> 1 P001        0
#> 2 P002        0
```

The custom weights above are illustrative.

## Elixhauser weighting methods

The package supports:

- Van Walraven weights (2009).
- Swiss Elixhauser weights (2021).
- User-defined weights.

``` r

score_elixhauser(
  x = diagnoses,
  weights = "vw"
)
#>     id ELIXHAUSER
#> 1 P001          7
#> 2 P002          0

score_elixhauser(
  x = diagnoses,
  weights = "swiss"
)
#>     id ELIXHAUSER
#> 1 P001         11
#> 2 P002          0
```

Custom weights must cover all 31 Elixhauser conditions.

``` r

elixhauser_conditions <- names(elixhauser_matrix(diagnoses))[-1]

elixhauser_custom_weights <- data.frame(
  condition = elixhauser_conditions,
  weight = rep(0, length(elixhauser_conditions))
)

elixhauser_custom_weights$weight[
  elixhauser_custom_weights$condition == "chf"
] <- 5

score_elixhauser(
  x = diagnoses,
  weights = elixhauser_custom_weights
)
#>     id ELIXHAUSER
#> 1 P001          0
#> 2 P002          0
```

## Important methodological considerations

Changing scoring weights does not necessarily reproduce a published
clinical risk index.

Researchers must also consider:

1.  ICD classification and edition.
2.  Diagnosis-to-condition mapping.
3.  Condition hierarchy rules.
4.  Inclusion and exclusion criteria.
5.  Weighting methodology.
6.  Study population and validation setting.

For example, two studies may use different ICD mappings even when they
apply the same Charlson weighting method.

## Reproducibility

When reporting results, document:

- The ICD coding system and edition.
- The mapping algorithm.
- The scoring weights.
- Whether hierarchy rules were applied.
- The package version.
- The original methodological references.

## Summary

This tutorial demonstrated how to:

1.  Define custom scoring weights.
2.  Validate weighting tables.
3.  Calculate weighted clinical scores.
4.  Use negative and zero weights.
5.  Customise HFRS weights.
6.  Apply alternative Charlson weights.
7.  Apply alternative Elixhauser weights.
8.  Reproduce scoring methods transparently.
