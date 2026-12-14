#~~~ Binary condition matrix ####

test_that("condition_matrix creates binary indicators", {

  matches <- data.frame(
    id = c("P001", "P001", "P002"),
    condition = c("heart_failure", "diabetes", "diabetes")
  )

  result <- condition_matrix(
    x = matches,
    ids = c("P001", "P002", "P003"),
    conditions = c("heart_failure", "diabetes")
  )

  expect_equal(nrow(result), 3L)

  expect_equal(
    result$heart_failure,
    c(1L, 0L, 0L)
  )

  expect_equal(
    result$diabetes,
    c(1L, 1L, 0L)
  )

})


test_that("condition_matrix counts duplicate conditions once", {

  matches <- data.frame(
    id = c("P001", "P001", "P001"),
    condition = c("diabetes", "diabetes", "diabetes")
  )

  result <- condition_matrix(
    x = matches,
    ids = "P001"
  )

  expect_equal(result$diabetes, 1L)

})


test_that("condition_matrix preserves unmatched patients", {

  matches <- data.frame(
    id = "P001",
    condition = "diabetes"
  )

  result <- condition_matrix(
    x = matches,
    ids = c("P001", "P002")
  )

  expect_equal(result$id, c("P001", "P002"))
  expect_equal(result$diabetes, c(1L, 0L))

})


test_that("condition_matrix handles empty matches", {

  matches <- data.frame(
    id = character(),
    condition = character()
  )

  result <- condition_matrix(
    x = matches,
    ids = c("P001", "P002"),
    conditions = c("diabetes", "heart_failure")
  )

  expect_equal(nrow(result), 2L)
  expect_true(all(result$diabetes == 0L))
  expect_true(all(result$heart_failure == 0L))

})


test_that("condition_matrix preserves fixed condition columns", {

  matches <- data.frame(
    id = "P001",
    condition = "diabetes"
  )

  result <- condition_matrix(
    x = matches,
    ids = "P001",
    conditions = c("diabetes", "heart_failure", "renal_disease")
  )

  expect_named(
    result,
    c("id", "diabetes", "heart_failure", "renal_disease")
  )

  expect_equal(result$renal_disease, 0L)

})


test_that("condition_matrix rejects unknown identifiers", {

  matches <- data.frame(
    id = "P999",
    condition = "diabetes"
  )

  expect_error(
    condition_matrix(matches, ids = "P001"),
    "x contains IDs not present in ids"
  )

})


test_that("condition_matrix rejects duplicate identifiers", {

  matches <- data.frame(
    id = "P001",
    condition = "diabetes"
  )

  expect_error(
    condition_matrix(matches, ids = c("P001", "P001")),
    "ids must be unique"
  )

})


test_that("condition_matrix rejects unknown conditions", {

  matches <- data.frame(
    id = "P001",
    condition = "diabetes"
  )

  expect_error(
    condition_matrix(
      matches,
      ids = "P001",
      conditions = "heart_failure"
    ),
    "x contains conditions not present in conditions"
  )

})
