#' Create Elixhauser Comorbidity Indicator Matrix
#'
#' Generates binary Elixhauser comorbidity indicators using
#' established ICD mappings from the comorbidity package.
#'
#' By default, the Quan ICD-10 mapping is used, with
#' comorbidity hierarchy rules applied.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param map Elixhauser mapping supported by comorbidity.
#'   Defaults to "elixhauser_icd10_quan".
#' @param assign0 Logical. Whether to apply comorbidity
#'   hierarchy rules. Defaults to TRUE.
#'
#' @return A data frame containing id and 31 binary
#'   Elixhauser comorbidity indicators.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("I500", "E119", "J440")
#' )
#'
#' elixhauser_matrix(diagnoses)
#'
#' @export
elixhauser_matrix <- function(x, id = "id", code = "code",
                              map = "elixhauser_icd10_quan",
                              assign0 = TRUE) {

  # Validate and standardise diagnoses
  diagnoses <- validate_diagnoses(x, id, code)

  # Preserve all identifiers
  ids <- unique(as.character(x[[id]]))

  # Elixhauser condition names
  conditions <- c(
    "chf", "carit", "valv", "pcd", "pvd",
    "hypunc", "hypc", "para", "ond", "cpd",
    "diabunc", "diabc", "hypothy", "rf", "ld",
    "pud", "aids", "lymph", "metacanc", "solidtum",
    "rheumd", "coag", "obes", "wloss", "fed",
    "blane", "dane", "alcohol", "drug",
    "psycho", "depre"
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

  # Apply established Elixhauser mapping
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

  # Populate Elixhauser indicators
  for (condition in conditions) {

    values <- mapped[[condition]][row_position]

    values[is.na(values)] <- 0L

    result[[condition]] <- as.integer(values)
  }

  result
}


#' Calculate Elixhauser Comorbidity Score
#'
#' Calculates the Elixhauser Comorbidity Score using established
#' or user-defined scoring weights.
#'
#' Supports van Walraven (2009), Swiss (2021), unweighted,
#' and custom weighting methods.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param map Elixhauser ICD mapping supported by comorbidity.
#' @param weights Either "vw", "swiss", NULL for an
#'   unweighted score, or a data frame containing condition
#'   and weight columns.
#' @param assign0 Logical. Whether to apply comorbidity
#'   hierarchy rules. Defaults to TRUE.
#'
#' @return A data frame containing id and numeric ELIXHAUSER.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("I500", "E119", "J440")
#' )
#'
#' score_elixhauser(diagnoses)
#'
#' @export
score_elixhauser <- function(x, id = "id", code = "code",
                             map = "elixhauser_icd10_quan",
                             weights = "vw",
                             assign0 = TRUE) {

  # Generate Elixhauser condition indicators
  indicators <- elixhauser_matrix(
    x = x,
    id = id,
    code = code,
    map = map,
    assign0 = assign0
  )

  # Calculate custom weighted score
  if (is.data.frame(weights)) {

    return(calculate_score(
      x = indicators,
      weights = weights,
      id = "id",
      score_name = "ELIXHAUSER"
    ))
  }

  # Validate built-in weighting method
  if (!is.null(weights) &&
      (!is.character(weights) ||
       length(weights) != 1L ||
       is.na(weights) ||
       !weights %in% c("vw", "swiss"))) {

    stop(
      "weights must be 'vw', 'swiss', NULL, or a data frame.",
      call. = FALSE
    )
  }

  # Create comorbidity-compatible object
  class(indicators) <- c("comorbidity", class(indicators))

  attr(indicators, "map") <- map

  # Calculate established Elixhauser score
  scores <- comorbidity::score(
    x = indicators,
    weights = weights,
    assign0 = assign0
  )

  data.frame(
    id = indicators$id,
    ELIXHAUSER = as.numeric(scores)
  )
}
