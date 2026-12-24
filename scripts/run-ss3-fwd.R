# Constant-catch forecasts of the SS3 model, for 07.3_kobe-bsh-pooled.Rmd.
#
# SS3 is not re-fitted: each scenario starts from ss3.par (use_par = 1) and runs
# `ss3 -maxfn 0`, which only writes the report and the covariance (about 4 min).
# The scenarios run in parallel, one folder per catch under data/<stock>/fwd/.
#
# working directory: scripts
#   source("run-ss3-fwd.R")

suppressPackageStartupMessages(library(r4ss))

stockId="bsh-natl"
ss3Dir=file.path("..", "data", stockId)
fwdDir=file.path(ss3Dir, "fwd")

# total catch (t) from the first forecast year to the last, split over fleets
# as in the last three assessment years
catches=c(0, 10, 20, 25, 30, 35, 40, 50) * 1000
nCores=min(length(catches), max(1, parallel::detectCores() - 2))
share=2019:2021

folder<-function(x) file.path(fwdDir, sprintf("C%05d", x))

setup<-function(x) {
  d=folder(x)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (f in c("control.ss", "data.ss", "ss3.par", "ss3.exe"))
    file.copy(file.path(ss3Dir, f), d, overwrite = TRUE)

  # start from the estimated parameters
  s=readLines(file.path(ss3Dir, "starter.ss"))
  i=grep("0=use init values in control file; 1=use ss.par", s, fixed = TRUE)
  s[i]=sub("^\\s*0", "1", s[i])
  writeLines(s, file.path(d, "starter.ss"))

  fc=SS_readforecast(
    file.path(ss3Dir, "forecast.ss"), readAll = TRUE, verbose = FALSE)
  yrs=out$endyr + seq_len(fc$Nforecastyrs)
  g=expand.grid(fleet = fleets, year = yrs)
  fc$ForeCatch=data.frame(
    year = g$year, seas = 1, fleet = g$fleet,
    catch_or_F = x * w[as.character(g$fleet)], basis = 2)
  fc$FirstYear_for_caps_and_allocations=max(yrs) + 1
  SS_writeforecast(fc, d, overwrite = TRUE, verbose = FALSE)
  d
}

run<-function(d) {
  d=normalizePath(d)
  owd=setwd(d)
  on.exit(setwd(owd))
  system2(file.path(d, "ss3.exe"), c("-maxfn", "0"), stdout = "run.log", stderr = "run.log")
  file.exists("covar.sso") && file.exists("Report.sso")
}

todo=Filter(function(x) !file.exists(file.path(folder(x), "covar.sso")), catches)
if (length(todo)) {
  # Completed forecasts are in the repo. A missing one needs the SS3
  # executable and the estimated parameters, which are not committed.
  for (f in c("ss3.exe", "ss3.par")) {
    if (!file.exists(file.path(ss3Dir, f)))
      stop(f, " not found in ", ss3Dir,
           ". Put it there to run the missing forecasts.")
  }
  outFile=file.path(ss3Dir, "RData", "report.rds")
  if (!file.exists(outFile))
    stop("RData/report.rds not found. Knit 01.0_ss-out.Rmd first.")
  out=readRDS(outFile)
  cf=out$catch[out$catch$Yr %in% share, ]
  w=tapply(cf$dead_bio, cf$Fleet, sum)
  w=w / sum(w)
  fleets=as.integer(names(w))
  dirs=vapply(todo, setup, character(1))
  cl=parallel::makeCluster(min(nCores, length(dirs)))
  ok=parallel::parLapply(cl, dirs, run)
  parallel::stopCluster(cl)
  print(setNames(unlist(ok), basename(dirs)))
} else {
  message("All scenarios already run.")
}
