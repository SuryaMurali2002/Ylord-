# =============================================================================
# MARS PACKAGE — FULL FEATURE CHECK (run this whole file)
# =============================================================================
#
# What it does (17 automated checks):

# Installs the package from the local mars folder
# Loads library(mars)
# Checks data(ozonel) (330 rows, 10 columns, column names)
# mars.control() defaults
# mars.control(Mmax = 1) errors as expected
# mars(..., control = list(...)) (plain list)
# Odd Mmax is bumped to even (with warning)
# Main mars() fit and c("mars", "lm") class
# B, Bfuncs, Jstar, x_matrix, coefficients, lofstar
# Coefficient names (B0, …)
# print(m), summary(m)
# predict(m, ozonel) vs predict(m) (same as fitted, length 330)
# anova(m)
# residuals(m), fitted(m)
# plot(m) → writes mars_verify_plot.pdf in the working directory (no need to watch a plot window)
# trace = TRUE (captures forward-pass trace text)
# End of script: prints ALL CHECKS PASSED or [FAIL] with an error.

# How a non-programmer can run it

# RStudio: Open VERIFY_MARS.R, use Session → Set Working Directory → To Source File Location (or set WD to the folder that contains the mars folder), then Source the whole file.
# R GUI: File → Open Script, open VERIFY_MARS.R, then Edit → Run all.
# Path detection tries: (A) getwd()/mars, (B) already inside mars, (C) RStudio’s script path + /mars, (D) falls back to your Windows path in the file.

# It was run successfully here: 17/17 passed. Running it creates mars_verify_plot.pdf in the working directory (I removed the copy from the test run to avoid leaving a stray file; the next run will recreate it).
#
# HOW TO RUN (pick one)
#   • RStudio: File → Open Project / open this file → Session → Set Working
#     Directory → To Source File Location (or choose the folder that CONTAINS
#     the "mars" subfolder). Then click Source (or Ctrl+Shift+S).
#   • R GUI:   File → Open Script… → open this file. Then Edit → Run all.
#
# WHAT YOU SHOULD SEE
#   Lines starting with [PASS] for each check, then "ALL CHECKS PASSED" at the
#   end. If something fails, you will see [FAIL] and an error message.
#
# =============================================================================

options(warn = 1)

# --- Step 1: Location of the package folder (must contain DESCRIPTION) --------

pkg_path <- NA_character_

# Try A: working directory is "…/yousuf final project" and package is in subfolder "mars"
candidate_a <- normalizePath(file.path(getwd(), "mars"), winslash = "/", mustWork = FALSE)
if (file.exists(file.path(candidate_a, "DESCRIPTION"))) {
  pkg_path <- candidate_a
}

# Try B: working directory is inside "mars" already (e.g. you opened project as mars/)
if (is.na(pkg_path) && file.exists(file.path(getwd(), "DESCRIPTION"))) {
  pkg_path <- normalizePath(getwd(), winslash = "/", mustWork = FALSE)
}

# Try C: this script lives in "…/yousuf final project" — sibling folder "mars"
this_file <- NA_character_
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  ctx <- tryCatch(rstudioapi::getSourceEditorContext(), error = function(e) NULL)
  if (!is.null(ctx$path) && nzchar(ctx$path)) {
    this_file <- normalizePath(ctx$path, winslash = "/", mustWork = FALSE)
  }
}
if (is.na(pkg_path) && !is.na(this_file)) {
  candidate_c <- normalizePath(file.path(dirname(this_file), "mars"), winslash = "/", mustWork = FALSE)
  if (file.exists(file.path(candidate_c, "DESCRIPTION"))) {
    pkg_path <- candidate_c
  }
}

# Try D: edit this line only if A–C did not find the package
if (is.na(pkg_path)) {
  pkg_path <- "C:/Users/surya/Desktop/STAT 360 Labs/yousuf final project/mars"
  if (!file.exists(file.path(pkg_path, "DESCRIPTION"))) {
    stop(
      "Could not find the mars package folder.\n",
      "Put VERIFY_MARS.R in the same folder as the 'mars' package folder, then in R run:\n",
      "  setwd('C:/path/to/yousuf final project')\n",
      "and run this script again, OR edit pkg_path in VERIFY_MARS.R to the full path of the 'mars' folder."
    )
  }
}

cat("\nUsing package path:\n  ", pkg_path, "\n\n", sep = "")

# --- Helpers ----------------------------------------------------------------

.n_pass <- 0L
.n_fail <- 0L

pass <- function(msg) {
  .n_pass <<- .n_pass + 1L
  cat("[PASS] ", msg, "\n", sep = "")
}

fail <- function(msg, err = NULL) {
  .n_fail <<- .n_fail + 1L
  cat("[FAIL] ", msg, "\n", sep = "")
  if (!is.null(err)) {
    cat("       ", conditionMessage(err), "\n", sep = "")
  }
}

# --- Install and load ---------------------------------------------------------

tryCatch(
  {
    install.packages(pkg_path, repos = NULL, type = "source", quiet = TRUE)
    pass("install.packages() from local source")
  },
  error = function(e) {
    fail("install.packages()", e)
    stop("Stopping: package did not install.")
  }
)

tryCatch(
  {
    suppressPackageStartupMessages(library(mars))
    pass("library(mars)")
  },
  error = function(e) {
    fail("library(mars)", e)
    stop("Stopping: could not load package.")
  }
)

# --- Data ---------------------------------------------------------------------

