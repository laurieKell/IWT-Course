# Build the USB bundle for PCs with no internet (Windows, R 4.6).
#
# Run it on any Windows PC that HAS internet and R 4.6 (RStudio and Rtools are
# fine, nothing else is needed; git is optional):
#
#   Rscript scripts/make-offline-bundle.R [out_dir] [--release-zip] [--no-git]
#                                         [--no-installers] [--no-rstudio]
#                                         [--stick=D: | --no-stick] [--eject]
#
# or, in RStudio with IWT-Course.Rproj open:  source("scripts/make-offline-bundle.R")
# or double-click scripts/make-bundle.cmd (it runs this script from the project root).
#
# Without --stick or --no-stick it lists the removable drives and ASKS which one
# to copy to, before the build starts (drive letters differ from PC to PC).
# Type s to skip the copy; r looks again after you plug the stick in.
#
# --stick=D:   copy the bundle to D:\IWT-USB after the build (adds and updates
#              files, deletes nothing), flush the stick, check every file size
# --no-stick   do not ask and do not copy (for unattended runs)
# --eject      with a stick: eject it afterwards
#
# If the course packages are not installed yet, the script first runs
# scripts/pkgs.R (needs internet, a few minutes). On a PC where the course
# already works it needs no internet at all.
#
# Default out_dir is IWT-USB next to the project folder. It receives:
#
#   IWT-USB/
#     START-HERE.txt
#     INSTALL.cmd                double-click on the offline PC: installs R,
#                                Rtools, RStudio, copies the course, installs
#                                the packages (scripts/install-offline.R)
#     installers/                R 4.6.2, Rtools45, RStudio, downloaded here
#                                (about 950 MB; needs internet when building;
#                                files already downloaded are reused)
#     IWT-Course/                the course files
#       offline/                 package repo that scripts/pkgs.R installs from
#         bin/windows/contrib/4.6/*.zip + PACKAGES + MANIFEST.csv
#
# Copy the whole IWT-USB folder contents to the stick (--no-installers keeps
# the bundle small, for PCs that already have R, Rtools and RStudio: then
# copy only IWT-Course). Packages are zipped from the library
# installed on this PC, so they are the versions that were installed here.
#
# Course files: with git, the tracked files as they are now (committed plus
# local edits; untracked files are listed and left out). Without git, or with
# --no-git, the project folder is copied minus generated and ignored files.
# --release-zip also writes iwt-offline-win-r4.6.zip (the offline/ folder only)
# for the GitHub release page.

if (.Platform$OS.type != "windows")
  stop("The offline bundle holds Windows binaries; build it on Windows.")
rv <- paste(R.version$major, sub("\\..*", "", R.version$minor), sep = ".")
if (rv != "4.6")
  stop("Build with R 4.6 (this is R ", rv, ").")

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("Rmd")) return(normalizePath(".", winslash = "/"))
  if (dir.exists("../Rmd")) return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder.")
})

args <- commandArgs(trailingOnly = TRUE)
release_zip <- "--release-zip" %in% args
no_git <- "--no-git" %in% args
no_installers <- "--no-installers" %in% args
no_rstudio <- "--no-rstudio" %in% args
eject <- "--eject" %in% args
no_stick <- "--no-stick" %in% args
stick <- sub("^--stick=", "", grep("^--stick=", args, value = TRUE))
stick <- if (length(stick)) stick[[1]] else ""
args <- args[!grepl("^--", args)]          # what is left is the out_dir

# Small PowerShell one-liners are used only for what R cannot do: drive types,
# flushing the volume cache, ejecting.
ps <- function(cmd)
  suppressWarnings(system2(
    "powershell", c("-NoProfile", "-ExecutionPolicy", "Bypass", "-Command",
                    shQuote(cmd, type = "cmd")), stdout = TRUE, stderr = TRUE))
win <- function(p) gsub("/", "\\\\", p)

