\name{summary.mars}
\alias{summary.mars}
\title{Summary of a MARS Model}
\description{
Summary method for objects of class \code{"mars"}. Displays the basis function
structure, followed by the standard linear model summary including coefficient
estimates, standard errors, and R-squared.
}
\usage{
\method{summary}{mars}(object, ...)
}
\arguments{
\item{object}{an object of class \code{"mars"}.}

\item{...}{further arguments passed to or from other methods.}
}
\value{
Invisibly returns the \code{mars} object.
}
\examples{
data(ozonel)
m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
summary(m)
}
