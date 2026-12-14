#' Calculate Multiple Clinical Risk Scores
#'
#' Calculates the Hospital Frailty Risk Score (HFRS),
#' Charlson Comorbidity Index, and Elixhauser Comorbidity
#' Score from long-format ICD diagnosis data.
#'
#' Each scoring method can use independently configured
#' mappings and weighting methods.
#'
#' @param x A data frame containing long-format ICD diagnoses.
#' @param id Name of the identifier column.
#' @param code Name of the ICD diagnosis column.
#' @param hfrs_mapping Optional custom HFRS ICD mapping.
#' @param hfrs_weights HFRS reference weights or custom weights.
#' @param charlson_map Charlson mapping supported by `comorbidity`.
#' @param charlson_weights Charlson weighting method or custom weights.
#' @param elixhauser_map Elixhauser mapping supported by `comorbidity`.
#' @param elixhauser_weights Elixhauser weighting method or custom weights.
#' @param assign0 Logical. Whether to apply comorbidity hierarchy rules.
#'
#' @return A data frame containing `id`, `HFRS`, `CHARLSON`,
#'   and `ELIXHAUSER`.
#'
#' @examples
#' diagnoses <- data.frame(
#'   id = c("P001", "P001", "P002"),
#'   code = c("F000", "I500", "E119")
#' )
#'
#' score_all(diagnoses)
#'
#' @export
score_all <- function(
    x,
    id = "id",
    code = "code",
    hfrs_mapping = NULL,
    hfrs_weights = clinicalRiskScores::hfrs_weights,
    charlson_map = "charlson_icd10_am",
    charlson_weights = "quan",
    elixhauser_map = "elixhauser_icd10_quan",
    elixhauser_weights = "vw",
    assign0 = TRUE) {

  # Calculate individual scores
  hfrs <- score_hfrs(
    x = x,
    id = id,
    code = code,
    mapping = hfrs_mapping,
    weights = hfrs_weights
  )

  charlson <- score_charlson(
    x = x,
    id = id,
    code = code,
    map = charlson_map,
    weights = charlson_weights,
    assign0 = assign0
  )

  elixhauser <- score_elixhauser(
    x = x,
    id = id,
    code = code,
    map = elixhauser_map,
    weights = elixhauser_weights,
    assign0 = assign0
  )

  # Preserve the original identifier order
  ids <- unique(as.character(x[[id]]))

  # Align scores by identifier
  result <- data.frame(
    id = ids,
    HFRS = hfrs$HFRS[match(ids, hfrs$id)],
    CHARLSON = charlson$CHARLSON[match(ids, charlson$id)],
    ELIXHAUSER = elixhauser$ELIXHAUSER[
      match(ids, elixhauser$id)
    ]
  )

  result
}
