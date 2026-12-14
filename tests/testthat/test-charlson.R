#~~~ Charlson comorbidity matrix ####

test_that("charlson_matrix applies diabetes hierarchy", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002"),
    code = c("E100", "E102", NA_character_)
  )

  result <- charlson_matrix(
    x = diagnoses,
    map = "charlson_icd10_quan",
    assign0 = TRUE
  )

  expect_equal(nrow(result), 2L)

  expect_equal(result$id, c("P001", "P002"))

  # Complicated diabetes takes precedence
  expect_equal(result$diab, c(0L, 0L))
  expect_equal(result$diabwc, c(1L, 0L))

  # All Charlson indicators are binary
  expect_true(
    all(as.matrix(result[, -1]) %in% c(0L, 1L))
  )

})


#~~~ Compare with comorbidity package ####

test_that("charlson_matrix matches the comorbidity package", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002", "P003"),
    code = c("E100", "E102", "I500", "J440")
  )

  # Original comorbidity implementation
  expected <- comorbidity::comorbidity(
    x = diagnoses,
    id = "id",
    code = "code",
    map = "charlson_icd10_quan",
    assign0 = TRUE,
    labelled = FALSE,
    tidy.codes = TRUE
  )

  # Our wrapper
  actual <- charlson_matrix(
    x = diagnoses,
    map = "charlson_icd10_quan",
    assign0 = TRUE
  )

  # Compare all Charlson condition indicators by ID
  conditions <- setdiff(names(expected), "id")

  expected <- expected[
    match(actual$id, expected$id),
    conditions,
    drop = FALSE
  ]

  actual <- actual[, conditions, drop = FALSE]

  expect_equal(
    unname(as.matrix(actual)),
    unname(as.matrix(expected))
  )

})


#~~~ Charlson scoring ####

test_that("score_charlson matches established weighting methods", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002", "P003"),
    code = c("E100", "E102", "I500", NA_character_)
  )

  valid_diagnoses <- validate_diagnoses(diagnoses)

  # Compare original Charlson and revised Quan weights
  for (method in c("charlson", "quan")) {

    reference_matrix <- comorbidity::comorbidity(
      x = valid_diagnoses,
      id = "id",
      code = "code",
      map = "charlson_icd10_quan",
      assign0 = TRUE,
      labelled = FALSE
    )

    reference_score <- comorbidity::score(
      x = reference_matrix,
      weights = method,
      assign0 = TRUE
    )

    result <- score_charlson(
      x = diagnoses,
      map = "charlson_icd10_quan",
      weights = method,
      assign0 = TRUE
    )

    # Align scores by patient ID
    expected <- as.numeric(reference_score)[
      match(result$id, reference_matrix$id)
    ]

    # Patients without valid diagnoses receive zero
    expected[is.na(expected)] <- 0

    expect_equal(result$CHARLSON, expected)
  }

})


#~~~ Custom Charlson weights ####

test_that("score_charlson supports custom weights", {

  diagnoses <- data.frame(
    id = c("P001", "P002", "P003"),
    code = c("E102", "I500", NA_character_)
  )

  # Define custom weights for all 17 Charlson conditions
  conditions <- c(
    "mi", "chf", "pvd", "cevd", "dementia", "cpd",
    "rheumd", "pud", "mld", "diab", "diabwc",
    "hp", "rend", "canc", "msld", "metacanc", "aids"
  )

  custom_weights <- data.frame(
    condition = conditions,
    weight = rep(0, length(conditions))
  )

  # Illustrative custom weights
  custom_weights$weight[
    custom_weights$condition == "diabwc"
  ] <- 3

  custom_weights$weight[
    custom_weights$condition == "chf"
  ] <- 2

  result <- score_charlson(
    x = diagnoses,
    map = "charlson_icd10_quan",
    weights = custom_weights,
    assign0 = TRUE
  )

  expect_equal(result$id, c("P001", "P002", "P003"))

  expect_equal(
    result$CHARLSON,
    c(3, 2, 0)
  )

})