# --- 0. which stick? Asked first, so the build can then run unattended. -------
# The drive letter differs from PC to PC, so unless --stick=X: or --no-stick is
# given, list the removable drives and ask. Only "s" skips the copy, so a stray
# Enter cannot silently turn it off.
if (!nzchar(stick) && !no_stick) {
  # One stdin connection for all questions: a fresh file("stdin") per question
  # loses buffered input, and the second question got an empty answer.
  con <- if (interactive()) NULL else file("stdin", open = "r")
  repeat {
    vols <- ps(paste0(
      "Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Removable' } | ",
      "ForEach-Object { '{0}:  {1}  {2:N1} GB free' -f $_.DriveLetter, ",
      "$_.FileSystemLabel, ($_.SizeRemaining/1GB) }"))
    if (length(vols)) {
      cat("\nRemovable drives:\n", paste0("  ", vols, collapse = "\n"), "\n", sep = "")
      msg <- "Copy the bundle to which drive? (letter, r = look again, s = skip the copy): "
    } else {
      cat("\nNo removable drive found.\n")
      msg <- "Plug the stick in, then type r (look again) or s (skip the copy): "
    }
    repeat {                                  # a stray Enter just asks again
      cat(msg)
      ans <- trimws(if (interactive()) readline() else readLines(con, n = 1))
      if (!length(ans)) { ans <- "s"; cat("\n") }  # no console attached: skip
      if (nzchar(ans)) break
    }
    if (tolower(ans) == "r") next
    stick <- if (tolower(ans) == "s") "" else ans
    break
  }
  if (!is.null(con)) close(con)
}
if (nzchar(stick)) {                          # fail now, not after a 20 minute build
  letter <- toupper(sub("[:\\\\/]+$", "", trimws(stick)))
  if (!grepl("^[A-Z]$", letter)) stop("Give a single drive letter, e.g. --stick=D:")
  if (!dir.exists(paste0(letter, ":/"))) stop("Drive ", letter, ": was not found.")
  type <- trimws(ps(sprintf("(Get-Volume -DriveLetter %s).DriveType", letter)))
  if (!identical(type[length(type)], "Removable"))
    stop("Drive ", letter, ": is not a removable drive; refusing to copy there.")
  stick <- letter
  cat("\nThe bundle will be copied to ", letter, ":\\IWT-USB when the build is done.\n", sep = "")
}
out <- if (length(args)) normalizePath(args[[1]], winslash = "/", mustWork = FALSE) else
  file.path(dirname(root), "IWT-USB")

# Same list as the offline branch of scripts/pkgs.R, plus FishLife and SPMpriors.
roots <- c(
  "tidyverse", "plyr", "scales", "knitr", "rmarkdown",
  "MASS", "patchwork", "shiny",
  "mvtnorm", "shape", "sem", "ape", "reshape2", "rprojroot",
  "FLCore", "ggplotFL", "FLBRP", "FLasher", "FLife", "ss3om",
  "r4ss", "JABBA3", "rstan", "tmbstan",
  "diags", "sstruth", "ss3diags2", "FLicc", "icesdata", "FLRebuild",
  "kobe", "rfishbase", "FishLife", "GGally", "jsonlite", "SPMpriors")

# --- 1. what to bundle -------------------------------------------------------
ip <- installed.packages()
miss <- setdiff(roots, rownames(ip))
if (length(miss)) {
  message("Not installed here: ", paste(miss, collapse = ", "),
          "\nRunning scripts/pkgs.R first (needs internet).")
  source(file.path(root, "scripts", "pkgs.R"), local = new.env())
  ip <- installed.packages()
  miss <- setdiff(roots, rownames(ip))
  if (length(miss))
    stop("Still not installed after scripts/pkgs.R: ",
         paste(miss, collapse = ", "))
}
if (!requireNamespace("zip", quietly = TRUE)) {
  message("Installing the zip package (needs internet).")
  repos <- getOption("repos")
  if (is.null(repos) || !"CRAN" %in% names(repos) ||
      identical(unname(repos[["CRAN"]]), "@CRAN@"))
    repos <- c(CRAN = "https://cloud.r-project.org")
  install.packages("zip", repos = repos, type = "binary")
  if (!requireNamespace("zip", quietly = TRUE))
    stop("Could not install the zip package.")
  ip <- installed.packages()
}
base <- rownames(ip)[ip[, "Priority"] %in% "base"]
deps <- tools::package_dependencies(
  roots, db = ip, which = c("Depends", "Imports", "LinkingTo"), recursive = TRUE)
