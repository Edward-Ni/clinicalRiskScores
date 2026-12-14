# Normalise ICD Diagnosis Codes

Standardises ICD diagnosis codes by removing surrounding whitespace,
converting letters to uppercase, and removing decimal points.

## Usage

``` r
normalise_icd(code)
```

## Arguments

- code:

  A character vector of ICD diagnosis codes.

## Value

A character vector of normalised ICD codes. Missing and empty codes are
returned as NA_character\_.

## Examples

``` r
normalise_icd(c("i50.0", " E11.9 ", "j44", NA, ""))
#> [1] "I500" "E119" "J44"  NA     NA    
```
