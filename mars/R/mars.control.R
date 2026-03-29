#' MARS Control Parameters
#'
#' @description Create a control object for the \code{\link{mars}} function that
#'   specifies tuning parameters for the MARS algorithm.
#'
#' @param Mmax positive even integer. Maximum number of basis functions from the
#'   forward stepwise pass. Must be >= 2. Default is 2.
#' @param d numeric penalty parameter for the GCV criterion. Default is 3.
#' @param trace logical. If \code{TRUE}, print trace output during the forward
#'   and backward stepwise passes. Default is \code{FALSE}.
#'
#' @return A list of class \code{"mars.control"} with components:
#'   \item{Mmax}{maximum number of basis functions}
#'   \item{d}{GCV penalty parameter}
#'   \item{trace}{logical trace flag}
#'
#' @export
#' @examples
#' mc <- mars.control()
#' mc
#' mars.control(Mmax = 10, d = 3, trace = TRUE)
mars.control <- function(Mmax = 2, d = 3, trace = FALSE) {
  if (Mmax < 2) stop("Mmax must be >= 2")
  control <- list(Mmax = Mmax, d = d, trace = trace)
  class(control) <- "mars.control"
  control
}

#' @keywords internal
validate_mars.control <- function(control) {
  if (!inherits(control, "mars.control")) {
    control <- do.call(mars.control, control)
  }
  if (control$Mmax %% 2 != 0) {
    new_Mmax <- control$Mmax + 1
    warning("Mmax should be an even integer. Setting to ", new_Mmax)
    control$Mmax <- new_Mmax
  }
  control
}
