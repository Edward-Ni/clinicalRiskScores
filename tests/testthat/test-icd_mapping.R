#~~~ Validate ICD mapping ####

test_that("validate_mapping standardises mapping definitions", {

  mapping <- data.frame(
    code = c("i50.0", " I50 ", "e11.9"),
    condition = c("heart_failure", "heart_failure", "diabetes"),
    match_type = c("EXACT", "prefix", "exact")
  )

  result <- validate_mapping(mapping)

  expect_equal(result$code, c("I500", "I50", "E119"))

  expect_equal(
    result$match_type,
    c("exact", "prefix", "exact")
  )

})

test_that("validate_mapping removes duplicate definitions", {

  mapping <- data.frame(
    code = c("I500", "I500"),
    condition = c("heart_failure", "heart_failure"),
    match_type = c("exact", "exact")
  )

  result <- validate_mapping(mapping)

  expect_equal(nrow(result), 1L)

})

test_that("validate_mapping allows multiple conditions per code", {

  mapping <- data.frame(
    code = c("I500", "I500"),
    condition = c("heart_failure", "cardiovascular"),
    match_type = c("exact", "exact")
  )

  result <- validate_mapping(mapping)

  expect_equal(nrow(result), 2L)

})

test_that("validate_mapping rejects missing required columns", {

  mapping <- data.frame(
    code = "I500",
    condition = "heart_failure"
  )

  expect_error(
    validate_mapping(mapping),
    "mapping must contain"
  )

})

test_that("validate_mapping rejects missing codes", {

  mapping <- data.frame(
    code = NA_character_,
    condition = "heart_failure",
    match_type = "exact"
  )

  expect_error(
    validate_mapping(mapping),
    "Mapping codes must not be missing"
  )

})

test_that("validate_mapping rejects invalid matching rules", {

  mapping <- data.frame(
    code = "I500",
    condition = "heart_failure",
    match_type = "contains"
  )

  expect_error(
    validate_mapping(mapping),
    "match_type must be"
  )

})

test_that("validate_mapping rejects empty conditions", {

  mapping <- data.frame(
    code = "I500",
    condition = " ",
    match_type = "exact"
  )

  expect_error(
    validate_mapping(mapping),
    "Mapping conditions must not be missing or empty"
  )

})


#~~~ Map ICD diagnoses ####

test_that("map_diagnoses supports exact matching", {

  diagnoses <- data.frame(
    id = c("P001", "P002"),
    code = c("I500", "I501")
  )

  mapping <- data.frame(
    code = "I500",
    condition = "heart_failure",
    match_type = "exact"
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(nrow(result), 1L)
  expect_equal(result$id, "P001")
  expect_equal(result$condition, "heart_failure")

})

test_that("map_diagnoses supports prefix matching", {

  diagnoses <- data.frame(
    id = c("P001", "P002", "P003"),
    code = c("I500", "I501", "E119")
  )

  mapping <- data.frame(
    code = "I50",
    condition = "heart_failure",
    match_type = "prefix"
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(nrow(result), 2L)
  expect_equal(result$id, c("P001", "P002"))

})

test_that("map_diagnoses supports multiple conditions", {

  diagnoses <- data.frame(
    id = "P001",
    code = "I500"
  )

  mapping <- data.frame(
    code = c("I500", "I500"),
    condition = c("heart_failure", "cardiovascular"),
    match_type = c("exact", "exact")
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(nrow(result), 2L)

  expect_setequal(
    result$condition,
    c("heart_failure", "cardiovascular")
  )

})

test_that("map_diagnoses removes overlapping duplicate matches", {

  diagnoses <- data.frame(
    id = "P001",
    code = "I500"
  )

  mapping <- data.frame(
    code = c("I50", "I500"),
    condition = c("heart_failure", "heart_failure"),
    match_type = c("prefix", "exact")
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(nrow(result), 1L)

})

test_that("map_diagnoses handles unmatched diagnoses", {

  diagnoses <- data.frame(
    id = "P001",
    code = "J440"
  )

  mapping <- data.frame(
    code = "I50",
    condition = "heart_failure",
    match_type = "prefix"
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(nrow(result), 0L)

  expect_named(
    result,
    c("id", "code", "condition")
  )

})

test_that("map_diagnoses normalises diagnosis codes", {

  diagnoses <- data.frame(
    id = "P001",
    code = " i50.0 "
  )

  mapping <- data.frame(
    code = "I500",
    condition = "heart_failure",
    match_type = "exact"
  )

  result <- map_diagnoses(diagnoses, mapping = mapping)

  expect_equal(result$code, "I500")

})
