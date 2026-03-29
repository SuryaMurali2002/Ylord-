test_that("bwd_stepwise returns valid Jstar", {
  data(ozonel)
  X <- as.matrix(ozonel[, -1])
  y <- ozonel$O3
  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  ctrl <- mars.control(Mmax = 4)
  fwd <- mars:::fwd_stepwise(y, B_init, list(NULL), X, ctrl)
  bwd <- mars:::bwd_stepwise(y, fwd$B, fwd$Bfuncs, ctrl)
  expect_true(1 %in% bwd$Jstar)
  expect_true(all(bwd$Jstar %in% 1:ncol(fwd$B)))
  expect_true(is.numeric(bwd$lofstar))
})

test_that("bwd_stepwise reduces model size", {
  data(ozonel)
  X <- as.matrix(ozonel[, -1])
  y <- ozonel$O3
  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  ctrl <- mars.control(Mmax = 6)
  fwd <- mars:::fwd_stepwise(y, B_init, list(NULL), X, ctrl)
  bwd <- mars:::bwd_stepwise(y, fwd$B, fwd$Bfuncs, ctrl)
  expect_true(length(bwd$Jstar) <= ncol(fwd$B))
})
