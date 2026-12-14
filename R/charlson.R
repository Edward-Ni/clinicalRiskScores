#' Create Charlson Comorbidity Indicator Matrix
#'
#' Generates binary Charlson comorbidity indicators using
#' the established mappings from the comorbidity package.
#'
#' By default, the Australian ICD-10 modification is used,
#' with Charlson hierarchy rules applied.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param map Charlson mapping supported by comorbidity.
#'   Defaults to "charlson_icd10_am".
#' @param assign0 Logical. Whether to apply Charlson
#'   comorbidity hierarchy rules. Defaults to TRUE.
#'
#' @return A data frame containing id and binary Charlson
#'   comorbidity indicators.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("I500", "E119", "J440")
#' )
#'
#' charlson_matrix(diagnoses)
#'
#' @export
charlson_matrix <- function(x, id = "id", code = "code",
                            map = "charlson_icd10_am",
                            assign0 = TRUE) {

  # Preserve all original identifiers
  ids <- unique(as.character(x[[id]]))

  # Validate and standardise diagnoses
  diagnoses <- validate_diagnoses(x, id, code)

  # Charlson condition names
  conditions <- c(
    "mi", "chf", "pvd", "cevd", "dementia", "cpd",
    "rheumd", "pud", "mld", "diab", "diabwc",
    "hp", "rend", "canc", "msld", "metacanc", "aids"
  )

  # Initialise zero-filled condition matrix
  result <- data.frame(id = ids)

  for (condition in conditions) {
    result[[condition]] <- 0L
  }

  # Return zero-filled matrix if no valid diagnoses exist
  if (nrow(diagnoses) == 0L) {
    return(result)
  }

  # Apply established Charlson mapping
  mapped <- comorbidity::comorbidity(
    x = diagnoses,
    id = "id",
    code = "code",
    map = map,
    assign0 = assign0,
    labelled = FALSE,
    tidy.codes = FALSE
  )

  # Align mapped results with the complete cohort
  row_position <- match(result$id, as.character(mapped$id))

  # Populate Charlson indicators
  for (condition in conditions) {

    values <- mapped[[condition]][row_position]

    values[is.na(values)] <- 0L

    result[[condition]] <- as.integer(values)
  }

  result
}


#' Calculate Charlson Comorbidity Index
#'
#' Calculates the Charlson Comorbidity Index (CCI) using
#' established or user-defined scoring weights.
#'
#' Supports the original Charlson weights (1987), revised
#' Quan weights (2011), and custom condition weights.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param map Charlson ICD mapping supported by comorbidity.
#' @param weights Either "quan", "charlson", NULL for an
#'   unweighted score, or a data frame containing condition
#'   and weight columns.
#' @param assign0 Logical. Whether to apply Charlson hierarchy
#'   rules. Defaults to TRUE.
#'
#' @return A data frame containing id and numeric CHARLSON.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("E100", "E102", "I500")
#' )
#'
#' score_charlson(diagnoses)
#'
#' @export
score_charlson <- function(x, id = "id", code = "code",
                           map = "charlson_icd10_am",
                           weights = "quan",
                           assign0 = TRUE) {

  # Generate Charlson condition indicators
  indicators <- charlson_matrix(
    x = x,
    id = id,
    code = code,
    map = map,
    assign0 = assign0
  )

  # Calculate custom weighted score
  if (is.data.frame(weights)) {

    result <- calculate_score(
      x = indicators,
      weights = weights,
      id = "id",
      score_name = "CHARLSON"
    )

    return(result)
  }

  # Validate built-in weighting method
  if (!is.null(weights) &&
      (!is.character(weights) ||
       length(weights) != 1L ||
       !weights %in% c("quan", "charlson"))) {

    stop(
      "weights must be 'quan', 'charlson', NULL, or a data frame.",
      call. = FALSE
    )
  }

  # Convert indicators to comorbidity-compatible object
  class(indicators) <- c("comorbidity", class(indicators))

  attr(indicators, "map") <- map

  # Calculate established Charlson score
  scores <- comorbidity::score(
    x = indicators,
    weights = weights,
    assign0 = assign0
  )

  data.frame(
    id = indicators$id,
    CHARLSON = as.numeric(scores)
  )
}
