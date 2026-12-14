#~~~ HFRS reference data ####

# Read Gilbert HFRS weights
hfrs_weights <- read.csv(
  "data-raw/gilbert_frailty_weights.csv",
  fileEncoding = "UTF-8-BOM",
  colClasses = c(
    icd_code = "character",
    icd_desc = "character",
    weight = "numeric"
  )
)

# Validate ICD codes and weights
stopifnot(
  nrow(hfrs_weights) == 109L,
  !anyNA(hfrs_weights$icd_code),
  !anyDuplicated(hfrs_weights$icd_code),
  all(nchar(hfrs_weights$icd_code) == 3L),
  is.numeric(hfrs_weights$weight),
  all(is.finite(hfrs_weights$weight))
)

# Save as an package dataset
usethis::use_data(
  hfrs_weights,
  overwrite = TRUE
)
