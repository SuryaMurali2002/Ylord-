\name{mars.control}
\alias{mars.control}
\title{MARS Control Parameters}
\description{
Create a control object for the \code{\link{mars}} function that
specifies tuning parameters for the MARS algorithm.
}
\usage{
mars.control(Mmax = 2, d = 3, trace = FALSE)
}
\arguments{
\item{Mmax}{positive even integer. Maximum number of basis functions from the
forward stepwise pass. Must be >= 2. Default is 2.}

\item{d}{numeric penalty parameter for the GCV criterion. Default is 3.}

\item{trace}{logical. If \code{TRUE}, print trace output during the forward
and backward stepwise passes. Default is \code{FALSE}.}
}
\value{
A list of class \code{"mars.control"} with components:
\item{Mmax}{maximum number of basis functions}
\item{d}{GCV penalty parameter}
\item{trace}{logical trace flag}
}
\examples{
mc <- mars.control()
mc
mars.control(Mmax = 10, d = 3, trace = TRUE)
}
