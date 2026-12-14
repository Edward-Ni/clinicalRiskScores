#' Validate Clinical Scoring Weights
#'
#' Validates and standardises a user-supplied weighting table
#' for calculating clinical risk and comorbidity scores.
#'
#' Supports positive, negative, and zero weights.
#'
#' @param weights A data frame containing condition and
#'   weight columns.
#'
#' @return A data frame containing validated condition
#'   and numeric weight columns.
#'
#' @examples
#' weights <- data.frame(
#'   condition = c("heart_failure", "diabetes", "renal_disease"),
#'   weight = c(2, 1, 3)
#' )
#'
#' validate_weights(weights)
#'
#' @export
validate_weights <- function(weights) {

  # Check input structure
  if (!is.data.frame(weights)) {
    stop("weights must be a data frame.", call. = FALSE)
  }

  required <- c("condition", "weight")

  if (!all(required %in% names(weights))) {
    stop(
      "weights must contain condition and weight columns.",
      call. = FALSE
    )
  }

  # Standardise weight definitions
  result <- data.frame(
    condition = trimws(as.character(weights$condition)),
    weight = weights$weight
  )

  # Validate condition names
  if (anyNA(result$condition) ||
      any(!nzchar(result$condition))) {
    stop(
      "Weight conditions must not be missing or empty.",
      call. = FALSE
    )
  }

  if (anyDuplicated(result$condition)) {
    stop(
      "Weight conditions must be unique.",
      call. = FALSE
    )
  }

  # Validate numeric weights
  if (!is.numeric(result$weight)) {
    stop(
      "Weights must be numeric.",
      call. = FALSE
    )
  }

  if (any(!is.finite(result$weight))) {
    stop(
      "Weights must be finite and non-missing.",
      call. = FALSE
    )
  }

  rownames(result) <- NULL

  result
}


#' Calculate Weighted Clinical Risk Scores
#'
#' Calculates weighted scores from a binary clinical condition
#' matrix using user-supplied condition weights.
#'
#' Each score is calculated as the sum of condition indicators
#' multiplied by their corresponding weights.
#'
#' @param x A data frame containing an identifier column and
#'   binary condition indicators.
#' @param weights A data frame containing condition and
#'   weight columns.
#' @param id Name of the identifier column. Defaults to "id".
#' @param score_name Name of the output score column.
#'   Defaults to "score".
#'
#' @return A data frame containing the identifier and
#'   calculated numeric score.
#'
#' @examples
#' x <- data.frame(
#'   id = c("P001", "P002", "P003"),
#'   heart_failure = c(1L, 1L, 0L),
#'   diabetes = c(1L, 0L, 0L)
#' )
#'
#' weights <- data.frame(
#'   condition = c("heart_failure", "diabetes"),
#'   weight = c(2, 1)
#' )
#'
#' calculate_score(x, weights)
#'
#' @export
calculate_score <- function(x, weights, id = "id",
                            score_name = "score") {

  # Validate input structure
  if (!is.data.frame(x) || !id %in% names(x)) {
    stop("x must contain the specified identifier column.",
         call. = FALSE)
  }

  # Validate scoring weights
  weights <- validate_weights(weights)

  # Identify condition columns
  condition_cols <- setdiff(names(x), id)

  # Ensure every condition has a corresponding weight
  missing_weights <- setdiff(
    condition_cols,
    weights$condition
  )

  if (length(missing_weights) > 0L) {
    stop(
      "Missing weights for: ",
      paste(missing_weights, collapse = ", "),
      call. = FALSE
    )
  }

  # Ensure condition indicators are numeric and binary
  indicators <- x[, condition_cols, drop = FALSE]

  if (!all(vapply(indicators, is.numeric, logical(1)))) {
    stop("Condition indicators must be numeric.",
         call. = FALSE)
  }

  if (anyNA(indicators) ||
      any(!as.matrix(indicators) %in% c(0, 1))) {
    stop("Condition indicators must contain only 0 or 1.",
         call. = FALSE)
  }

  # Align weights with condition matrix columns
  aligned_weights <- weights$weight[
    match(condition_cols, weights$condition)
  ]

  # Calculate weighted scores
  scores <- as.numeric(
    as.matrix(indicators) %*% aligned_weights
  )

  # Return scores
  result <- data.frame(
    id = x[[id]],
    score = scores
  )

  names(result) <- c(id, score_name)

  result
}
