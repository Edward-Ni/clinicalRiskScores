# Custom ICD Diagnosis Mappings

## Introduction

`clinicalRiskScores` provides a flexible framework for mapping ICD-coded
diagnoses to clinical conditions.

Researchers can define their own ICD mappings without modifying the
package source code.

This is useful when working with:

- ICD-10
- ICD-10-AM
- Different ICD coding editions
- Published comorbidity classification algorithms
- Custom research definitions

The mapping engine is independent of the scoring weights.

## Load the package

``` r

library(clinicalRiskScores)
```

## Prepare diagnosis data

The package accepts long-format diagnosis data.

``` r

diagnoses <- data.frame(
  id = c("P001", "P001", "P002", "P003"),
  code = c("I500", "E119", "I501", "J440")
)

diagnoses
#>     id code
#> 1 P001 I500
#> 2 P001 E119
#> 3 P002 I501
#> 4 P003 J440
```

Each identifier can have multiple diagnosis records.

## Define a custom ICD mapping

A mapping table requires three columns:

- `code`: ICD diagnosis code or prefix.
- `condition`: Clinical condition identifier.
- `match_type`: Either `exact` or `prefix`.

``` r

custom_mapping <- data.frame(
  code = c("I50", "E119", "J440"),
  condition = c(
    "heart_failure",
    "diabetes",
    "chronic_pulmonary"
  ),
  match_type = c("prefix", "exact", "exact")
)

custom_mapping
#>   code         condition match_type
#> 1  I50     heart_failure     prefix
#> 2 E119          diabetes      exact
#> 3 J440 chronic_pulmonary      exact
```

These mappings are illustrative and should not be treated as complete
published comorbidity definitions.

## Validate the mapping

``` r

validated_mapping <- validate_mapping(custom_mapping)

validated_mapping
#>   code         condition match_type
#> 1  I50     heart_failure     prefix
#> 2 E119          diabetes      exact
#> 3 J440 chronic_pulmonary      exact
```

The function checks required columns, standardises ICD codes, validates
matching rules, and removes duplicate definitions.

## Exact and prefix matching

### Exact matching

An exact rule matches only the specified diagnosis code.

For example:

``` text
E119 -> E119
```

### Prefix matching

A prefix rule matches diagnosis codes beginning with the specified
prefix.

For example:

``` text
I50 -> I500, I501, I509
```

Prefix matching is useful when a published definition includes all
subcategories of a particular ICD category.

However, it should only be used when supported by the intended clinical
classification methodology.

## Map diagnoses to conditions

``` r

matches <- map_diagnoses(
  x = diagnoses,
  id = "id",
  code = "code",
  mapping = validated_mapping
)

matches
#>     id code         condition
#> 1 P001 I500     heart_failure
#> 2 P002 I501     heart_failure
#> 3 P001 E119          diabetes
#> 4 P003 J440 chronic_pulmonary
```

The output contains:

- `id`
- `code`
- `condition`

Each row represents a matched diagnosis-condition combination.

## Generate binary condition indicators

We can convert the matched diagnoses into a condition matrix.

``` r

indicators <- condition_matrix(
  x = matches,
  ids = unique(diagnoses$id),
  conditions = unique(validated_mapping$condition)
)

indicators
#>     id heart_failure diabetes chronic_pulmonary
#> 1 P001             1        1                 0
#> 2 P002             1        0                 0
#> 3 P003             0        0                 1
```

Each condition is counted once per identifier.

Individuals without a matching condition receive zero indicators.

## Multiple conditions per ICD code

A diagnosis can map to more than one condition.

``` r

multiple_mapping <- data.frame(
  code = c("I500", "I500"),
  condition = c(
    "heart_failure",
    "cardiovascular"
  ),
  match_type = c("exact", "exact")
)

map_diagnoses(
  x = diagnoses,
  mapping = multiple_mapping
)
#>     id code      condition
#> 1 P001 I500  heart_failure
#> 2 P001 I500 cardiovascular
```

The mapping engine preserves both condition assignments.

Whether both should contribute to a score depends on the specific
scoring methodology.

## Apply custom scoring weights

Once a condition matrix has been created, custom weights can be applied.

``` r

custom_weights <- data.frame(
  condition = c(
    "heart_failure",
    "diabetes",
    "chronic_pulmonary"
  ),
  weight = c(2, 1, 3)
)

custom_scores <- calculate_score(
  x = indicators,
  weights = custom_weights,
  score_name = "CUSTOM_SCORE"
)

custom_scores
#>     id CUSTOM_SCORE
#> 1 P001            3
#> 2 P002            2
#> 3 P003            3
```

These weights are illustrative.

## Working with ICD-10-AM

ICD-10-AM is an Australian modification of ICD-10.

When creating ICD-10-AM mappings:

1.  Identify the ICD-10-AM edition used by the source data.
2.  Use mapping definitions appropriate to that edition.
3.  Verify whether codes require exact or prefix matching.
4.  Document the mapping source and publication.
5.  Validate the resulting condition indicators.

The generic mapping engine accepts ICD-10-AM codes, but it does not
currently verify code validity against an official ICD-10-AM edition.

## Relationship to Charlson and Elixhauser

The package provides established Charlson and Elixhauser mappings
through the `comorbidity` package.

For example:

``` r

charlson_matrix(
  diagnoses,
  map = "charlson_icd10_am"
)
#>     id mi chf pvd cevd dementia cpd rheumd pud mld diab diabwc hp rend canc
#> 1 P001  0   1   0    0        0   0      0   0   0    1      0  0    0    0
#> 2 P002  0   1   0    0        0   0      0   0   0    0      0  0    0    0
#> 3 P003  0   0   0    0        0   1      0   0   0    0      0  0    0    0
#>   msld metacanc aids
#> 1    0        0    0
#> 2    0        0    0
#> 3    0        0    0
```

The generic custom mapping engine is separate from these established
scoring wrappers.

Custom Charlson or Elixhauser mappings must also account for condition
definitions, hierarchy rules, and weights before their scores can be
considered equivalent to published methods.

## Summary

This tutorial demonstrated how to:

1.  Create custom ICD mapping tables.
2.  Validate mapping definitions.
3.  Apply exact and prefix matching.
4.  Generate binary condition indicators.
5.  Map one diagnosis to multiple conditions.
6.  Apply custom scoring weights.
7.  Prepare edition-specific ICD-10-AM mappings.

Always verify custom mapping definitions against the relevant clinical
methodology before research use.
