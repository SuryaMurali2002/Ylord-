test_that("mars returns mars object", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel)
  expect_s3_class(m, "mars")
  expect_s3_class(m, "lm")
})

test_that("mars accepts list as control", {
  data(ozonel)
  expect_no_error(mars(O3 ~ ., data = ozonel, control = list(Mmax = 4, d = 3)))
})

test_that("mars returns correct components", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  expect_true(!is.null(m$B))
  expect_true(!is.null(m$Bfuncs))
  expect_true(!is.null(m$Jstar))
  expect_true(!is.null(m$coefficients))
  expect_true(!is.null(m$x_names))
  expect_true(!is.null(m$x_matrix))
  expect_true(!is.null(m$lofstar))
})

test_that("mars coefficients have correct names", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  coef_names <- names(coef(m))
  expect_equal(coef_names[1], "B0")
  expect_true(all(grepl("^B\\d+$", coef_names)))
})

test_that("mars handles odd Mmax via list control with warning", {
  data(ozonel)
  expect_warning(
    m <- mars(O3 ~ ., data = ozonel, control = list(Mmax = 5L, d = 10, trace = FALSE)),
    "Mmax should be an even integer"
  )
  expect_s3_class(m, "mars")
})
