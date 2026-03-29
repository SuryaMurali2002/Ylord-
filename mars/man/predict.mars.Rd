\name{predict.mars}
\alias{predict.mars}
\title{Predict Method for MARS Models}
\description{
Generates predictions from a fitted \code{"mars"} model for new data by
evaluating the selected basis functions and applying the estimated coefficients.
}
\usage{
\method{predict}{mars}(object, newdata, ...)
}
\arguments{
\item{object}{an object of class \code{"mars"}.}

\item{newdata}{a data frame containing the predictor variables. If missing,
the fitted values from the training data are returned.}

\item{...}{further arguments passed to or from other methods.}
}
\value{
A numeric vector of predicted values.
}
\examples{
data(ozonel)
m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
preds <- predict(m, ozonel)
head(preds)
}
