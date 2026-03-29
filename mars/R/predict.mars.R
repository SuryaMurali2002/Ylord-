#' Predict Method for MARS Models
#'
#' @description Generates predictions from a fitted \code{"mars"} model for
#'   new data by evaluating the selected basis functions and applying the
#'   estimated coefficients.
#'
#' @param object an object of class \code{"mars"}.
#' @param newdata a data frame containing the predictor variables. If missing,
#'   the fitted values from the training data are returned.
#' @param ... further arguments passed to or from other methods.
#'
#' @return A numeric vector of predicted values.
#'
#' @export
#' @examples
#' data(ozonel)
#' m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
#' preds <- predict(m, ozonel)
#' head(preds)
predict.mars <- function(object, newdata, ...) {
  if (missing(newdata) || is.null(newdata)) {
    return(as.vector(fitted(object)))
  }

  mf   <- model.frame(object$formula, newdata)
  mt   <- terms(mf)
  Xnew <- model.matrix(mt, mf)[, -1, drop = FALSE]

  N_new <- nrow(Xnew)
  B_new <- matrix(1, nrow = N_new, ncol = length(object$Jstar))

  for (j_idx in seq_along(object$Jstar)) {
    j <- object$Jstar[j_idx]
    if (j == 1) {
      B_new[, j_idx] <- 1
    } else {
      bf  <- object$Bfuncs[[j]]
      col <- rep(1, N_new)
      for (i in 1:nrow(bf)) {
        col <- col * h(Xnew[, bf[i, "v"]], bf[i, "s"], bf[i, "t"])
      }
      B_new[, j_idx] <- col
    }
  }

  coefs <- coef(object)
  pred  <- B_new %*% coefs
  as.vector(pred)
}
