#~~~ Validate scoring weights ####

test_that("validate_weights accepts valid numeric weights", {

  weights <- data.frame(
    condition = c("heart_failure", "diabetes", "renal_disease"),
    weight = c(2, 1, 3)
  )

  result <- validate_weights(weights)

  expect_equal(nrow(result), 3L)
  expect_named(result, c("condition", "weight"))
  expect_equal(result$weight, c(2, 1, 3))

})


test_that("validate_weights accepts negative and zero weights", {

  weights <- data.frame(
    condition = c("condition_a", "condition_b", "condition_c"),
    weight = c(-2, 0, 3)
  )

  result <- validate_weights(weights)

  expect_equal(result$weight, c(-2, 0, 3))

})


test_that("validate_weights trims condition names", {

  weights <- data.frame(
    condition = c(" heart_failure ", " diabetes "),
    weight = c(2, 1)
  )

  result <- validate_weights(weights)

  expect_equal(
    result$condition,
    c("heart_failure", "diabetes")
  )

})


test_that("validate_weights rejects missing required columns", {

  weights <- data.frame(
    condition = "heart_failure"
  )

  expect_error(
    validate_weights(weights),
    "weights must contain condition and weight columns"
  )

})


test_that("validate_weights rejects duplicate conditions", {

  weights <- data.frame(
    condition = c("diabetes", "diabetes"),
    weight = c(1, 2)
  )

  expect_error(
    validate_weights(weights),
    "Weight conditions must be unique"
  )

})


test_that("validate_weights rejects missing conditions", {

  weights <- data.frame(
    condition = c("diabetes", NA),
    weight = c(1, 2)
  )

  expect_error(
    validate_weights(weights),
    "Weight conditions must not be missing or empty"
  )

})


test_that("validate_weights rejects non-numeric weights", {

  weights <- data.frame(
    condition = "diabetes",
    weight = "two"
  )

  expect_error(
    validate_weights(weights),
    "Weights must be numeric"
  )

})


test_that("validate_weights rejects missing and infinite weights", {

  weights <- data.frame(
    condition = c("diabetes", "heart_failure"),
    weight = c(1, Inf)
  )

  expect_error(
    validate_weights(weights),
    "Weights must be finite and non-missing"
  )

})


#~~~ Calculate weighted scores ####

test_that("calculate_score calculates weighted scores correctly", {

  x <- data.frame(
    id = c("P001", "P002", "P003"),
    heart_failure = c(1L, 1L, 0L),
    diabetes = c(1L, 0L, 0L)
  )

  weights <- data.frame(
    condition = c("heart_failure", "diabetes"),
    weight = c(2, 1)
  )

  result <- calculate_score(x, weights)

  expect_equal(result$id, c("P001", "P002", "P003"))
  expect_equal(result$score, c(3, 2, 0))

})


test_that("calculate_score aligns weights by condition name", {

  x <- data.frame(
    id = c("P001", "P002"),
    heart_failure = c(1L, 0L),
    diabetes = c(1L, 1L)
  )

  weights <- data.frame(
    condition = c("diabetes", "heart_failure"),
    weight = c(1, 2)
  )

  result <- calculate_score(x, weights)

  expect_equal(result$score, c(3, 1))

})


test_that("calculate_score supports negative and zero weights", {

  x <- data.frame(
    id = c("P001", "P002"),
    condition_a = c(1L, 0L),
    condition_b = c(1L, 1L),
    condition_c = c(1L, 1L)
  )

  weights <- data.frame(
    condition = c("condition_a", "condition_b", "condition_c"),
    weight = c(3, -2, 0)
  )

  result <- calculate_score(x, weights)

  expect_equal(result$score, c(1, -2))

})


test_that("calculate_score rejects missing weights", {

  x <- data.frame(
    id = "P001",
    heart_failure = 1L,
    diabetes = 1L
  )

  weights <- data.frame(
    condition = "heart_failure",
    weight = 2
  )

  expect_error(
    calculate_score(x, weights),
    "Missing weights for: diabetes"
  )

})


test_that("calculate_score rejects non-binary indicators", {

  x <- data.frame(
    id = "P001",
    diabetes = 2L
  )

  weights <- data.frame(
    condition = "diabetes",
    weight = 1
  )

  expect_error(
    calculate_score(x, weights),
    "Condition indicators must contain only 0 or 1"
  )

})


test_that("calculate_score rejects missing indicators", {

  x <- data.frame(
    id = c("P001", "P002"),
    diabetes = c(1L, NA_integer_)
  )

  weights <- data.frame(
    condition = "diabetes",
    weight = 1
  )

  expect_error(
    calculate_score(x, weights),
    "Condition indicators must contain only 0 or 1"
  )

})


test_that("calculate_score supports custom output names", {

  x <- data.frame(
    id = "P001",
    diabetes = 1L
  )

  weights <- data.frame(
    condition = "diabetes",
    weight = 2
  )

  result <- calculate_score(
    x = x,
    weights = weights,
    score_name = "CHARLSON"
  )

  expect_named(result, c("id", "CHARLSON"))
  expect_equal(result$CHARLSON, 2)

})


test_that("calculate_score handles empty cohorts", {

  x <- data.frame(
    id = character(),
    diabetes = integer()
  )

  weights <- data.frame(
    condition = "diabetes",
    weight = 1
  )

  result <- calculate_score(x, weights)

  expect_equal(nrow(result), 0L)
  expect_named(result, c("id", "score"))

})
