test_that("mars.control returns correct class", {
  mc <- mars.control()
  expect_s3_class(mc, "mars.control")
})

test_that("mars.control default values", {
  mc <- mars.control()
  expect_equal(mc$Mmax, 2)
  expect_equal(mc$d, 3)
  expect_false(mc$trace)
})

test_that("mars.control accepts custom values", {
  mc <- mars.control(Mmax = 10, d = 5, trace = TRUE)
  expect_equal(mc$Mmax, 10)
  expect_equal(mc$d, 5)
  expect_true(mc$trace)
})

test_that("validate_mars.control fixes odd Mmax", {
  mc <- mars.control(Mmax = 5)
  expect_warning(mc_valid <- validate_mars.control(mc),
                 "Mmax should be an even integer")
  expect_equal(mc_valid$Mmax, 6)
})

test_that("mars.control stops on invalid Mmax", {
  expect_error(mars.control(Mmax = 1), "Mmax must be >= 2")
})

test_that("validate_mars.control coerces plain list", {
  mc <- validate_mars.control(list(Mmax = 4, d = 3, trace = FALSE))
  expect_s3_class(mc, "mars.control")
  expect_equal(mc$Mmax, 4)
})