pkgs <- sort(setdiff(unique(c(roots, unlist(deps))), base))
gone <- setdiff(pkgs, rownames(ip))
if (length(gone))
  stop("Dependencies not installed: ", paste(gone, collapse = ", "))
message(length(pkgs), " packages to bundle (base R excluded).")

# --- 2. course files ---------------------------------------------------------
course <- file.path(out, "IWT-Course")
if (dir.exists(course)) unlink(course, recursive = TRUE)
dir.create(course, recursive = TRUE)

have_git <- !no_git && nzchar(Sys.which("git")) &&
  file.exists(file.path(root, ".git"))

if (have_git) {
  # Tracked files as they are now (committed plus local edits), without
  # touching the repo: `git stash create` makes a snapshot commit and leaves
  # the tree alone. Untracked and ignored files are not exported.
  snap <- system2("git", c("-C", shQuote(root), "stash", "create"),
                  stdout = TRUE)
  ref <- if (length(snap) && nzchar(snap[[1]])) snap[[1]] else "HEAD"
  untracked <- system2(
    "git", c("-C", shQuote(root), "ls-files", "--others", "--exclude-standard"),
    stdout = TRUE)
  if (length(untracked))
    warning("Untracked files are NOT in the bundle (git add them first):\n",
            paste(untracked, collapse = "\n"), call. = FALSE, immediate. = TRUE)
  tmp_zip <- tempfile(fileext = ".zip")
  st <- system2("git", c("-C", shQuote(root), "archive", "--format=zip",
                         "-o", shQuote(tmp_zip), ref))
  if (st != 0) stop("git archive failed")
  utils::unzip(tmp_zip, exdir = course)
  unlink(tmp_zip)
} else {
  # No git: copy the project folder minus generated and ignored files. These
  # rules mirror .gitignore, so a fresh GitHub ZIP is copied whole.
  files <- list.files(root, recursive = TRUE, all.files = TRUE,
                      include.dirs = FALSE, no.. = TRUE)
  drop <- c(
    "^\\.git/", "^\\.Rproj\\.user/", "^offline/", "^om/",
    "^Rmd/knit-check/", "(^|/)cache/", "^Rmd/.*_files/", "^Rmd/[^/]*\\.html$",
    "^renv/(library|local|cellar|lock|python|sandbox|staging)/",
    "(^|/)\\.Rhistory$", "(^|/)\\.RData$", "^Rplots\\.pdf$",
    "(^|/)(Thumbs\\.db|Desktop\\.ini|\\.DS_Store)$", "~$", "\\.py$",
    "^scripts/(oms-ss\\.R|_debug_asem_args\\.R|03.0_bsh-prior \\[conflicted\\]\\.R|prototypes\\.R)$",
    "^run-all-log/", "^scratch_.*\\.R$", "^methods/_hess", "^backup/",
    "^data/bsh-iotc/fwd/",
    "^sessions/.+\\.html$")
  for (d in drop) files <- files[!grepl(d, files)]
  kobeHtml <- "sessions/assets/kobe-colors.html"
  if (file.exists(file.path(root, kobeHtml)) && !kobeHtml %in% files)
    files <- c(files, kobeHtml)
  # data/ keeps SS3 inputs, Report.sso/covar.sso, the FLicc cache, NATL
  # forecast/grid folders, JABBA csvs, and the Indonesia tables.
  in_data <- startsWith(files, "data/")
  keep_data <- grepl(paste0(
    "^data/[^/]+/(control\\.ss|data\\.ss|BSH_IO_DAT\\.SS|BSH_IO_CTL\\.SS|",
    "forecast\\.ss|starter\\.ss|Report\\.sso|covar\\.sso|flicc_inputs\\.rds|jabba_inputs\\.rds)$|",
    "^data/bsh-natl/(fwd|mh)/.+/((control|data|forecast|starter)\\.ss|",
    "Report\\.sso|covar\\.sso)$|",
    "^data/bsh-natl/jabba/[^/]+\\.csv$|",
    "^data/lhs\\.RData$|",
    "^data/indonesia/(elasmo|elasmo_data)\\.csv$"), files)
  files <- files[!in_data | keep_data]
  dirs <- unique(dirname(files))
  for (d in dirs) dir.create(file.path(course, d), recursive = TRUE,
                             showWarnings = FALSE)
  ok <- file.copy(file.path(root, files), file.path(course, files))
  if (!all(ok))
    stop("Could not copy: ", paste(head(files[!ok], 5), collapse = ", "))
}
# SS3 itself and the estimated parameters are not in git. run-iotc-fwd.R needs
# them on the laptop, because the Indian Ocean forecasts are not in git either.
for (s in c("bsh-iotc", "bsh-natl")) {
  ss <- file.path("data", s, c("ss3.exe", "ss3.par"))
  lost <- ss[!file.exists(file.path(root, ss))]
  if (length(lost))
    warning("Not in the bundle, so SS3 cannot run for ", s, ": ",
            paste(lost, collapse = ", "), call. = FALSE, immediate. = TRUE)
  ss <- setdiff(ss, lost)
  file.copy(file.path(root, ss), file.path(course, ss), overwrite = TRUE)
}
# The laptop installer must be in the bundle even if it is still untracked.
invisible(file.copy(
  file.path(root, "scripts", "install-offline.R"),
  file.path(course, "scripts"), overwrite = TRUE))
