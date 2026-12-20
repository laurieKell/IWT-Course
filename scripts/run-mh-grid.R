# M by h grid of the SS3 model, for 07.6_mh-grid.Rmd.
#
# Each cell copies the base assessment, scales age-specific M, and fixes
# steepness. The cell is then fitted. Constant-catch forecasts start from
# that cell's ss3.par and run `ss3 -maxfn 0`. A fit or forecast that already
# has Report.sso and covar.sso is not run again.
#
# working directory: scripts
#   source("run-mh-grid.R")

suppressPackageStartupMessages(library(r4ss))

stockId <- "bsh-natl"
dataDir <- file.path("..", "data", stockId)
gridDir <- file.path(dataDir, "mh")

mMult <- c(0.8, 1, 1.2)
hVals <- NULL
catchFrac <- c(0, 0.5, 1, 1.25)
nCores <- max(1, parallel::detectCores() - 2)

base_h <- function(lines) {
  i <- grep("SR_BH_steep", lines)[1]
  nums <- as.numeric(strsplit(trimws(sub("#.*", "", lines[i])), "\\s+")[[1]])
  c(lo = nums[1], hi = nums[2], init = nums[3])
}

scale_m <- function(lines, mult) {
  i <- grep("natM_type", lines)[1]
  idx <- which(seq_along(lines) > i & grepl("^\\s*[0-9.]", lines))[1:2]
  if (anyNA(idx))
    stop("Could not find the two age-specific M rows in control.ss")
  for (j in idx) {
    v <- as.numeric(strsplit(trimws(lines[j]), "\\s+")[[1]])
    lines[j] <- paste(signif(v * mult, 7), collapse = " ")
  }
  lines
}

set_h <- function(lines, h) {
  i <- grep("SR_BH_steep", lines)[1]
  parts <- strsplit(lines[i], "#", fixed = TRUE)[[1]]
  nums <- as.numeric(strsplit(trimws(parts[1]), "\\s+")[[1]])
  nums[3] <- h
  lines[i] <- paste(paste(nums, collapse = " "), "# SR_BH_steep")
  lines
}

cell_dir <- function(m, h) {
  file.path(gridDir, sprintf("M%s_h%s", format(m, trim = TRUE), format(h, trim = TRUE)))
}

fit_done <- function(dir) {
  file.exists(file.path(dir, "Report.sso")) &&
    file.exists(file.path(dir, "covar.sso"))
}

copy_base <- function(dest) {
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  for (f in c("data.ss", "starter.ss", "forecast.ss", "ss3.exe"))
    file.copy(file.path(dataDir, f), file.path(dest, f), overwrite = TRUE)
}

run_one <- function(job) {
  dir <- normalizePath(job$dir, winslash = "/", mustWork = TRUE)
  owd <- setwd(dir)
  on.exit(setwd(owd), add = TRUE)
  system2(file.path(dir, "ss3.exe"), job$args, stdout = "run.log", stderr = "run.log")
  file.exists("Report.sso") && file.exists("covar.sso")
}

run_jobs <- function(jobs) {
  if (!length(jobs))
    return(invisible(NULL))
  n <- min(nCores, length(jobs))
  message("running ", length(jobs), " SS3 jobs on ", n, " workers")
  cl <- parallel::makeCluster(n)
  on.exit(parallel::stopCluster(cl), add = TRUE)
  parallel::clusterExport(cl, "run_one", envir = .GlobalEnv)
  ok <- parallel::parLapply(cl, jobs, run_one)
  print(setNames(unlist(ok), vapply(jobs, function(x) basename(x$dir), character(1))))
  invisible(ok)
}

fleet_share <- function(rep, years) {
  cf <- rep$catch[rep$catch$Yr %in% years, , drop = FALSE]
  w <- tapply(cf$dead_bio, cf$Fleet, sum)
  w / sum(w)
}

