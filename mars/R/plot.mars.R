#' Plot a MARS Model
#'
#' @description Plot method for objects of class \code{"mars"}. Displays
#'   2D line plots for single-variable basis functions and 3D perspective
#'   plots for two-variable interaction basis functions.
#'
#' @param x an object of class \code{"mars"}.
#' @param ... further arguments passed to plotting functions.
#'
#' @return Invisibly returns the \code{mars} object \code{x}.
#'
#' @export
#' @examples
#' data(ozonel)
#' m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
#' plot(m)
plot.mars <- function(x, ...) {
  bfs <- x$Jstar[-1]

  if (length(bfs) == 0) {
    message("No non-intercept basis functions to plot.")
    return(invisible(x))
  }

  old_par <- par(mfrow = c(1, length(bfs)))
  on.exit(par(old_par))

  for (j in bfs) {
    bf <- x$Bfuncs[[j]]
    n_components <- nrow(bf)

    if (n_components == 1) {
      v     <- bf[1, "v"]
      s     <- bf[1, "s"]
      t_val <- bf[1, "t"]
      vname <- x$x_names[v]

      x_data  <- x$x_matrix[, v]
      x_range <- seq(min(x_data), max(x_data), length.out = 100)
      y_vals  <- h(x_range, s, t_val)

      plot(x_range, y_vals,
           type = "l",
           main = vname,
           xlab = vname,
           ylab = paste0("h(", vname, ")"),
           ...)

    } else if (n_components == 2) {
      v1 <- bf[1, "v"]; s1 <- bf[1, "s"]; t1 <- bf[1, "t"]
      v2 <- bf[2, "v"]; s2 <- bf[2, "s"]; t2 <- bf[2, "t"]
      vname1 <- x$x_names[v1]
      vname2 <- x$x_names[v2]

      x1_data <- x$x_matrix[, v1]
      x2_data <- x$x_matrix[, v2]
      x1_seq  <- seq(min(x1_data), max(x1_data), length.out = 50)
      x2_seq  <- seq(min(x2_data), max(x2_data), length.out = 50)

      z <- outer(x1_seq, x2_seq,
                 FUN = function(a, b) h(a, s1, t1) * h(b, s2, t2))

      graphics::persp(x1_seq, x2_seq, z,
                      main  = paste0(vname1, ":", vname2),
                      xlab  = vname1,
                      ylab  = vname2,
                      zlab  = "h(x)",
                      theta = 45,
                      phi   = 20,
                      shade = 0.5)
    }
  }
  invisible(x)
}
