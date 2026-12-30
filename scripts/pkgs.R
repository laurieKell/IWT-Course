# Install every package the notebooks load.
# R 4.6. Public packages come from CRAN and r-universe.
#
# Windows: diags, sstruth, ss3diags2, FLicc, icesdata, FLRebuild, and kobe are
# the Windows binaries in bin/windows/contrib/4.6, so no Rtools is needed.
# macOS / Linux: the same seven packages are built from GitHub at the commits
# pinned in renv.lock. This needs a compiler (Xcode command line tools on
# macOS; build-essential on Linux) and GSL (brew install gsl; libgsl-dev).
#
# FishLife and SPMpriors are pure R; this script downloads the pinned
# GitHub snapshots and installs them. GGally and jsonlite come from CRAN.
#
# Offline (Windows, R 4.6): unzip iwt-offline-win-r4.6.zip inside the
# IWT-Course folder, so that offline/bin/windows/contrib/4.6/PACKAGES exists.
# The script then installs every package from that folder and makes no
# internet calls. To build it, see sessions/notes/offline-bundle.md.
# CRAN r4ss 1.44.1 is a stub. The FLR universe is listed first and
# supplies r4ss 1.56.0, which contains SS_output.

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  ofile <- sys.frame(1)$ofile
  if (!is.null(ofile))
    return(dirname(dirname(normalizePath(ofile, winslash = "/"))))
  if (dir.exists("bin/windows/contrib/4.6"))
    return(normalizePath(".", winslash = "/"))
  if (dir.exists("../bin/windows/contrib/4.6"))
    return(normalizePath("..", winslash = "/"))
  stop("Open IWT-Course.Rproj and run source(\"scripts/pkgs.R\").")
})

windows <- .Platform$OS.type == "windows"
win_bin <- file.path(root, "bin", "windows", "contrib", "4.6", "PACKAGES")

# --- offline switch ---------------------------------------------------------
off_dir <- file.path(root, "offline")
off_bin <- file.path(off_dir, "bin", "windows", "contrib", "4.6", "PACKAGES")
offline <- file.exists(off_bin)

if (offline && !windows) {
  message("offline/ holds Windows binaries only; installing from the internet.")
  offline <- FALSE
}

