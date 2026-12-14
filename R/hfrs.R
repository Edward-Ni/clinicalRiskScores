#' Create HFRS Diagnosis Indicator Matrix
#'
#' Creates binary indicators for Hospital Frailty Risk Score
#' (HFRS) ICD-10 categories using the Gilbert reference weights
#' or a user-supplied mapping.
#'
#' Each ICD category is counted at most once per identifier.
#' Identifiers without matching diagnoses receive zero indicators.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param mapping Optional ICD mapping data frame containing
#'   code, condition, and match_type.
#'   If NULL, the Gilbert HFRS categories are used.
#' @param weights A data frame containing icd_code and weight
#'   columns. Defaults to the bundled Gilbert weights.
#'
#' @return A data frame with one row per identifier and one
#'   binary indicator column per HFRS category.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("F000", "G810", "F001")
#' )
#'
#' hfrs_matrix(diagnoses)
#'
#' @export
hfrs_matrix <- function(x, id = "id", code = "code",
                        mapping = NULL, weights = clinicalRiskScores::hfrs_weights) {

  # Validate reference weights
  hfrs_weights_table <- data.frame(
    condition = weights$icd_code,
    weight = weights$weight
  )

  hfrs_weights_table <- validate_weights(hfrs_weights_table)

  # Use HFRS categories as prefix mapping by default
  if (is.null(mapping)) {

    mapping <- data.frame(
      code = hfrs_weights_table$condition,
      condition = hfrs_weights_table$condition,
      match_type = "prefix"
    )

  }

  # Preserve all identifiers, including unmatched records
  ids <- unique(as.character(x[[id]]))

  # Map ICD diagnoses to HFRS categories
  matches <- map_diagnoses(
    x = x,
    id = id,
    code = code,
    mapping = mapping
  )

  # Generate binary HFRS category indicators
  result <- condition_matrix(
    x = matches,
    ids = ids,
    conditions = hfrs_weights_table$condition
  )

  result
}


#' Calculate Hospital Frailty Risk Score
#'
#' Calculates the Hospital Frailty Risk Score (HFRS) from
#' ICD-coded diagnoses using the Gilbert reference weights
#' or user-supplied mapping and weighting definitions.
#'
#' Each HFRS diagnosis category contributes its weight
#' at most once per identifier.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param mapping Optional ICD mapping data frame.
#'   If NULL, the Gilbert HFRS mapping is used.
#' @param weights A data frame containing icd_code and
#'   weight columns. Defaults to the bundled Gilbert weights.
#'
#' @return A data frame containing id and the numeric
#'   HFRS score.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("F000", "G810", "F001")
#' )
#'
#' score_hfrs(diagnoses)
#'
#' @export
score_hfrs <- function(x, id = "id", code = "code",
                       mapping = NULL, weights = clinicalRiskScores::hfrs_weights) {

  # Generate binary HFRS diagnosis indicators
  matrix <- hfrs_matrix(
    x = x,
    id = id,
    code = code,
    mapping = mapping,
    weights = weights
  )

  # Prepare scoring weights
  score_weights <- data.frame(
    condition = weights$icd_code,
    weight = weights$weight
  )

  # Calculate weighted HFRS
  result <- calculate_score(
    x = matrix,
    weights = score_weights,
    id = "id",
    score_name = "HFRS"
  )

  result
}


#' Categorise Hospital Frailty Risk Scores
#'
#' Classifies numerical Hospital Frailty Risk Scores (HFRS)
#' into low, intermediate, and high frailty risk categories.
#'
#' Categories are defined as:
#' - Low: HFRS < 5
#' - Intermediate: HFRS >= 5 and <= 15
#' - High: HFRS > 15
#'
#' Missing scores remain missing.
#'
#' @param score A numeric vector of HFRS scores.
#'
#' @return An ordered factor with levels low,
#'   intermediate, and high.
#'
#' @examples
#' hfrs_categories(c(0, 4.9, 5, 10, 15, 15.1, NA))
#'
#' @export
hfrs_categories <- function(score) {

  if (!is.numeric(score)) {
    stop("score must be numeric.", call. = FALSE)
  }

  if (any(is.infinite(score))) {
    stop("score must contain finite values or NA.", call. = FALSE)
  }

  category <- ifelse(
    is.na(score),
    NA_character_,
    ifelse(
      score < 5,
      "low",
      ifelse(score <= 15, "intermediate", "high")
    )
  )

  factor(
    category,
    levels = c("low", "intermediate", "high"),
    ordered = TRUE
  )
}