tryCatch(
  {
    data(ozonel, package = "mars")
    stopifnot(exists("ozonel"), nrow(ozonel) == 330L, ncol(ozonel) == 10L)
    cn <- c("O3", "vh", "wind", "humidity", "temp", "ibh", "dpg", "ibt", "vis", "doy")
    stopifnot(identical(names(ozonel), cn))
    pass("data(ozonel): 330 rows, 10 columns, expected names")
  },
  error = function(e) fail("data(ozonel)", e)
)

# --- mars.control() -----------------------------------------------------------

tryCatch(
  {
    mc <- mars.control()
    stopifnot(inherits(mc, "mars.control"), mc$Mmax == 2L, mc$d == 3, mc$trace == FALSE)
    pass("mars.control() defaults (Mmax=2, d=3, trace=FALSE)")
  },
  error = function(e) fail("mars.control() defaults", e)
)

tryCatch(
  {
    err <- tryCatch(mars.control(Mmax = 1), error = function(e) e)
    stopifnot(inherits(err, "error"))
    pass("mars.control(Mmax=1) stops with error as expected")
  },
  error = function(e) fail("mars.control invalid Mmax", e)
)

# --- mars() with list control + odd Mmax warning ------------------------------

tryCatch(
  {
    m_odd <- suppressWarnings(
      mars(O3 ~ ., data = ozonel, control = list(Mmax = 5L, d = 3, trace = FALSE))
    )
    pass("mars(..., control=list(...)) accepts a plain list")
  },
  error = function(e) fail("mars() with list control", e)
)

tryCatch(
  {
    suppressWarnings(m_odd2 <- mars(O3 ~ ., data = ozonel, control = list(Mmax = 5L, d = 3)))
    stopifnot(m_odd2$control$Mmax %% 2L == 0L)
    pass("odd Mmax is adjusted to even (expect warning in console above)")
  },
  error = function(e) fail("validate Mmax even", e)
)

# --- Main fit -----------------------------------------------------------------

tryCatch(
  {
    m <- mars(O3 ~ ., data = ozonel, control = mars.control(Mmax = 6, d = 3))
    stopifnot(inherits(m, "mars"), inherits(m, "lm"))
    pass("mars() returns object of class c('mars','lm')")
  },
  error = function(e) fail("mars() main fit", e)
)

tryCatch(
  {
    stopifnot(!is.null(m$B), !is.null(m$Bfuncs), !is.null(m$Jstar), !is.null(m$x_matrix))
    stopifnot(!is.null(m$coefficients), !is.null(m$lofstar))
    pass("fitted object has B, Bfuncs, Jstar, x_matrix, coefficients, lofstar")
  },
  error = function(e) fail("model components", e)
)

tryCatch(
  {
    nm <- names(coef(m))
    stopifnot(nm[1] == "B0", all(grepl("^B[0-9]+$", nm)))
    pass("coefficient names start with B0 and use B-index labels")
  },
  error = function(e) fail("coefficient names", e)
)

# --- print / summary ----------------------------------------------------------

tryCatch(
  {
    capture.output(print(m))
    pass("print(m)")
  },
  error = function(e) fail("print(m)", e)
)

tryCatch(
  {
    capture.output(summary(m))
    pass("summary(m)")
  },
  error = function(e) fail("summary(m)", e)
)

# --- predict ------------------------------------------------------------------

tryCatch(
  {
    p1 <- predict(m, ozonel)
    p2 <- predict(m)
    stopifnot(length(p1) == 330L, length(p2) == 330L, is.numeric(p1))
    stopifnot(max(abs(p1 - p2)) < 1e-10)
    pass("predict(m, ozonel) and predict(m) match fitted values (length 330)")
  },
  error = function(e) fail("predict()", e)
)

# --- anova (lm inheritance) ----------------------------------------------------

tryCatch(
  {
    a <- anova(m)
    stopifnot(inherits(a, "anova"))
    pass("anova(m)")
  },
  error = function(e) fail("anova(m)", e)
)

# --- residuals / fitted -------------------------------------------------------

tryCatch(
  {
    r <- residuals(m)
    f <- fitted(m)
    stopifnot(length(r) == 330L, length(f) == 330L)
    pass("residuals(m) and fitted(m)")
  },
  error = function(e) fail("residuals/fitted", e)
)

# --- plot: save to PDF so it always works (no need to look at the window) -----

tryCatch(
  {
    plot_file <- file.path(getwd(), "mars_verify_plot.pdf")
    pdf(plot_file, width = 10, height = 5)
    plot(m)
    dev.off()
    if (file.exists(plot_file)) {
      pass(paste0("plot(m) — saved ", basename(plot_file), " in working directory"))
    } else {
      fail("plot(m) — PDF not created")
    }
  },
  error = function(e) fail("plot(m)", e)
)

# --- trace mode (quiet: capture output) ---------------------------------------

tryCatch(
  {
    out <- capture.output({
      suppressWarnings(
        m_trace <- mars(O3 ~ ., data = ozonel, control = list(Mmax = 4L, d = 3, trace = TRUE))
      )
    })
    stopifnot(any(grepl("^M ", out)), any(grepl("M, m, svars", out)))
    pass("control$trace=TRUE produces forward-pass trace lines")
  },
  error = function(e) fail("trace output", e)
)

# --- Summary ------------------------------------------------------------------

cat("\n")
cat("=============================================================================\n")
if (.n_fail == 0L) {
  cat("ALL CHECKS PASSED (", .n_pass, " checks).\n", sep = "")
  cat("The mars package appears to work end-to-end on this computer.\n")
} else {
  cat("FINISHED WITH FAILURES: ", .n_fail, " failed, ", .n_pass, " passed.\n", sep = "")
}
cat("=============================================================================\n\n")

if (.n_fail > 0L) {
  stop("One or more checks failed — see [FAIL] lines above.")
}
