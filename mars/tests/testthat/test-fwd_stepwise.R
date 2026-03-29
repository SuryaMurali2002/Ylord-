test_that("fwd_stepwise returns correct number of columns", {
  data(ozonel)
  X <- as.matrix(ozonel[, -1])
  y <- ozonel$O3
  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  ctrl <- mars.control(Mmax = 4)
  result <- mars:::fwd_stepwise(y, B_init, list(NULL), X, ctrl)
  expect_equal(ncol(result$B), ctrl$Mmax + 1)
})

test_that("fwd_stepwise returns correct Bfuncs structure", {
  data(ozonel)
  X <- as.matrix(ozonel[, -1])
  y <- ozonel$O3
  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  ctrl <- mars.control(Mmax = 4)
  result <- mars:::fwd_stepwise(y, B_init, list(NULL), X, ctrl)
  expect_equal(length(result$Bfuncs), ctrl$Mmax + 1)
  expect_null(result$Bfuncs[[1]])
  for (i in 2:length(result$Bfuncs)) {
    expect_true(is.matrix(result$Bfuncs[[i]]))
    expect_true(all(c("s", "v", "t") %in% colnames(result$Bfuncs[[i]])))
  }
})

test_that("fwd_stepwise first column is intercept", {
  data(ozonel)
  X <- as.matrix(ozonel[, -1])
  y <- ozonel$O3
  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  ctrl <- mars.control(Mmax = 2)
  result <- mars:::fwd_stepwise(y, B_init, list(NULL), X, ctrl)
  expect_true(all(result$B[, 1] == 1))
})
