#' Validate ICD Diagnosis Mapping
#'
#' Validates and standardises a user-supplied ICD diagnosis
#' mapping table. Supports exact and prefix code matching.
#'
#' @param mapping A data frame containing ICD mapping definitions.
#'
#' @return A data frame with three columns:
#'   code, condition, and match_type.
#'
#' @examples
#' mapping <- data.frame(
#'   code = c("I500", "I50", "E119"),
#'   condition = c("heart_failure", "heart_failure", "diabetes"),
#'   match_type = c("exact", "prefix", "exact")
#' )
#'
#' validate_mapping(mapping)
#'
#' @export
validate_mapping <- function(mapping) {

  # Check input structure
  if (!is.data.frame(mapping)) {
    stop("mapping must be a data frame.", call. = FALSE)
  }

  required <- c("code", "condition", "match_type")

  if (!all(required %in% names(mapping))) {
    stop("mapping must contain code, condition, and match_type.",
         call. = FALSE)
  }

  # Standardise ICD codes
  result <- data.frame(
    code = normalise_icd(mapping$code),
    condition = trimws(as.character(mapping$condition)),
    match_type = tolower(trimws(as.character(mapping$match_type)))
  )

  # Validate mapping values
  if (anyNA(result$code)) {
    stop("Mapping codes must not be missing.", call. = FALSE)
  }

  if (anyNA(result$condition) || any(!nzchar(result$condition))) {
    stop("Mapping conditions must not be missing or empty.",
         call. = FALSE)
  }

  if (anyNA(result$match_type) ||
      any(!result$match_type %in% c("exact", "prefix"))) {
    stop("match_type must be 'exact' or 'prefix'.",
         call. = FALSE)
  }

  # Remove duplicate mapping definitions
  result <- unique(result)

  rownames(result) <- NULL

  result
}

#' Map ICD Diagnoses to Clinical Conditions
#'
#' Matches ICD diagnosis codes to clinical conditions using
#' user-defined exact or prefix matching rules.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param mapping A data frame containing code, condition,
#'   and match_type columns.
#'
#' @return A data frame containing id, code, and condition.
#'   Each row represents a matched diagnosis-condition combination.
#'   Unmatched diagnoses are excluded.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("I500", "E119", "I501")
#' )
#'
#' mapping <- data.frame(
#'   code = c("I50", "E119"),
#'   condition = c("heart_failure", "diabetes"),
#'   match_type = c("prefix", "exact")
#' )
#'
#' map_diagnoses(diagnoses, mapping = mapping)
#'
#' @export
map_diagnoses <- function(x, id = "id", code = "code", mapping) {

  # Validate diagnosis data and mapping definitions
  diagnoses <- validate_diagnoses(x, id, code)
  mapping <- validate_mapping(mapping)

  # Match diagnosis codes to mapping definitions
  matches <- lapply(seq_len(nrow(mapping)), function(i) {

    rule <- mapping[i, ]

    if (rule$match_type == "exact") {

      matched <- diagnoses[
        diagnoses$code == rule$code,
        ,
        drop = FALSE
      ]

    } else {

      matched <- diagnoses[
        startsWith(diagnoses$code, rule$code),
        ,
        drop = FALSE
      ]

    }

    if (nrow(matched) == 0L) {
      return(NULL)
    }

    data.frame(
      id = matched$id,
      code = matched$code,
      condition = rule$condition
    )

  })

  # Combine matched diagnosis records
  result <- do.call(rbind, matches)

  # Return an empty data frame if no matches exist
  if (is.null(result)) {

    return(data.frame(
      id = diagnoses$id[0],
      code = character(),
      condition = character()
    ))

  }

  # Remove duplicate diagnosis-condition combinations
  result <- unique(result)

  rownames(result) <- NULL

  result
}
