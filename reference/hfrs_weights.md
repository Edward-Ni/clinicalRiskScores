# Hospital Frailty Risk Score (HFRS) Weights

Reference weights for calculating the Hospital Frailty Risk Score (HFRS)
developed by Gilbert et al. (2018).

## Usage

``` r
hfrs_weights
```

## Format

A data frame with 109 rows and 3 columns:

- icd_code:

  Three-character ICD-10 diagnosis category.

- icd_desc:

  Description of the ICD-10 diagnosis category.

- weight:

  Numeric weight assigned to the diagnosis category.

## Source

Gilbert T, Neuburger J, Kraindler J, et al. (2018). Development and
validation of a Hospital Frailty Risk Score focusing on older people in
acute care settings using electronic hospital records: an observational
study. The Lancet, 391(10132), 1775-1782.

## Details

The dataset contains 109 three-character ICD-10 diagnosis categories and
their corresponding HFRS weights.

Each ICD-10 category contributes its weight at most once per individual
or index record, regardless of how many diagnoses belong to that
category.

The HFRS is calculated by summing the weights associated with the
identified diagnosis categories.

## Examples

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
