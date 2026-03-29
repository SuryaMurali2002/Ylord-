#' @keywords internal
h <- function(x, s, t) {
  pmax(s * (x - t), 0)
}

#' @keywords internal
gcv <- function(y, B, d) {
  N <- length(y)
  M <- ncol(B)
  lm_fit <- lm(y ~ B - 1)
  RSS <- sum(residuals(lm_fit)^2)
  C_tilde <- (M + 1) + d * (M - 1) / 2
  GCV_val <- (RSS / N) / (1 - C_tilde / N)^2
  GCV_val
}

#' @keywords internal
fwd_stepwise <- function(y, B, Bfuncs, X, control) {
  p <- ncol(X)
  Nb <- ncol(B)

  while (Nb < control$Mmax + 1) {
    if (control$trace) cat("M", Nb, "\n")
    lof_best <- Inf
    m_best <- NULL
    v_best <- NULL
    t_best <- NULL

    for (m in 1:Nb) {
      if (is.null(Bfuncs[[m]])) {
        svars <- 1:p
      } else {
        svars <- setdiff(1:p, Bfuncs[[m]][, "v"])
      }
      if (control$trace) cat("M, m, svars", Nb, m, svars, "\n")

      for (v in svars) {
        tt <- sort(unique(X[B[, m] > 0, v]))

        for (t_val in tt) {
          B_new <- cbind(B,
                         B[, m] * h(X[, v],  1, t_val),
                         B[, m] * h(X[, v], -1, t_val))
          lof <- gcv(y, B_new, control$d)
          if (lof < lof_best) {
            lof_best <- lof
            m_best   <- m
            v_best   <- v
            t_best   <- t_val
          }
        }
      }
    }

    B <- cbind(B,
               B[, m_best] * h(X[, v_best],  1, t_best),
               B[, m_best] * h(X[, v_best], -1, t_best))

    Bfuncs[[Nb + 1]] <- rbind(Bfuncs[[m_best]], c(s =  1, v = v_best, t = t_best))
    Bfuncs[[Nb + 2]] <- rbind(Bfuncs[[m_best]], c(s = -1, v = v_best, t = t_best))

    Nb <- Nb + 2
  }
  list(B = B, Bfuncs = Bfuncs)
}

#' @keywords internal
bwd_stepwise <- function(y, B, Bfuncs, control) {
  Jstar <- 1:ncol(B)
  lofstar <- gcv(y, B, control$d)
  best_Jstar <- Jstar

  for (M in ncol(B):2) {
    L <- setdiff(Jstar, 1)
    if (control$trace) cat("L:", L, "\n")

    b_lof <- Inf
    b_K   <- NULL

    for (k in L) {
      K_try <- setdiff(L, k)
      lof_k <- gcv(y, B[, c(1, K_try), drop = FALSE], control$d)
      if (control$trace) cat("M:K:lof", M, ":", K_try, ":", lof_k, "\n")

      if (lof_k < b_lof) {
        b_lof <- lof_k
        b_K   <- K_try
      }
    }
    if (control$trace) cat("M:Jstar:lofstar", M, ":", b_K, ":", b_lof, "\n")

    Jstar <- c(1, b_K)
    if (b_lof < lofstar) {
      lofstar <- b_lof
      best_Jstar <- Jstar
    }
  }
  list(Jstar = best_Jstar, lofstar = lofstar)
}

#' Multivariate Adaptive Regression Splines (MARS)
#'
#' @description Fit Friedman's Multivariate Adaptive Regression Splines (MARS) model.
#'
#' @param formula an R formula.
#' @param data a data frame containing the data.
#' @param control an object of class \code{"mars.control"}. Default value is the output
#'   of the \code{\link{mars.control}} function. Can also be a plain list with
#'   components \code{Mmax}, \code{d}, and \code{trace}.
#'
#' @details
#' MARS builds a regression model as a sum of basis functions, where each basis
#' function is a hinge function \eqn{h(x, s, t) = \max(s(x - t), 0)} or a product
#' of such hinge functions. The algorithm proceeds in two phases:
#'
#' \enumerate{
#'   \item \strong{Forward pass}: Iteratively adds pairs of basis functions that
#'     most reduce the GCV criterion, up to a maximum of \code{Mmax} basis functions.
#'   \item \strong{Backward pass}: Prunes basis functions one at a time, selecting the
#'     subset that minimizes the GCV criterion.
#' }
#'
#' The GCV (Generalized Cross-Validation) criterion provides an efficient
#' approximation to leave-one-out cross-validation for model selection.
#'
#' @return An object of class \code{c("mars", "lm")} containing:
#'   \item{call}{the matched call}
#'   \item{formula}{the formula used}
#'   \item{y}{the response vector}
#'   \item{B}{the full basis function matrix from the forward pass}
#'   \item{Bfuncs}{list describing each basis function (variable, sign, knot)}
#'   \item{x_names}{character vector of predictor variable names}
#'   \item{x_matrix}{the predictor matrix used for fitting}
#'   \item{Jstar}{integer vector of column indices retained after backward pass}
#'   \item{lofstar}{GCV value of the selected model}
#'   Plus all components of the underlying \code{lm} fit on the selected basis.
#'
#' @references
#' Friedman, J.H. (1991). Multivariate adaptive regression splines.
#' \emph{The Annals of Statistics}, 19(1):1-67.
#'
#' @seealso \code{\link{mars.control}}, \code{\link{summary.mars}},
#'   \code{\link{plot.mars}}, \code{\link{predict.mars}}, \code{\link{print.mars}}
#'
#' @export
#' @examples
#' data(ozonel)
#' m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
#' summary(m)
mars <- function(formula, data, control = mars.control()) {
  cl <- match.call()

  if (!inherits(control, "mars.control")) {
    control <- do.call(mars.control, control)
  }
  control <- validate_mars.control(control)

  mf <- model.frame(formula, data)
  mt <- attr(mf, "terms")
  y  <- model.response(mf)
  X  <- model.matrix(mt, mf)[, -1, drop = FALSE]
  x_names <- colnames(X)

  B_init <- matrix(1, nrow = nrow(X), ncol = 1)
  colnames(B_init) <- "B1"
  Bfuncs_init <- list(NULL)

  fwd <- fwd_stepwise(y, B_init, Bfuncs_init, X, control)
  B      <- fwd$B
  Bfuncs <- fwd$Bfuncs

  colnames(B) <- paste0("B", 1:ncol(B))

  bwd     <- bwd_stepwise(y, B, Bfuncs, control)
  Jstar   <- bwd$Jstar
  lofstar <- bwd$lofstar

  B_final <- B[, Jstar, drop = FALSE]
  final_names <- colnames(B)[Jstar]
  final_names[1] <- "B0"
  colnames(B_final) <- final_names

  B_df <- as.data.frame(B_final)
  B_df$y <- y
  lm_fit <- lm(y ~ . - 1, data = B_df)

  result <- lm_fit
  result$call     <- cl
  result$formula  <- formula
  result$y        <- y
  result$B        <- B
  result$Bfuncs   <- Bfuncs
  result$x_names  <- x_names
  result$x_matrix <- X
  result$Jstar    <- Jstar
  result$lofstar  <- lofstar
  result$control  <- control
  class(result) <- c("mars", "lm")
  result
}
