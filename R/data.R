#' Hospital Frailty Risk Score (HFRS) Weights
#'
#' Reference weights for calculating the Hospital Frailty Risk Score
#' (HFRS) developed by Gilbert et al. (2018).
#'
#' The dataset contains 109 three-character ICD-10 diagnosis
#' categories and their corresponding HFRS weights.
#'
#' @format A data frame with 109 rows and 3 columns:
#' \describe{
#'   \item{icd_code}{Three-character ICD-10 diagnosis category.}
#'   \item{icd_desc}{Description of the ICD-10 diagnosis category.}
#'   \item{weight}{Numeric weight assigned to the diagnosis category.}
#' }
#'
#' @details
#' Each ICD-10 category contributes its weight at most once
#' per individual or index record, regardless of how many
#' diagnoses belong to that category.
#'
#' The HFRS is calculated by summing the weights associated
#' with the identified diagnosis categories.
#'
#' @source
#' Gilbert T, Neuburger J, Kraindler J, et al. (2018).
#' Development and validation of a Hospital Frailty Risk Score
#' focusing on older people in acute care settings using
#' electronic hospital records: an observational study.
#' The Lancet, 391(10132), 1775-1782.
#'
#' @examples
#' data("hfrs_weights", package = "clinicalRiskScores")
#' head(hfrs_weights)
#'
#' @keywords datasets
"hfrs_weights"