message("Course files exported to ", course,
        if (have_git) " (git)" else " (folder copy, no git)")

# --- 3. package repository ---------------------------------------------------
contrib <- file.path(course, "offline", "bin", "windows", "contrib", "4.6")
dir.create(contrib, recursive = TRUE)
manifest <- data.frame(package = pkgs, version = ip[pkgs, "Version"],
                       built = sub(";.*", "", ip[pkgs, "Built"]),
                       stringsAsFactors = FALSE)

# R rewrites DESCRIPTION and Meta/package.rds when it installs a binary, so the
# MD5 file of an installed package no longer matches, and installing from the
# zip would warn "wrong MD5 checksums". Each zip therefore gets a fresh MD5
# file computed from the files as they are in the zip. The installed library on
# this PC is not touched. Packages without an MD5 file (base R recommended
# ones) are zipped as they are.
tmp_md5 <- tempfile("md5_")
for (i in seq_along(pkgs)) {
  p <- pkgs[[i]]
  lib <- ip[p, "LibPath"]
  zf <- file.path(contrib, sprintf("%s_%s.zip", p, ip[p, "Version"]))
  pdir <- file.path(lib, p)
  if (file.exists(file.path(pdir, "MD5"))) {
    rel <- list.files(pdir, recursive = TRUE, all.files = TRUE, no.. = TRUE)
    rel <- sort(setdiff(rel, "MD5"))
    sums <- tools::md5sum(file.path(pdir, rel))
    unlink(tmp_md5, recursive = TRUE)
    dir.create(file.path(tmp_md5, p), recursive = TRUE)
    writeLines(sprintf("%s *%s", unname(sums), rel),
               file.path(tmp_md5, p, "MD5"))
    # mode = "mirror" keeps the <pkg>/ prefix (zipr's default flattens files)
    zip::zipr(zf, files = file.path(p, rel), root = lib, mode = "mirror")
    zip::zipr_append(zf, files = file.path(p, "MD5"), root = tmp_md5,
                     mode = "mirror")
  } else {
    zip::zipr(zipfile = zf, files = p, root = lib)
  }
  if (i %% 20 == 0 || i == length(pkgs))
    message(sprintf("  zipped %d/%d", i, length(pkgs)))
}
unlink(tmp_md5, recursive = TRUE)
tools::write_PACKAGES(contrib, type = "win.binary", verbose = FALSE)
listed <- read.dcf(file.path(contrib, "PACKAGES"), fields = "Package")[, 1]
if (!setequal(listed, pkgs))
  stop("PACKAGES lists ", length(listed), " of ", length(pkgs),
       " packages; not listed: ", paste(setdiff(pkgs, listed), collapse = ", "))
