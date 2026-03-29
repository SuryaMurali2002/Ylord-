\name{ozonel}
\alias{ozonel}
\docType{data}
\title{Ozone Data from Los Angeles}
\description{
Daily measurements of ozone concentration and meteorological
variables in Los Angeles. Originally from the \pkg{earth} package.
}
\usage{data(ozonel)}
\format{
A data frame with 330 rows and 10 columns:
\describe{
  \item{O3}{ozone concentration (response variable)}
  \item{vh}{Vandenberg 500 millibar height}
  \item{wind}{wind speed}
  \item{humidity}{humidity}
  \item{temp}{temperature}
  \item{ibh}{inversion base height}
  \item{dpg}{Daggot pressure gradient}
  \item{ibt}{inversion base temperature}
  \item{vis}{visibility}
  \item{doy}{day of the year}
}
}
\source{
\pkg{earth} package
}
\examples{
data(ozonel)
str(ozonel)
}
