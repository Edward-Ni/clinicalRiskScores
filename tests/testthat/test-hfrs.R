#~~~ HFRS diagnosis matrix ####

test_that("hfrs_matrix creates correct indicators", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P001", "P002", "P003"),
    code = c("F000", "F001", "G810", "G300", NA)
  )

  result <- hfrs_matrix(diagnoses)

  # One row per patient
  expect_equal(nrow(result), 3L)

  # One ID column plus 109 HFRS categories
  expect_equal(ncol(result), 110L)

  # All HFRS categories are represented
  expect_setequal(
    names(result)[-1],
    hfrs_weights$icd_code
  )

  # Duplicate F00 diagnoses count only once
  expect_equal(result$F00, c(1L, 0L, 0L))

  # G81 and G30 indicators
  expect_equal(result$G81, c(1L, 0L, 0L))
  expect_equal(result$G30, c(0L, 1L, 0L))

  # Patient without valid diagnoses has zero indicators
  expect_equal(
    sum(unlist(result[3, -1])),
    0
  )

})


test_that("hfrs_matrix supports custom weights", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", "G810")
  )

  custom_weights <- data.frame(
    icd_code = c("F00", "G81"),
    weight = c(5, 2)
  )

  result <- hfrs_matrix(
    x = diagnoses,
    weights = custom_weights
  )

  expect_named(result, c("id", "F00", "G81"))

  expect_equal(result$F00, c(1L, 0L))
  expect_equal(result$G81, c(0L, 1L))

})


test_that("hfrs_matrix preserves unmatched patients", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", NA)
  )

  result <- hfrs_matrix(diagnoses)

  expect_equal(result$id, c("P001", "P002"))

  expect_equal(
    sum(unlist(result[2, -1])),
    0
  )

})


test_that("hfrs_matrix supports custom mappings", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", "G810")
  )

  custom_weights <- data.frame(
    icd_code = c("F00", "G81"),
    weight = c(5, 2)
  )

  custom_mapping <- data.frame(
    code = c("F000", "G810"),
    condition = c("F00", "G81"),
    match_type = c("exact", "exact")
  )

  result <- hfrs_matrix(
    x = diagnoses,
    mapping = custom_mapping,
    weights = custom_weights
  )

  expect_equal(result$F00, c(1L, 0L))
  expect_equal(result$G81, c(0L, 1L))

})


#~~~ Calculate HFRS ####

test_that("score_hfrs calculates Gilbert HFRS correctly", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P001", "P002", "P003"),
    code = c("F000", "F001", "G810", "G300", NA)
  )

  result <- score_hfrs(diagnoses)

  expect_equal(result$id, c("P001", "P002", "P003"))

  expect_equal(
    result$HFRS,
    c(11.5, 4.0, 0),
    tolerance = 1e-10
  )

})


test_that("score_hfrs supports custom weights", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002"),
    code = c("F000", "G810", "F001")
  )

  custom_weights <- data.frame(
    icd_code = c("F00", "G81"),
    weight = c(5, 2)
  )

  result <- score_hfrs(
    x = diagnoses,
    weights = custom_weights
  )

  expect_equal(result$HFRS, c(7, 5))

})


test_that("score_hfrs counts repeated ICD categories once", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P001"),
    code = c("F000", "F001", "F002")
  )

  result <- score_hfrs(diagnoses)

  expect_equal(result$HFRS, 7.1)

})


test_that("score_hfrs preserves patients without matching codes", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", NA_character_)
  )

  result <- score_hfrs(diagnoses)

  expect_equal(result$id, c("P001", "P002"))
  expect_equal(result$HFRS, c(7.1, 0))

})


test_that("score_hfrs supports custom ICD mappings", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", "G810")
  )

  custom_mapping <- data.frame(
    code = c("F000", "G810"),
    condition = c("F00", "G81"),
    match_type = c("exact", "exact")
  )

  custom_weights <- data.frame(
    icd_code = c("F00", "G81"),
    weight = c(5, 2)
  )

  result <- score_hfrs(
    x = diagnoses,
    mapping = custom_mapping,
    weights = custom_weights
  )

  expect_equal(result$HFRS, c(5, 2))

})


test_that("score_hfrs returns the expected output structure", {

  diagnoses <- data.frame(
    id = "P001",
    code = "F000"
  )

  result <- score_hfrs(diagnoses)

  expect_s3_class(result, "data.frame")
  expect_named(result, c("id", "HFRS"))
  expect_type(result$HFRS, "double")

})


#~~~ HFRS risk categories ####

test_that("hfrs_categories classifies scores correctly", {

  scores <- c(0, 4.9, 5, 10, 15, 15.1, 20)

  expected <- c(
    "low", "low",
    "intermediate", "intermediate", "intermediate",
    "high", "high"
  )

  result <- hfrs_categories(scores)

  expect_equal(as.character(result), expected)

})


test_that("hfrs_categories handles boundary values", {

  scores <- c(4.999, 5, 15, 15.001)

  expected <- c(
    "low",
    "intermediate",
    "intermediate",
    "high"
  )

  result <- hfrs_categories(scores)

  expect_equal(as.character(result), expected)

})


test_that("hfrs_categories returns an ordered factor", {

  result <- hfrs_categories(c(2, 8, 18))

  expect_true(is.ordered(result))

  expect_equal(
    levels(result),
    c("low", "intermediate", "high")
  )

})


test_that("hfrs_categories preserves missing values", {

  result <- hfrs_categories(c(0, NA_real_, 16))

  expect_true(is.na(result[2]))

  expect_equal(
    as.character(result[c(1, 3)]),
    c("low", "high")
  )

})


test_that("hfrs_categories rejects non-numeric input", {

  expect_error(
    hfrs_categories(c("low", "high")),
    "score must be numeric"
  )

})


test_that("hfrs_categories rejects infinite values", {

  expect_error(
    hfrs_categories(c(5, Inf)),
    "score must contain finite values or NA"
  )

})