utils::write.csv(manifest, file.path(course, "offline", "MANIFEST.csv"),
                 row.names = FALSE)

# FishLife is bundled as a binary like the rest, so no source archive and no
# internet are needed. scripts/pkgs.R also accepts the older
# offline/src/contrib/FishLife_3.1.0.tar.gz if it is present.

# --- 4. installers: R, Rtools, RStudio ---------------------------------------
# Downloaded once into <out>/installers (reused on later runs). Rtools45 is the
# toolchain for R 4.5 and later, so it is the right one for R 4.6.
inst_dir <- file.path(out, "installers")
inst_files <- character()
if (!no_installers) {
  dir.create(inst_dir, showWarnings = FALSE)
  options(timeout = 7200)

  head_info <- function(url) {   # follows redirects by hand: size + file name
    for (i in 1:6) {
      h <- curlGetHeaders(url, redirect = FALSE)
      code <- attr(h, "status")
      loc <- grep("^location:", h, ignore.case = TRUE, value = TRUE)
      if (code %in% 301:308 && length(loc))
        url <- trimws(sub("^location:", "", loc[[length(loc)]], ignore.case = TRUE))
      else break
    }
    len <- grep("^content-length:", h, ignore.case = TRUE, value = TRUE)
    list(url = url, size = if (length(len)) as.numeric(sub("\\D*(\\d+).*", "\\1", len[[1]])) else NA_real_,
         name = utils::URLdecode(basename(sub("\\?.*", "", url))))
  }
  fetch <- function(label, url, name = NULL) {
    hi <- head_info(url)
    dest <- file.path(inst_dir, if (is.null(name)) hi$name else name)
    if (file.exists(dest) && !is.na(hi$size) && file.size(dest) == hi$size) {
      message(label, ": already downloaded (", basename(dest), ")")
    } else {
      message(label, ": downloading ", basename(dest), " (",
              round(hi$size / 1e6), " MB) ...")
      tmp <- paste0(dest, ".part")
      utils::download.file(hi$url, tmp, mode = "wb", quiet = TRUE,
                           method = "libcurl")
      if (!is.na(hi$size) && file.size(tmp) != hi$size) {
        unlink(tmp)
        stop(label, ": download is incomplete, run again.")
      }
      file.rename(tmp, dest)
    }
    dest
  }
  r_ver <- "4.6.2"
  inst_files <- c(
    fetch("R", sprintf("https://cloud.r-project.org/bin/windows/base/R-%s-win.exe", r_ver)),
    fetch("Rtools45", "https://cloud.r-project.org/bin/windows/Rtools/rtools45/files/rtools45-6768-6492.exe"))
  if (!no_rstudio)
    inst_files <- c(inst_files, fetch(
      "RStudio", "https://rstudio.org/download/latest/stable/desktop/windows/RStudio-latest.exe"))
  sums <- tools::sha256sum(inst_files)
  writeLines(sprintf("%s  %s", sums, basename(inst_files)),
             file.path(inst_dir, "SHA256.txt"))
  # remove installers from earlier runs that are no longer wanted
  stale <- setdiff(list.files(inst_dir, pattern = "\\.(exe|part)$", full.names = TRUE),
                   inst_files)
  if (length(stale)) {
    message("Removing old installers: ", paste(basename(stale), collapse = ", "))
    unlink(stale)
  }
}

