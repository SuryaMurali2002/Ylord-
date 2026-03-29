#' Print a MARS Model
#'
#' @description Print method for objects of class \code{"mars"}. Displays
#'   the function call and estimated coefficients.
#'
#' @param x an object of class \code{"mars"}.
#' @param ... further arguments passed to or from other methods.
#'
#' @return Invisibly returns the \code{mars} object \code{x}.
#'
#' @export
#' @examples
#' data(ozonel)
#' m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
#' print(m)
print.mars <- function(x, ...) {
  cat("Call:\n")
  print(x$call)
  cat("\nCoefficients:\n")
  print(coef(x))
  invisible(x)
}