if (offline) {
  rv <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")
  if (rv != "4.6")
    stop("The offline bundle is for R 4.6; this is R ", rv,
         ". Install R 4.6 or remove offline/ and use the internet.")

  repos <- c(IWT = paste0("file:///", off_dir))
  options(repos = repos, pkgType = "binary")
  message("Offline install from ", off_dir)

  install.packages(c(
    "tidyverse", "plyr", "scales", "knitr", "rmarkdown",
    "MASS", "patchwork", "shiny",
    "mvtnorm", "shape", "sem", "ape", "reshape2", "rprojroot",
    "FLCore", "ggplotFL", "FLBRP", "FLasher", "FLife", "ss3om",
    "r4ss", "JABBA3", "rstan", "tmbstan",
    "diags", "sstruth", "ss3diags2", "FLicc", "icesdata", "FLRebuild",
    "kobe", "rfishbase", "GGally", "jsonlite"
  ), repos = repos, type = "binary")

  # FishLife is pure R. Current bundles carry it as a binary; older ones as a
  # source archive, which installs without Rtools.
  fl_src <- file.path(off_dir, "src", "contrib", "FishLife_3.1.0.tar.gz")
  if (file.exists(fl_src)) {
    install.packages(fl_src, repos = NULL, type = "source")
  } else {
    install.packages("FishLife", repos = repos, type = "binary")
  }

  # SPMpriors is GitHub-only. Current bundles can carry a binary; a source
  # archive installs without Rtools.
  spm_src <- file.path(off_dir, "src", "contrib", "SPMpriors_1.0.4.tar.gz")
  if (file.exists(spm_src)) {
    install.packages(spm_src, repos = NULL, type = "source")
  } else if (!requireNamespace("SPMpriors", quietly = TRUE)) {
    install.packages("SPMpriors", repos = repos, type = "binary")
  }

  need <- c("tidyverse", "plyr", "knitr", "rmarkdown", "FLCore", "ggplotFL",
            "FLBRP", "FLasher", "FLife", "ss3om", "r4ss", "JABBA3",
            "rstan", "tmbstan",
            "diags", "sstruth", "ss3diags2", "FLicc", "icesdata",
            "FLRebuild", "kobe", "FishLife",
            "GGally", "jsonlite", "SPMpriors", "shiny", "ggplot2", "dplyr")
  miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss))
    stop("These packages did not install: ", paste(miss, collapse = ", "))
  message("All course packages are installed (offline).")
} else {

  # Keep a CRAN mirror that is already set (for example Posit Package Manager
  # binaries on Linux); otherwise use the cloud mirror. Never keep a file://
  # CRAN path: the local tree only has Windows binaries, so Linux/macOS would
  # look for the missing src/contrib/PACKAGES index.
  cran <- getOption("repos")[["CRAN"]]
  if (is.null(cran) || is.na(cran) || identical(cran, "@CRAN@") ||
      grepl("^file:", cran))
    cran <- "https://cloud.r-project.org"

  repos <- c(
    FLR   = "https://flr.r-universe.dev",
    JABBA = "https://henning-winker.r-universe.dev",
    CRAN  = unname(cran)
  )
  # Local Windows binaries only. Do not register this repo on macOS/Linux:
  # R would request <root>/src/contrib/PACKAGES and fail.
  if (windows && file.exists(win_bin))
    repos <- c(IWT = paste0("file:///", root), repos)
  options(repos = repos)

  if (windows)
    options(pkgType = "binary")

  message("Installing from: ", paste(sprintf("%s=%s", names(repos), repos),
                                     collapse = ", "))

  install.packages(c(
    "tidyverse", "plyr", "scales", "knitr", "rmarkdown",
    "MASS", "patchwork", "shiny",
    "mvtnorm", "shape", "sem", "ape", "reshape2",
    "emdbook", "coda", "data.table", "tidyr", "magrittr",
    "dplyr", "ggplot2", "GGally", "jsonlite",
    "FLCore", "ggplotFL", "FLBRP", "FLasher", "FLife", "ss3om",
    "r4ss", "JABBA3", "rstan", "tmbstan"
  ), repos = repos)

  # Course packages that are not on CRAN or r-universe.
  # Windows: bundled binaries. Elsewhere: GitHub at the commits in renv.lock.
  course <- c(
    diags     = "flr/diags@10b5ba2a278af4bd7b0867f6e0d4bae1bdaf4065",
    sstruth   = "lauriekell/sstruth@99087c30e3327c408ef32a00154ef0abaf60abf8",
    ss3diags2 = "Henning-Winker/ss3diags2@fc23aed6e2c258844bc639c6591c8fced0b4ba5f",
    FLicc     = "Henning-Winker/FLicc@78111a6e95e5e6f9af7911cf99e9b0769c0d3da8",
    icesdata  = "flr/icesdata@c084fca84e86ec22f580cd747f91b974b18c6e3d",
    FLRebuild = "lauriekell/FLRebuild@ec0cfc9c86a2b23753b815f6118d1c6df8c58c03",
    kobe      = "flr/kobe@f51b82eafb37521cbdc12dcf80642eda299159a1"
  )

  # Elsewhere each one is downloaded as a source archive, which avoids the
  # GitHub API limit that a classroom sharing one network soon reaches.
  install_course <- function(pkg, ref) {
    repo <- sub("@.*", "", ref)
    sha  <- sub(".*@", "", ref)
    tmp  <- tempfile(pkg)
    dir.create(tmp)
    tgz  <- file.path(tmp, paste0(pkg, ".tar.gz"))
    download.file(sprintf("https://github.com/%s/archive/%s.tar.gz", repo, sha),
                  tgz, mode = "wb", quiet = TRUE)
    untar(tgz, exdir = tmp)
    src  <- list.dirs(tmp, recursive = FALSE)[1]
    dcf  <- read.dcf(file.path(src, "DESCRIPTION"),
                     fields = c("Depends", "Imports", "LinkingTo"))
    deps <- unlist(strsplit(paste(dcf[!is.na(dcf)], collapse = ","), ","))
    deps <- trimws(sub("\\(.*", "", deps))
    base <- rownames(installed.packages(priority = "base"))
    deps <- setdiff(deps[nzchar(deps)], c("R", base))
    deps <- deps[!vapply(deps, requireNamespace, logical(1), quietly = TRUE)]
    if (length(deps))
      install.packages(deps, repos = getOption("repos"))
    install.packages(src, repos = NULL, type = "source")
  }

  if (windows) {
    install.packages(names(course), repos = repos)
  } else {
    message("Building course packages from GitHub (needs a compiler and GSL).")
    for (pkg in names(course))
      install_course(pkg, course[[pkg]])
  }

  # Leave an existing rfishbase in place. Install it only when it is missing.
  if (!requireNamespace("rfishbase", quietly = TRUE))
    install.packages("rfishbase", repos = repos)

  fishlife <- "3.1.0"
  if (!requireNamespace("FishLife", quietly = TRUE) ||
      packageVersion("FishLife") < fishlife) {
    install.packages(
      "https://github.com/James-Thorson-NOAA/FishLife/archive/54c42400ba3ab2694c7d5aa828b1d59695e6b5ed.tar.gz",
      repos = NULL,
      type = "source"
    )
  }

  # SPMpriors is GitHub-only and pure R. Notebook 10 loads it.
  if (!requireNamespace("SPMpriors", quietly = TRUE) ||
      packageVersion("SPMpriors") < "1.0.4") {
    install.packages(
      "https://github.com/Henning-Winker/SPMpriors/archive/1959f3a9666853d66434ba93552f87b8e9762463.tar.gz",
      repos = NULL,
      type = "source"
    )
  }

  # Stop with a clear message if anything the notebooks load is still missing.
  need <- c("tidyverse", "plyr", "knitr", "rmarkdown", "FLCore", "ggplotFL",
            "FLBRP", "FLasher", "FLife", "ss3om", "r4ss", "JABBA3",
            "rstan", "tmbstan", names(course), "FishLife",
            "GGally", "jsonlite", "SPMpriors", "shiny", "ggplot2", "dplyr")
  miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss))
    stop("These packages did not install: ", paste(miss, collapse = ", "))
  message("All course packages are installed.")
}
