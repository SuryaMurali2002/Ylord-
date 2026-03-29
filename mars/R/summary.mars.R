#' Summary of a MARS Model
#'
#' @description Summary method for objects of class \code{"mars"}. Displays
#'   the basis function structure, followed by the standard linear model summary
#'   including coefficient estimates, standard errors, and R-squared.
#'
#' @param object an object of class \code{"mars"}.
#' @param ... further arguments passed to or from other methods.
#'
#' @return Invisibly returns the \code{mars} object.
#'
#' @export
#' @examples
#' data(ozonel)
#' m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
#' summary(m)
summary.mars <- function(object, ...) {
  cat("Basis functions:\n")
  cat("B1: Intercept\n")

  for (j in object$Jstar[-1]) {
    cat(paste0("B", j, ":\n"))
    bf <- object$Bfuncs[[j]]
    for (i in 1:nrow(bf)) {
      vname <- object$x_names[bf[i, "v"]]
      s_val <- bf[i, "s"]
      t_val <- bf[i, "t"]
      cat(sprintf("  Component %d:  variable %s; sign %g; knot at %g\n",
                  i, vname, s_val, t_val))
    }
  }

  cat("\n")
  lm_summary <- summary.lm(object)
  print(lm_summary)
  invisible(object)
}
