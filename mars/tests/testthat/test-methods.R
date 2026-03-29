test_that("predict.mars works on training data", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  preds <- predict(m, ozonel)
  expect_equal(length(preds), nrow(ozonel))
  expect_true(is.numeric(preds))
})

test_that("predict.mars returns fitted values when no newdata", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  preds <- predict(m)
  expect_equal(length(preds), nrow(ozonel))
})

test_that("summary.mars runs without error", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  expect_no_error(capture.output(summary(m)))
})

test_that("print.mars runs without error", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  expect_no_error(capture.output(print(m)))
})

test_that("plot.mars runs without error", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  pdf(NULL)
  on.exit(dev.off())
  expect_no_error(plot(m))
})

test_that("anova works via lm inheritance", {
  data(ozonel)
  m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 4))
  a <- anova(m)
  expect_s3_class(a, "anova")
})
