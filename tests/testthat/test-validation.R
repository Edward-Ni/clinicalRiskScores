#~~~ Normalise ICD codes ####

test_that("normalise_icd standardises ICD codes", {

  input <- c("i50.0", " E11.9 ", "j44", NA, "")

  expected <- c("I500", "E119", "J44", NA, NA)

  expect_identical(
    normalise_icd(input),
    expected
  )

})

test_that("normalise_icd handles duplicate codes", {

  input <- c("i50.0", "I500", "i50.0")

  expected <- c("I500", "I500", "I500")

  expect_identical(
    normalise_icd(input),
    expected
  )

})

test_that("normalise_icd handles empty input", {

  expect_identical(
    normalise_icd(character(0)),
    character(0)
  )

})


#~~~ Validate diagnosis data ####

test_that("validate_diagnoses standardises and removes duplicates", {

  input <- data.frame(
    patient = c("P001", "P001", "P001", "P002"),
    diagnosis = c("i50.0", "I500", NA, "E11.9")
  )

  expected <- data.frame(
    id = c("P001", "P002"),
    code = c("I500", "E119")
  )

  result <- validate_diagnoses(
    x = input,
    id = "patient",
    code = "diagnosis"
  )

  expect_equal(result, expected)

})

test_that("validate_diagnoses rejects missing identifiers", {

  input <- data.frame(
    id = c("P001", NA),
    code = c("I500", "E119")
  )

  expect_error(
    validate_diagnoses(input),
    "Identifier column must not contain missing values"
  )

})

test_that("validate_diagnoses rejects missing columns", {

  input <- data.frame(
    patient = "P001",
    diagnosis = "I500"
  )

  expect_error(
    validate_diagnoses(input),
    "Specified id and code columns must exist"
  )

})

test_that("validate_diagnoses handles empty input", {

  input <- data.frame(
    id = character(),
    code = character()
  )

  result <- validate_diagnoses(input)

  expect_equal(nrow(result), 0L)
  expect_identical(names(result), c("id", "code"))

})
