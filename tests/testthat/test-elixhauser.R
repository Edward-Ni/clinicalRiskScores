#~~~ Elixhauser comorbidity matrix ####

test_that("elixhauser_matrix identifies conditions correctly", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002"),
    code = c("I500", "E119", NA_character_)
  )

  result <- elixhauser_matrix(diagnoses)

  # Preserve all patients
  expect_equal(result$id, c("P001", "P002"))

  # One ID column plus 31 Elixhauser conditions
  expect_equal(ncol(result), 32L)

  # Identify congestive heart failure
  expect_equal(result$chf, c(1L, 0L))

  # Identify uncomplicated diabetes
  expect_equal(result$diabunc, c(1L, 0L))

  # No complicated diabetes
  expect_equal(result$diabc, c(0L, 0L))

  # All indicators are binary
  expect_true(
    all(as.matrix(result[, -1]) %in% c(0L, 1L))
  )

})


test_that("elixhauser_matrix preserves patients without diagnoses", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("I500", NA_character_)
  )

  result <- elixhauser_matrix(diagnoses)

  expect_equal(nrow(result), 2L)

  expect_equal(
    sum(unlist(result[2, -1])),
    0
  )

})


test_that("elixhauser_matrix matches the comorbidity package", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002"),
    code = c("I500", "E119", "J440")
  )

  expected <- comorbidity::comorbidity(
    x = diagnoses,
    id = "id",
    code = "code",
    map = "elixhauser_icd10_quan",
    assign0 = TRUE,
    labelled = FALSE
  )

  actual <- elixhauser_matrix(
    x = diagnoses,
    map = "elixhauser_icd10_quan",
    assign0 = TRUE
  )

  conditions <- setdiff(names(expected), "id")

  expect_equal(
    unname(as.matrix(actual[, conditions])),
    unname(as.matrix(expected[
      match(actual$id, expected$id),
      conditions
    ]))
  )

})


#~~~ Elixhauser scoring ####

test_that("score_elixhauser matches established weighting methods", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002", "P003"),
    code = c("I500", "E119", "J440", NA_character_)
  )

  valid_diagnoses <- validate_diagnoses(diagnoses)

  # Compare van Walraven and Swiss weighting methods
  for (method in c("vw", "swiss")) {

    # Calculate reference scores using comorbidity
    reference_matrix <- comorbidity::comorbidity(
      x = valid_diagnoses,
      id = "id",
      code = "code",
      map = "elixhauser_icd10_quan",
      assign0 = TRUE,
      labelled = FALSE
    )

    reference_score <- comorbidity::score(
      x = reference_matrix,
      weights = method,
      assign0 = TRUE
    )

    # Calculate scores using clinicalRiskScores
    result <- score_elixhauser(
      x = diagnoses,
      map = "elixhauser_icd10_quan",
      weights = method,
      assign0 = TRUE
    )

    # Align reference scores by patient ID
    expected <- as.numeric(reference_score)[
      match(result$id, reference_matrix$id)
    ]

    # Patients without valid diagnoses receive zero
    expected[is.na(expected)] <- 0

    expect_equal(
      result$ELIXHAUSER,
      expected
    )
  }

})


#~~~ Custom Elixhauser weights ####

test_that("score_elixhauser supports custom weights", {

  diagnoses <- data.frame(
    id = c("P001", "P002", "P003"),
    code = c("I500", "J440", NA_character_)
  )

  # Obtain all 31 Elixhauser condition names
  conditions <- names(elixhauser_matrix(diagnoses))[-1]

  # Initialise a complete custom weight table
  custom_weights <- data.frame(
    condition = conditions,
    weight = rep(0, length(conditions))
  )

  # Assign illustrative positive and negative weights
  custom_weights$weight[
    custom_weights$condition == "chf"
  ] <- 5

  custom_weights$weight[
    custom_weights$condition == "cpd"
  ] <- -2

  # Calculate custom weighted scores
  result <- score_elixhauser(
    x = diagnoses,
    weights = custom_weights,
    assign0 = TRUE
  )

  expect_equal(
    result$id,
    c("P001", "P002", "P003")
  )

  expect_equal(
    result$ELIXHAUSER,
    c(5, -2, 0)
  )

})
