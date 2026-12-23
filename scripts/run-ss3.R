# Run the SS3 jobs used by the advice notebooks.
#
# 1. Constant-catch forecasts of the base assessment, for 07.3.
# 2. M by h fits and forecasts, for 07.6.
# Indian Ocean forecasts are a separate job: scripts/run-iotc-fwd.R.
#
# Completed runs are skipped. Knit the notebooks afterwards; knitting does
# not start SS3.
#
# From the project folder:
#   Rscript scripts/run-ss3.R
# From scripts/:
#   source("run-ss3.R")

scriptDir <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(normalizePath(f, winslash = "/")))
  if (file.exists("run-ss3-fwd.R"))
    return(normalizePath(".", winslash = "/"))
  if (file.exists("scripts/run-ss3-fwd.R"))
    return(normalizePath("scripts", winslash = "/"))
  stop("Run from the project folder or from scripts/.")
})

old <- setwd(scriptDir)
on.exit(setwd(old), add = TRUE)

message("Base constant-catch forecasts")
source("run-ss3-fwd.R")

message("M by h grid")
source("run-mh-grid.R")

message("SS3 jobs finished.")
