\name{print.mars}
\alias{print.mars}
\title{Print a MARS Model}
\description{
Print method for objects of class \code{"mars"}. Displays the function call
and estimated coefficients.
}
\usage{
\method{print}{mars}(x, ...)
}
\arguments{
\item{x}{an object of class \code{"mars"}.}

\item{...}{further arguments passed to or from other methods.}
}
\value{
Invisibly returns the \code{mars} object \code{x}.
}
\examples{
data(ozonel)
m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
print(m)
}