write_catch_forecast <- function(src, dest, catch_t, share) {
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  for (f in c("data.ss", "control.ss", "ss3.par", "ss3.exe", "forecast.ss"))
    file.copy(file.path(src, f), file.path(dest, f), overwrite = TRUE)

  s <- readLines(file.path(src, "starter.ss"), warn = FALSE)
  i <- grep("use ss.par", s, fixed = TRUE)[1]
  s[i] <- sub("^\\s*[01]", "1", s[i])
  writeLines(s, file.path(dest, "starter.ss"))

  fc <- SS_readforecast(file.path(src, "forecast.ss"), readAll = TRUE, verbose = FALSE)
  rep <- SS_output(src, verbose = FALSE, printstats = FALSE)
  yrs <- rep$endyr + seq_len(fc$Nforecastyrs)
  fleets <- as.integer(names(share))
  fc$ForeCatch <- data.frame(
    year = rep(yrs, each = length(fleets)),
    seas = 1,
    fleet = rep(fleets, times = length(yrs)),
    catch_or_F = as.numeric(catch_t) * share[as.character(rep(fleets, times = length(yrs)))],
    basis = 2)
  fc$FirstYear_for_caps_and_allocations <- max(yrs) + 1
  SS_writeforecast(fc, dest, overwrite = TRUE, verbose = FALSE)
  dest
}

ctl0 <- readLines(file.path(dataDir, "control.ss"), warn = FALSE)
hb <- base_h(ctl0)
if (is.null(hVals)) {
  hVals <- as.numeric(hb["init"]) + c(-0.10, 0, 0.10)
  hVals <- pmin(hb["hi"] - 0.01, pmax(hb["lo"] + 0.01, hVals))
  hVals <- sort(unique(round(hVals, 3)))
}

scen <- expand.grid(M = mMult, h = hVals, KEEP.OUT.ATTRS = FALSE)
scen$dir <- mapply(cell_dir, scen$M, scen$h)
scen$id <- basename(scen$dir)

need_run <- !all(vapply(scen$dir, fit_done, logical(1)))
if (need_run) {
  for (f in c("ss3.exe", "ss3.par")) {
    if (!file.exists(file.path(dataDir, f)))
      stop(f, " not found in ", dataDir,
           ". Put it there to run the missing grid fits.")
  }
}

for (i in seq_len(nrow(scen))) {
  if (!fit_done(scen$dir[i])) {
    copy_base(scen$dir[i])
    writeLines(set_h(scale_m(ctl0, scen$M[i]), scen$h[i]),
               file.path(scen$dir[i], "control.ss"))
  }
}

fitJobs <- lapply(scen$dir[!vapply(scen$dir, fit_done, logical(1))], function(d)
  list(dir = d, args = character()))
if (length(fitJobs)) run_jobs(fitJobs) else message("All grid fits already run.")

if (!all(vapply(scen$dir, fit_done, logical(1))))
  stop("Some grid fits did not write Report.sso and covar.sso.")

baseRep <- SS_output(dataDir, verbose = FALSE, printstats = FALSE)
shareYears <- (baseRep$endyr - 2):baseRep$endyr
fcJobs <- list()
for (i in seq_len(nrow(scen))) {
  src <- scen$dir[i]
  rep <- SS_output(src, verbose = FALSE, printstats = FALSE)
  msy <- rep$derived_quants$Value[rep$derived_quants$Label == "Dead_Catch_MSY"]
  share <- fleet_share(rep, shareYears)
  for (fr in catchFrac) {
    catch_t <- round(fr * msy)
    dest <- file.path(src, "fwd", sprintf("C%05d", catch_t))
    if (fit_done(dest)) {
      message("skip forecast ", scen$id[i], " catch ", catch_t)
    } else {
      message("setup forecast ", scen$id[i], " catch ", catch_t)
      write_catch_forecast(src, dest, catch_t, share)
      fcJobs[[length(fcJobs) + 1L]] <- list(dir = dest, args = c("-maxfn", "0"))
    }
  }
}
if (length(fcJobs)) run_jobs(fcJobs) else message("All grid forecasts already run.")