# --- 5. launcher, instructions and optional release zip ----------------------
if (!no_installers) {
  # The only non-R step: R itself must be installed before an R script can run.
  # Everything else (Rtools, RStudio, copying, packages) is scripts/install-offline.R.
  # Labels instead of ( ) blocks, so paths such as "Program Files (x86)" are safe.
  writeLines(c(
    "@echo off",
    "rem Installs R, Rtools, RStudio, the course and its packages. No internet needed.",
    "setlocal",
    "set \"HERE=%~dp0\"",
    "echo ==============================================================",
    "echo  IWT course installer",
    "echo  This takes 10 to 25 minutes. For long stretches this window",
    "echo  looks blank or frozen while installers run silently in the",
    "echo  background. That is normal: do not close it. An RStudio",
    "echo  installer window may pop up near the end; click through it.",
    "echo  The installer ends with the word Done.",
    "echo ==============================================================",
    "echo.",
    "set \"DESTARG=\"",
    "echo %* | find \"--dest=\" >nul && goto skipprompt",
    "echo Where should the course files be installed?",
    "echo Press Enter for C:\\IWT-Course, or type another folder (e.g. D:\\IWT-Course).",
    "set \"DEST=\"",
    "set /p \"DEST=Folder: \"",
    "if not defined DEST goto skipprompt",
    "set \"DEST=%DEST:\"=%\"",
    "if \"%DEST:~-1%\"==\"\\\" set \"DEST=%DEST:~0,-1%\"",
    "set \"DESTARG=--dest=%DEST%\"",
    ":skipprompt",
    "echo.",
    "set \"RS=\"",
    "for /d %%D in (\"%ProgramFiles%\\R\\R-4.6.*\") do call :check \"%%D\"",
    "if defined RS goto run",
    "set \"RINST=\"",
    "for %%F in (\"%HERE%installers\\R-4.6.*-win.exe\") do set \"RINST=%%F\"",
    "if not defined RINST goto noinstaller",
    "echo Installing R. Accept the administrator prompt; this takes a minute or two ...",
    "powershell -NoProfile -ExecutionPolicy Bypass -Command \"Start-Process -FilePath $env:RINST -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -Verb RunAs -Wait\"",
    "for /d %%D in (\"%ProgramFiles%\\R\\R-4.6.*\") do call :check \"%%D\"",
    "if not defined RS goto rfailed",
    ":run",
    "if defined DESTARG goto rundest",
    "\"%RS%\" \"%HERE%IWT-Course\\scripts\\install-offline.R\" %*",
    "goto end",
    ":rundest",
    "\"%RS%\" \"%HERE%IWT-Course\\scripts\\install-offline.R\" %* \"%DESTARG%\"",
    "goto end",
    ":noinstaller",
    "echo R 4.6 is not installed and no R installer was found in the installers folder.",
    "goto end",
    ":rfailed",
    "echo R did not install. Run the installer by hand: %RINST%",
    "goto end",
    ":check",
    "echo %~nx1| findstr /r /c:\"^R-4\\.6\\.[0-9][0-9]*$\" >nul || goto :eof",
    "if exist \"%~1\\bin\\Rscript.exe\" set \"RS=%~1\\bin\\Rscript.exe\"",
    "goto :eof",
    ":end",
    "echo.",
    "pause"), file.path(out, "INSTALL.cmd"))   # text mode: CRLF on Windows
  unlink(file.path(out, "INSTALL-powershell.cmd"))   # left by older builds
}
steps <- if (no_installers) c(
  "On the offline PC (R 4.6, Rtools and RStudio must already be installed):",
  "1. Copy the IWT-Course folder from this stick to the PC, e.g. C:\\IWT-Course",
  "2. Open IWT-Course.Rproj in RStudio.",
  "3. In the console run:  source(\"scripts/pkgs.R\")",
  "   It must end with: All course packages are installed (offline).",
  "4. In the console run:  source(\"scripts/run-all.R\")") else c(
  "On the offline Windows PC:",
  "1. Double-click INSTALL.cmd on this stick and accept the administrator prompt.",
  "   It first asks where to put the course files: press Enter for",
  "   C:\\IWT-Course, or type another folder. It then installs R 4.6.2,",
  "   Rtools45 and RStudio from the installers folder (steps already done are",
  "   skipped), copies IWT-Course to that folder and installs the course",
  "   packages. It ends with: Done.",
  "   NOTE: it takes 10 to 25 minutes and the black window often looks blank",
  "   or frozen while installers run silently. This is normal. Do not close it.",
  "   An RStudio installer window may pop up near the end; click through it.",
  "2. Open IWT-Course.Rproj from the folder you chose (default",
  "   C:\\IWT-Course, i.e. look on the C: drive) in RStudio.",
  "3. In the console run:  source(\"scripts/run-all.R\")",
  "   It creates the data sets, then renders the notebooks, examples, own-stock assessment and slides.",
  "",
  "If INSTALL.cmd does not work, do it by hand: run the installers in the",
  "installers folder, copy IWT-Course to C:\\IWT-Course, open the .Rproj and run",
  "source(\"scripts/pkgs.R\").")
