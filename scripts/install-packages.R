# Install R packages used by the IWT course notebooks.
# Run once:  source("C:/work/courses/iwt/mine/scripts/install-packages.R")

options(repos = c(
  FLR  = "https://flr.r-universe.dev",
  CRAN = "https://cloud.r-project.org"
))

if (!requireNamespace("remotes", quietly = TRUE))
  install.packages("remotes")
library(remotes)

cran <- c(
  "dplyr", "tidyr", "plyr", "magrittr", "ggplot2",
  "knitr", "rmarkdown", "r4ss", "shiny"
)
to_cran <- cran[!vapply(cran, requireNamespace, logical(1), quietly = TRUE)]
if (length(to_cran)) install.packages(to_cran)

flr <- c("FLCore", "ggplotFL", "FLBRP", "FLasher")
to_flr <- flr[!vapply(flr, requireNamespace, logical(1), quietly = TRUE)]
if (length(to_flr)) install.packages(to_flr)

# Prefer local trees on the instructor machine when present; else GitHub
install_one <- function(local, github) {
  pkg <- sub(".*/", "", local)
  if (requireNamespace(pkg, quietly = TRUE)) {
    message("OK already: ", pkg, " ", packageVersion(pkg))
    return(invisible(TRUE))
  }
  if (dir.exists(local) && file.exists(file.path(local, "DESCRIPTION"))) {
    message("Installing local: ", local)
    remotes::install_local(local, upgrade = "never", force = FALSE)
  } else {
    message("Installing GitHub: ", github)
    remotes::install_github(github, upgrade = "never", force = FALSE)
  }
  invisible(TRUE)
}

install_one("C:/work/flr/00_flr/ss3om",              "flr/ss3om")
install_one("C:/work/flr/02_others/JABBA3",          "henning-winker/JABBA3")
install_one("C:/work/flr/02_others/FLicc",           "henning-winker/FLicc")
install_one("C:/work/flr/02_others/ss3diags2",       "henning-winker/ss3diags2")
install_one("C:/work/flr/01_lauriekell/FLRebuild",   "lauriekell/FLRebuild")
install_one("C:/work/flr/01_lauriekell/sstruth",     "lauriekell/sstruth")

# Optional on this machine
if (dir.exists("C:/work/flr/00_flr/kobe") &&
    !requireNamespace("kobe", quietly = TRUE)) {
  remotes::install_local("C:/work/flr/00_flr/kobe", upgrade = "never")
}

# Optional: rebuild data/lhs.RData (03_lifeHistories uses the prepared file by default)
if (!requireNamespace("FishLife", quietly = TRUE)) {
  message("Optional: installing FishLife (only needed to rebuild lhs.RData)")
  remotes::install_github("James-Thorson-NOAA/FishLife", upgrade = "never")
}
if (!requireNamespace("kableExtra", quietly = TRUE))
  install.packages("kableExtra")
if (!requireNamespace("GGally", quietly = TRUE))
  install.packages("GGally")

pkgs <- c(
  "FLCore", "ggplotFL", "r4ss", "ss3om", "sstruth", "FLRebuild",
  "JABBA3", "FLicc", "ss3diags2", "dplyr", "tidyr", "ggplot2", "plyr"
)
ok <- vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
print(data.frame(Package = pkgs, Installed = ok))
if (!all(ok))
  warning("Missing: ", paste(pkgs[!ok], collapse = ", "))
else
  message("All listed packages are installed.")
