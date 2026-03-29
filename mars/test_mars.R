# --- 1) Point R at your package folder (change if needed) ---
pkg_path <- "C:/Users/surya/Desktop/STAT 360 Labs/yousuf final project/mars"

# --- 2) Install from source once (re-run after you change package code) ---
install.packages(pkg_path, repos = NULL, type = "source")

# --- 3) Load the package ---
library(mars)

# --- 4) Load bundled data ---
data(ozonel)
str(ozonel)   # 330 rows, 10 columns

# --- 5) Fit a MARS model ---
m <- mars(
  O3 ~ .,
  data = ozonel,
  control = mars.control(Mmax = 6, d = 3)
)

# --- 6) Use it ---
print(m)
summary(m)

# Predictions on the same data (length 330)
p <- predict(m, ozonel)
head(p)

# Fitted values if you omit newdata
head(predict(m))

# Optional: trace the algorithm (verbose)
# m2 <- mars(O3 ~ ., data = ozonel,
#            control = list(Mmax = 6L, d = 10, trace = TRUE))

# Optional: plot basis functions (opens a graphics device)
# plot(m)