writeLines(c(
  "IWT course: offline install (Windows, R 4.6)",
  "",
  steps,
  "",
  "Full guide: IWT-Course/sessions/notes/offline-bundle.md",
  sprintf("Built %s with R %s; %d packages.", format(Sys.Date()),
          paste(R.version$major, R.version$minor, sep = "."), length(pkgs))),
  file.path(out, "START-HERE.txt"))

if (release_zip) {
  rz <- file.path(out, "iwt-offline-win-r4.6.zip")
  if (file.exists(rz)) unlink(rz)
  zip::zipr(rz, files = "offline", root = course)
  message("Release zip: ", rz, " (", round(file.size(rz) / 1e6), " MB)")
}

sz <- sum(file.info(list.files(file.path(course, "offline"), recursive = TRUE,
                               full.names = TRUE))$size)
message("\nDone. offline/ is ", round(sz / 1e6), " MB.")

# --- 6. copy to a USB stick (optional) ---------------------------------------
if (nzchar(stick)) {
  letter <- toupper(sub("[:\\\\/]+$", "", trimws(stick)))
  if (!grepl("^[A-Z]$", letter)) stop("Give a single drive letter, e.g. --stick=D:")
  drive <- paste0(letter, ":/")
  if (!dir.exists(drive)) stop("Drive ", letter, ": was not found.")
  type <- trimws(ps(sprintf("(Get-Volume -DriveLetter %s).DriveType", letter)))
  if (!identical(type[length(type)], "Removable"))
    stop("Drive ", letter, ": is not a removable drive; refusing to copy there.")
  dest <- paste0(letter, ":/IWT-USB")
  message("\nCopying to ", dest, " (adds and updates files, deletes nothing) ...")
  st <- system2("robocopy", c(shQuote(win(out), type = "cmd"),
                              shQuote(win(dest), type = "cmd"),
                              "/E", "/NFL", "/NDL", "/NJH", "/NJS", "/NP",
                              "/R:2", "/W:2"), stdout = FALSE)
  if (st >= 8) stop("robocopy failed (exit code ", st, ").")
  message("Flushing the write cache ...")
  ps(sprintf("Write-VolumeCache -DriveLetter %s", letter))

  list_sizes <- function(d) {
    f <- list.files(d, recursive = TRUE, all.files = TRUE, no.. = TRUE)
    setNames(file.info(file.path(d, f))$size, f)
  }
  src <- list_sizes(out)
  src <- src[basename(names(src)) != "iwt-offline-win-r4.6.zip"]
  dst <- list_sizes(dest)
  bad <- names(src)[is.na(dst[names(src)]) | dst[names(src)] != src]
  if (length(bad))
    stop(length(bad), " file(s) on the stick do not match, for example: ",
         paste(head(bad, 3), collapse = ", "),
         ". Run again; if it repeats, the stick may be faulty.")
  message("Copy verified: all ", length(src), " files are on the stick with the right size.")

  if (eject) {
    message("Ejecting ", letter, ": ...")
    ps(sprintf(paste0("(New-Object -ComObject Shell.Application).Namespace(17)",
                      ".ParseName('%s:').InvokeVerb('Eject')"), letter))
    message("Wait for Windows to say it is safe to remove, then unplug the stick.")
  } else {
    message("Eject the stick with 'Safely Remove Hardware' before unplugging it.")
  }
} else if (no_installers) {
  message("Copy to the USB stick: ", course)
} else {
  message("Copy the contents of ", out, " to the USB stick",
          " (INSTALL.cmd, START-HERE.txt, installers/, IWT-Course/).")
}
