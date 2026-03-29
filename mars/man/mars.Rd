\name{mars}
\alias{mars}
\title{Multivariate Adaptive Regression Splines (MARS)}
\description{
Fit Friedman's Multivariate Adaptive Regression Splines (MARS) model.
}
\usage{
mars(formula, data, control = mars.control())
}
\arguments{
\item{formula}{an R formula.}

\item{data}{a data frame containing the data.}

\item{control}{an object of class \code{"mars.control"}. Default value is the output
of the \code{\link{mars.control}} function. Can also be a plain list with
components \code{Mmax}, \code{d}, and \code{trace}.}
}
\details{
MARS builds a regression model as a sum of basis functions, where each basis
function is a hinge function \eqn{h(x, s, t) = \max(s(x - t), 0)}{h(x, s, t) = max(s*(x - t), 0)}
or a product of such hinge functions. The algorithm proceeds in two phases:

\enumerate{
  \item \strong{Forward pass}: Iteratively adds pairs of basis functions that
    most reduce the GCV criterion, up to a maximum of \code{Mmax} basis functions.
  \item \strong{Backward pass}: Prunes basis functions one at a time, selecting the
    subset that minimizes the GCV criterion.
}

The GCV (Generalized Cross-Validation) criterion provides an efficient
approximation to leave-one-out cross-validation for model selection.
}
\value{
An object of class \code{c("mars", "lm")} containing:
\item{call}{the matched call}
\item{formula}{the formula used}
\item{y}{the response vector}
\item{B}{the full basis function matrix from the forward pass}
\item{Bfuncs}{list describing each basis function (variable, sign, knot)}
\item{x_names}{character vector of predictor variable names}
\item{x_matrix}{the predictor matrix used for fitting}
\item{Jstar}{integer vector of column indices retained after backward pass}
\item{lofstar}{GCV value of the selected model}
Plus all components of the underlying \code{lm} fit on the selected basis.
}
\references{
Friedman, J.H. (1991). Multivariate adaptive regression splines.
\emph{The Annals of Statistics}, 19(1):1-67.
}
\seealso{
\code{\link{mars.control}}, \code{\link{summary.mars}},
\code{\link{plot.mars}}, \code{\link{predict.mars}}, \code{\link{print.mars}}
}
\examples{
data(ozonel)
m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
summary(m)
}
