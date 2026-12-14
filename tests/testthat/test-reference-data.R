
#~~~ HFRS reference data ####

test_that("HFRS reference data has the expected structure", {

  expect_s3_class(hfrs_weights, "data.frame")

  expect_equal(nrow(hfrs_weights), 109L)

  expect_named(
    hfrs_weights,
    c("icd_code", "icd_desc", "weight")
  )

  expect_type(hfrs_weights$icd_code, "character")
  expect_type(hfrs_weights$icd_desc, "character")
  expect_type(hfrs_weights$weight, "double")

})

test_that("HFRS ICD codes are valid and unique", {

  expect_false(anyNA(hfrs_weights$icd_code))

  expect_false(anyDuplicated(hfrs_weights$icd_code) > 0L)

  expect_true(all(nchar(hfrs_weights$icd_code) == 3L))

})

test_that("HFRS weights are complete and finite", {

  expect_false(anyNA(hfrs_weights$weight))

  expect_true(all(is.finite(hfrs_weights$weight)))

})

test_that("HFRS reference weights match expected values", {

  expected <- c(
    F00 = 7.1,
    G81 = 4.4,
    G30 = 4.0,
    I69 = 3.7
  )

  actual <- hfrs_weights$weight[
    match(names(expected), hfrs_weights$icd_code)
  ]

  expect_equal(
    unname(actual),
    unname(expected)
  )

})
