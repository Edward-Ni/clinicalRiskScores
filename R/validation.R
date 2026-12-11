#' Normalise ICD Diagnosis Codes
#'
#' Standardises ICD diagnosis codes by removing surrounding whitespace,
#' converting letters to uppercase, and removing decimal points.
#'
#' @param code A character vector of ICD diagnosis codes.
#'
#' @return A character vector of normalised ICD codes.
#'   Missing and empty codes are returned as NA_character_.
#'
#' @examples
#' normalise_icd(c("i50.0", " E11.9 ", "j44", NA, ""))
#'
#' @export
normalise_icd <- function(code) {

  code <- toupper(trimws(as.character(code)))

  code <- gsub(".", "", code, fixed = TRUE)

  code[!is.na(code) & !nzchar(code)] <- NA_character_

  code
}

#' Validate and Prepare ICD Diagnosis Data
#'
#' Validates long-format diagnosis data and standardises ICD codes.
#' Removes missing diagnosis codes and duplicate ID-code combinations.
#'
#' @param x A data frame containing diagnosis records.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#'
#' @return A data frame containing two columns:
#'   id and code, with standardised diagnosis codes.
#'
#' @examples
#' diagnoses <- data.frame(
#'   patient = c("P001", "P001", "P002"),
#'   diagnosis = c("i50.0", "I500", "E11.9")
#' )
#'
#' validate_diagnoses(
#'   diagnoses,
#'   id = "patient",
#'   code = "diagnosis"
#' )
#'
#' @export
validate_diagnoses <- function(x, id = "id", code = "code") {

  # Check input structure
  if (!is.data.frame(x)) {
    stop("x must be a data frame.", call. = FALSE)
  }

  if (!all(c(id, code) %in% names(x))) {
    stop("Specified id and code columns must exist in x.", call. = FALSE)
  }

  # Check identifiers
  if (anyNA(x[[id]])) {
    stop("Identifier column must not contain missing values.", call. = FALSE)
  }

  # Standardise diagnosis codes
  result <- data.frame(
    id = x[[id]],
    code = normalise_icd(x[[code]])
  )

  # Remove missing diagnosis codes
  result <- result[!is.na(result$code), , drop = FALSE]

  # Remove duplicate ID-code combinations
  result <- unique(result)

  # Reset row numbers
  rownames(result) <- NULL

  result
}
