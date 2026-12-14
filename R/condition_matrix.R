#' Create Binary Clinical Condition Matrix
#'
#' Converts long-format diagnosis-condition matches into binary
#' condition indicators, with one row per identifier.
#'
#' Each condition is counted at most once per identifier.
#' Identifiers without matching conditions receive zero indicators.
#'
#' @param x A data frame containing id and condition columns,
#'   typically produced by [map_diagnoses()].
#' @param ids A vector containing all identifiers to include.
#' @param conditions Optional character vector of condition names.
#'   If NULL, conditions are derived from x.
#'
#' @return A data frame containing id and one binary integer
#'   column for each condition.
#'
#' @examples
#' matches <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   condition = c("heart_failure", "diabetes", "diabetes")
#' )
#'
#' condition_matrix(
#'   x = matches,
#'   ids = c("P001", "P002", "P003")
#' )
#'
#' @export
condition_matrix <- function(x, ids, conditions = NULL) {

  # Validate input structure
  if (!is.data.frame(x) ||
      !all(c("id", "condition") %in% names(x))) {
    stop("x must contain id and condition columns.", call. = FALSE)
  }

  if (anyNA(ids) || anyDuplicated(ids)) {
    stop("ids must be unique and non-missing.", call. = FALSE)
  }

  if (anyNA(x$id) || anyNA(x$condition) ||
      any(!nzchar(as.character(x$condition)))) {
    stop("Matched IDs and conditions must not be missing.",
         call. = FALSE)
  }

  # Standardise identifiers and condition names
  ids <- as.character(ids)

  matches <- unique(data.frame(
    id = as.character(x$id),
    condition = as.character(x$condition)
  ))

  # Determine condition columns
  if (is.null(conditions)) {
    conditions <- unique(matches$condition)
  }

  conditions <- as.character(conditions)

  if (anyNA(conditions) ||
      any(!nzchar(conditions)) ||
      anyDuplicated(conditions) ||
      "id" %in% conditions) {
    stop("conditions must be unique, non-missing names.",
         call. = FALSE)
  }

  # Ensure all matched IDs belong to the supplied cohort
  if (!all(matches$id %in% ids)) {
    stop("x contains IDs not present in ids.", call. = FALSE)
  }

  # Ensure all matched conditions are represented
  if (!all(matches$condition %in% conditions)) {
    stop("x contains conditions not present in conditions.",
         call. = FALSE)
  }

  # Create one row per identifier
  result <- data.frame(id = ids)

  # Generate binary condition indicators
  for (condition in conditions) {

    matched_ids <- matches$id[
      matches$condition == condition
    ]

    result[[condition]] <- as.integer(
      ids %in% matched_ids
    )
  }

  result
}
