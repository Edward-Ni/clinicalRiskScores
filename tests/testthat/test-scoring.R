#~~~ Combined clinical risk scores ####

test_that("score_all calculates all three scores", {

  diagnoses <- data.frame(
    id = c("P001", "P001", "P002", "P003"),
    code = c("F000", "I500", "E119", NA_character_)
  )

  result <- score_all(diagnoses)

  # Check output structure
  expect_s3_class(result, "data.frame")

  expect_named(
    result,
    c("id", "HFRS", "CHARLSON", "ELIXHAUSER")
  )

  # One row per patient
  expect_equal(nrow(result), 3L)

  # Preserve patient order
  expect_equal(result$id, c("P001", "P002", "P003"))

  # All scores must be numeric
  expect_true(all(vapply(
    result[, -1, drop = FALSE],
    is.numeric,
    logical(1)
  )))

})


test_that("score_all matches individual scoring functions", {

  diagnoses <- data.frame(
    id = c("P003", "P001", "P001", "P002"),
    code = c(NA_character_, "F000", "I500", "E119")
  )

  result <- score_all(diagnoses)

  hfrs <- score_hfrs(diagnoses)
  charlson <- score_charlson(diagnoses)
  elixhauser <- score_elixhauser(diagnoses)

  expect_equal(
    result$HFRS,
    hfrs$HFRS[match(result$id, hfrs$id)]
  )

  expect_equal(
    result$CHARLSON,
    charlson$CHARLSON[match(result$id, charlson$id)]
  )

  expect_equal(
    result$ELIXHAUSER,
    elixhauser$ELIXHAUSER[match(result$id, elixhauser$id)]
  )

})


test_that("score_all preserves patients without diagnoses", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", NA_character_)
  )

  result <- score_all(diagnoses)

  expect_equal(result$id, c("P001", "P002"))

  expect_equal(
    unname(unlist(result[2, -1])),
    c(0, 0, 0)
  )

})


test_that("score_all supports independent scoring settings", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("F000", "I500")
  )

  custom_hfrs_weights <- data.frame(
    icd_code = c("F00", "G81"),
    weight = c(5, 2)
  )

  result <- score_all(
    x = diagnoses,
    hfrs_weights = custom_hfrs_weights,
    charlson_map = "charlson_icd10_quan",
    charlson_weights = "charlson",
    elixhauser_map = "elixhauser_icd10_quan",
    elixhauser_weights = "swiss"
  )

  expect_equal(result$HFRS, c(5, 0))

  expect_equal(nrow(result), 2L)

  expect_named(
    result,
    c("id", "HFRS", "CHARLSON", "ELIXHAUSER")
  )

})
