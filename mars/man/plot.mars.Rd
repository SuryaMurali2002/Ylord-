\name{plot.mars}
\alias{plot.mars}
\title{Plot a MARS Model}
\description{
Plot method for objects of class \code{"mars"}. Displays 2D line plots for
single-variable basis functions and 3D perspective plots for two-variable
interaction basis functions.
}
\usage{
\method{plot}{mars}(x, ...)
}
\arguments{
\item{x}{an object of class \code{"mars"}.}

\item{...}{further arguments passed to plotting functions.}
}
\value{
Invisibly returns the \code{mars} object \code{x}.
}
\examples{
data(ozonel)
m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
plot(m)
}
