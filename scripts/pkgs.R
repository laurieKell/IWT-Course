# Install the package the notebooks load.
# Windows, R 4.6. Public packages come from CRAN and r-universe.
# diags, sstruth, ss3diags2, FLicc, icesdata, and FLRebuild are the
# Windows binaries in bin/windows/contrib/4.6. FishLife is pure R;
# this script downloads the pinned snapshot and installs it.
# CRAN r4ss 1.44.1 is a stub. The FLR universe is listed first and
# supplies r4ss 1.56.0, which contains SS_output.

# virgin="C:/Users/lauri/AppData/Local/R/win-library-course/4.6"
# dir.create(virgin, recursive = TRUE, showWarnings = FALSE)
# .libPaths(c(virgin, tail(.libPaths(), 1)))
# .libPaths()
# source("scripts/pkgs.R")

root=local({
  args=commandArgs(trailingOnly = FALSE)
  f=sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  ofile=sys.frame(1)$ofile
  if (!is.null(ofile))
    return(dirname(dirname(normalizePath(ofile, winslash = "/"))))
  if (dir.exists("bin/windows/contrib/4.6"))
    return(normalizePath(".", winslash = "/"))
  if (dir.exists("../bin/windows/contrib/4.6"))
    return(normalizePath("..", winslash = "/"))
  stop("Open IWT-Course.Rproj and run source(\"scripts/pkgs.R\").")
})

options(repos = c(
  IWT   = paste0("file:///", root),
  FLR   = "https://flr.r-universe.dev",
  JABBA = "https://henning-winker.r-universe.dev",
  CRAN  = "https://cloud.r-project.org"
))

if (.Platform$OS.type == "windows")
  options(pkgType = "binary")

install.packages(c(
  "tidyverse", "plyr", "scales", "knitr", "rmarkdown",
  "MASS", "patchwork", "shiny",
  "mvtnorm", "shape", "sem", "ape",
  "FLCore", "ggplotFL", "FLBRP", "FLasher", "FLife", "ss3om",
  "r4ss", "JABBA3",
  "diags", "sstruth", "ss3diags2", "FLicc", "icesdata", "FLRebuild"
))

# Leave an existing rfishbase in place. Install it only when it is missing.
if (!requireNamespace("rfishbase", quietly = TRUE))
  install.packages("rfishbase")

fishlife="3.1.0"
if (!requireNamespace("FishLife", quietly = TRUE) ||
    packageVersion("FishLife") < fishlife) {
  install.packages(
    "https://github.com/James-Thorson-NOAA/FishLife/archive/54c42400ba3ab2694c7d5aa828b1d59695e6b5ed.tar.gz",
    repos = NULL,
    type = "source"
  )
}
