# IWT course: install everything from the USB stick, no internet needed.
#
# Normally started by INSTALL.cmd on the stick, which first installs R itself
# (the one step that cannot be done from R). Or, with R 4.6 already installed:
#
#   Rscript scripts/install-offline.R [--dest=C:/IWT-Course] [--dry-run]
#                                     [--skip-packages]
#
# Steps (anything already done is skipped, so it is safe to re-run):
#   1. install Rtools45 and RStudio from <stick>/installers (one administrator
#      prompt for both)
#   2. copy the course folder to C:/IWT-Course
#   3. install the course R packages from the bundled offline repo
#
# --dry-run prints what would happen and changes nothing.

args <- commandArgs(trailingOnly = TRUE)
dry <- "--dry-run" %in% args
skip_pkgs <- "--skip-packages" %in% args
dest <- sub("^--dest=", "", grep("^--dest=", args, value = TRUE))
dest <- if (length(dest)) dest[[1]] else "C:/IWT-Course"
dest <- normalizePath(dest, winslash = "/", mustWork = FALSE)

if (.Platform$OS.type != "windows") stop("This installer is for Windows.")

here <- local({
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", a, value = TRUE))
  if (!length(f)) stop("Run this with Rscript.")
  dirname(dirname(normalizePath(f[[1]], winslash = "/")))   # .../IWT-Course
})
course <- here
stick <- dirname(course)
inst <- file.path(stick, "installers")

say <- function(...) cat(..., "\n", sep = "")
win <- function(p) gsub("/", "\\\\", p)

pf <- Sys.getenv("ProgramFiles", "C:/Program Files")
la <- Sys.getenv("LOCALAPPDATA")

rv <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")
if (rv != "4.6")
  say("WARNING: this is R ", rv, ", the course needs R 4.6. Install R 4.6 from ",
      inst, " first (INSTALL.cmd does this).")

find_installer <- function(pattern) {
  f <- list.files(inst, pattern = pattern, full.names = TRUE,
                  ignore.case = TRUE)
  f <- f[!grepl("aarch64", f, ignore.case = TRUE)]
  if (length(f)) sort(f, decreasing = TRUE)[[1]] else NA_character_
}
is_admin <- function()
  suppressWarnings(system2("net", "session", stdout = FALSE, stderr = FALSE)) == 0

# --- 1. Rtools and RStudio ---------------------------------------------------
have_rtools <- file.exists("C:/rtools45/usr/bin/make.exe")
have_rstudio <- any(file.exists(c(
  file.path(pf, "RStudio", "rstudio.exe"),
  file.path(pf, "RStudio", "bin", "rstudio.exe"),
  file.path(la, "Programs", "RStudio", "rstudio.exe"))))
f_rtools <- find_installer("^rtools45-.*\\.exe$")
f_rstudio <- find_installer("^RStudio-.*\\.exe$")

todo <- list()
if (!have_rtools) {
  if (is.na(f_rtools)) say("WARNING: no Rtools45 installer in ", inst,
                           " (only needed to build packages from source).")
  else todo$Rtools <- f_rtools
}
if (!have_rstudio) {
  if (is.na(f_rstudio)) say("WARNING: RStudio is missing and no installer is in ", inst)
  else todo$RStudio <- f_rstudio
}

if (length(todo)) {
  say("Installing: ", paste(names(todo), collapse = ", "),
      " (silent; this takes several minutes, and this window may look blank or",
      " frozen meanwhile. That is normal, please do not close it) ...")
  log <- tempfile("iwt-install-", fileext = ".log")
  bat <- tempfile("iwt-install-", fileext = ".cmd")
  lines <- "@echo off"
  if (!is.null(todo$Rtools))
    lines <- c(lines,
      sprintf("\"%s\" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART", win(todo$Rtools)),
      # (echo ...)>>file: a bare "0>>" would be read as a handle redirect
      sprintf("(echo Rtools=%%errorlevel%%)>>\"%s\"", win(log)))
  if (!is.null(todo$RStudio))
    lines <- c(lines,
      # silent first; if that fails, open the normal installer window
      sprintf("\"%s\" /S", win(todo$RStudio)),
      sprintf("if errorlevel 1 (echo RStudio silent install failed, opening the installer window... & \"%s\")", win(todo$RStudio)),
      sprintf("(echo RStudio=%%errorlevel%%)>>\"%s\"", win(log)))
  writeLines(lines, bat)
  if (dry) {
    say("  [dry run] would run, elevated:")
    writeLines(paste0("    ", lines))
  } else if (is_admin()) {
    system2("cmd", c("/c", shQuote(win(bat), type = "cmd")))
  } else {
    say("Administrator rights are needed for this step. Accept the prompt ...")
    ps_cmd <- sprintf(
      "Start-Process -FilePath '%s' -Verb RunAs -Wait", gsub("'", "''", win(bat)))
    system2("powershell", c("-NoProfile", "-ExecutionPolicy", "Bypass",
                            "-Command", shQuote(ps_cmd, type = "cmd")))
  }
  if (!dry) {
    res <- if (file.exists(log)) readLines(log, warn = FALSE) else character()
    for (nm in names(todo)) {
      r <- grep(paste0("^", nm, "="), res, value = TRUE)
      code <- if (length(r)) sub(".*=", "", r[[length(r)]]) else "unknown"
      say(nm, if (identical(code, "0")) ": installed." else
        paste0(": installer exit code ", code, "; check it is installed, ",
               "or run ", todo[[nm]], " by hand."))
    }
  }
} else {
  say("Rtools and RStudio are already installed.")
}

# --- 2. copy the course ------------------------------------------------------
say("Copying the course to ", win(dest), " (this is where you will find it afterwards) ...")
if (dry) {
  say("  [dry run] robocopy ", win(course), " ", win(dest), " /E /XO")
} else if (identical(normalizePath(course, winslash = "/"), dest)) {
  say("  The course is already at ", dest, ".")
} else {
  # /XO keeps files you changed in dest if they are newer than the stick's.
  st <- system2("robocopy", c(shQuote(win(course), type = "cmd"),
                              shQuote(win(dest), type = "cmd"),
                              "/E", "/XO", "/NFL", "/NDL", "/NJH", "/NJS", "/NP"),
                stdout = FALSE)
  if (st >= 8) stop("robocopy failed (exit code ", st, ").")
}

# --- 3. packages ---------------------------------------------------------------
if (skip_pkgs) {
  say("Skipping packages (--skip-packages).")
  quit(save = "no", status = 0)
}
rscript <- normalizePath(file.path(R.home("bin"), "Rscript.exe"), winslash = "/")
say("Installing the course packages with ", rscript, " ...")
if (dry) {
  say("  [dry run] Rscript: setwd('", dest, "'); source('scripts/pkgs.R')")
  quit(save = "no", status = 0)
}
# Make sure the personal library exists so the install is not interactive.
ul <- Sys.getenv("R_LIBS_USER")
if (nzchar(ul)) dir.create(ul, recursive = TRUE, showWarnings = FALSE)
code <- sprintf("setwd('%s'); source('scripts/pkgs.R')", dest)
st <- system2(rscript, c("-e", shQuote(code, type = "cmd")))
if (st != 0) stop("scripts/pkgs.R failed (exit code ", st, ").")

say("")
say("Done. The course files are in: ", win(dest))
say("Open ", win(dest), "\\IWT-Course.Rproj in RStudio, then knit the notebooks in Rmd/")
say("or run: source(\"scripts/knit-all.R\")")
