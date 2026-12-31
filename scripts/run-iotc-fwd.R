# Constant-catch forecasts of the IOTC blue shark SS3 model.
#
# SS3 is not re-fitted: each scenario starts from ss3.par (use_par = 1) and runs
# `ss3 -maxfn 0`. Forecasts are written under data/bsh-iotc/fwd/.
# The Kobe II matrix used by sessions/slides/scientists/S4_01_Forecasts.Rmd is written to
# data/bsh-iotc/RData/kobe2iotc.rds.
#
# From the project folder:
#   Rscript scripts/run-iotc-fwd.R

suppressPackageStartupMessages({
  library(r4ss)
  library(sstruth)
  library(FLCore)
  library(JABBA3)
})

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("data/bsh-iotc"))
    return(normalizePath(".", winslash = "/"))
  if (dir.exists("../data/bsh-iotc"))
    return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder or from scripts/.")
})

stockId = "bsh-iotc"
ss3Dir = file.path(root, "data", stockId)
rdDir = file.path(ss3Dir, "RData")
fwdDir = file.path(ss3Dir, "fwd")
matrixCatches = c(0, 10000, 20000, 30000, 40000, 50000, 60000)
nForecast = 10L
nDraws = 400L
indices = c("S1_JPN", "S3_EU_ESP", "S4_TWN")

rep = SS_output(ss3Dir, verbose = FALSE, printstats = FALSE,
                hidewarn = TRUE, NoCompOK = TRUE)
meta = list(startyr = rep$startyr, endyr = rep$endyr)
share = (meta$endyr - 2):meta$endyr
cf = rep$catch[rep$catch$Yr %in% share & rep$catch$dead_bio > 0, ]
w = tapply(cf$dead_bio, cf$Fleet, sum)
w = w / sum(w)
fleets = as.integer(names(w))
catchMean = mean(tapply(cf$dead_bio, cf$Yr, sum))
slideCatches = round(catchMean * seq(60, 140, by = 10) / 100)
allCatches = sort(unique(c(matrixCatches, slideCatches)))
yrs = meta$endyr + seq_len(nForecast)

ctl = readLines(file.path(ss3Dir, "BSH_IO_CTL.SS"), warn = FALSE)
iRec = grep("last year of main recr_devs", ctl, fixed = TRUE)
if (length(iRec) != 1)
  stop("Could not find the last year of main recruitment deviations.")
recdevEnd = as.integer(sub("^\\s*([0-9]+).*", "\\1", ctl[iRec]))
nLate = meta$endyr - recdevEnd

folder = function(x) file.path(fwdDir, sprintf("C%05d", x))

ssFiles = function() {
  dat = if (file.exists(file.path(ss3Dir, "BSH_IO_DAT.SS"))) "BSH_IO_DAT.SS" else "data.ss"
  ctf = if (file.exists(file.path(ss3Dir, "BSH_IO_CTL.SS"))) "BSH_IO_CTL.SS" else "control.ss"
  c(dat, ctf, "ss3.par", "ss3.exe")
}

setup = function(x) {
  d = folder(x)
  if (dir.exists(d)) unlink(d, recursive = TRUE)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (f in ssFiles())
    file.copy(file.path(ss3Dir, f), d, overwrite = TRUE)

  s = readLines(file.path(ss3Dir, "starter.ss"))
  i = grep("0=use init values in control file; 1=use ss.par", s, fixed = TRUE)
  s[i] = sub("^\\s*0", "1", s[i])
  writeLines(s, file.path(d, "starter.ss"))

  fc = readLines(file.path(ss3Dir, "forecast.ss"))
  fc = sub("^[0-9]+ # N forecast years.*", paste(nForecast, "# N forecast years"), fc)
  fc = sub("^[0-9]+  # FirstYear for caps and allocations.*",
           paste(max(yrs) + 1, "  # FirstYear for caps and allocations"), fc)
  i0 = grep("^-9999 1 1 0", fc)
  if (length(i0) != 1)
    stop("Could not find the forecast catch terminator in forecast.ss")
  rows = character()
  for (yy in yrs) {
    for (ff in fleets) {
      rows = c(rows, sprintf("%d 1 %d %.5f", yy, ff, x * as.numeric(w[as.character(ff)])))
    }
  }
  fc = c(fc[seq_len(i0 - 1)], rows, "-9999 1 1 0", fc[(i0 + 1):length(fc)])
  writeLines(fc, file.path(d, "forecast.ss"))

  par = readLines(file.path(d, "ss3.par"))
  ip = grep("^# Fcast_recruitments:", par)
  if (length(ip) != 1)
    stop("Fcast_recruitments not found in ss3.par")
  vals = scan(text = par[ip + 1], quiet = TRUE)
  need = nLate + nForecast
  nAdd = max(0L, need - length(vals))
  if (nAdd)
    vals = c(vals, rep(0, nAdd))
  par[ip + 1] = paste(format(vals, digits = 12, scientific = FALSE), collapse = " ")
  npar = as.integer(sub(".*Number of parameters = ([0-9]+).*", "\\1", par[1]))
  par[1] = sub("Number of parameters = [0-9]+",
               paste("Number of parameters =", npar + nAdd), par[1])
  writeLines(par, file.path(d, "ss3.par"))
  normalizePath(d)
}

runOne = function(d) {
  owd = setwd(d)
  on.exit(setwd(owd), add = TRUE)
  system2(file.path(d, "ss3.exe"), c("-maxfn", "0"), stdout = "run.log", stderr = "run.log")
  file.exists(file.path(d, "covar.sso")) && file.exists(file.path(d, "Report.sso"))
}

hasCovar = function(x) file.exists(file.path(folder(x), "covar.sso"))
todo = allCatches[!vapply(allCatches, hasCovar, logical(1))]
if (length(todo)) {
  dirs = vapply(todo, setup, character(1))
  message("Running ", length(dirs), " SS3 forecasts")
  # Each SS3 run needs about 1.2 GB, so the free memory limits how many run at once.
  gb = if (requireNamespace("ps", quietly = TRUE)) ps::ps_system_memory()$avail / 1e9 else 3
  nCores = min(length(dirs), max(1L, parallel::detectCores() - 2L), max(1L, floor(gb / 1.5)))
  message(nCores, " at a time, with ", round(gb, 1), " GB of memory free")
  cl = parallel::makeCluster(nCores)
  ok = unlist(parallel::parLapply(cl, dirs, runOne))
  parallel::stopCluster(cl)
  for (i in which(!ok)) {
    message("Trying again on its own: ", basename(dirs[i]))
    ok[i] = runOne(setup(todo[i]))
  }
  print(setNames(ok, basename(dirs)))
  if (!all(ok))
    stop("SS3 forecasts failed: ", paste(basename(dirs[!ok]), collapse = ", "),
         ". See run.log in each folder under data/bsh-iotc/fwd/.")
} else {
  message("All forecast folders already have covar.sso.")
}

dirs = vapply(matrixCatches, function(x) normalizePath(folder(x)), character(1))
reps = lapply(dirs, function(d)
  SS_output(d, covar = TRUE, verbose = FALSE, printstats = FALSE,
            hidewarn = TRUE, NoCompOK = TRUE))
names(reps) = as.character(matrixCatches)

fs = ss3_fwd(reps, output = "iters", iters = nDraws, Fref = "MSY")
k3 = as.data.frame(ss3_k2sm(fs, "iccat")$green, check.names = FALSE)
yr3 = setdiff(names(k3), c("scenario", grep("^catch", names(k3), value = TRUE)))
scale = if (max(unlist(k3[yr3]), na.rm = TRUE) <= 1.5) 100 else 1
km3 = data.frame(scenario = as.character(matrixCatches), round(scale * k3[, yr3]), check.names = FALSE)

if (!file.exists(file.path(rdDir, "flstock.rds")) ||
    !file.exists(file.path(rdDir, "cpue.rds")))
  stop("Knit 01.0_ss-out.Rmd before the JABBA part of this script.")
# Same data and priors as Rmd/07.1_kobe-bsh-io.Rmd: early years left out and a
# one-sided K prior. The checks are in examples/11_jabba_bsh_iotc.Rmd.
methodsDir = if (dir.exists("methods")) "methods" else "../methods"
source(file.path(methodsDir, "jabba-cpue.R"))
cv2lsd = function(cv) sqrt(log(1 + cv^2))
d = cpueData(rdDir, stockId, indices, firstYear = 2001)
pr = jb3_priors(d, r = c(0.267, cv2lsd(0.075)), K = "half8",
                bkinit = c(0.9, 0.5), sdb = "igamma")
m = jb3_model(shape = "schaefer", se.min = 0.25, start = "index")
fit = jabba3(d, pr, m, ndraws = nDraws, run = paste(stockId, "matrix"))

pct = function(proj) {
  km = jb3_kobematrix(proj, what = "green")
  y = setdiff(names(km), "scenario")
  km[y] = lapply(km[y], function(v) round(100 * as.numeric(v)))
  km
}

projF = jb3_project(fit, fmsy = c(`F=0` = 0, `F=Fmsy` = 1),
                    nyears = nForecast, ndraws = nDraws, procerr = "ar1")
projC = jb3_project(fit, catch = setNames(matrixCatches, as.character(matrixCatches)),
                    nyears = nForecast, ndraws = nDraws, procerr = "ar1")
kmF = pct(projF)
kmJ = pct(projC)

yrJ = setdiff(names(kmJ), "scenario")
yrBoth = intersect(yr3, yrJ)
if (!length(yrBoth))
  stop("SS3 and JABBA projection years do not overlap.")
kmP = data.frame(
  scenario = as.character(matrixCatches),
  round(0.5 * km3[, yrBoth] + 0.5 * kmJ[, yrBoth]),
  check.names = FALSE)

out = list(
  ss3 = km3,
  jabbaF = kmF,
  jabbaCatch = kmJ,
  pooled = kmP,
  catches = matrixCatches,
  slideCatches = slideCatches,
  catchMean = catchMean,
  years = yrBoth,
  weights = c(ss3 = 0.5, jabba = 0.5))
saveRDS(out, file.path(rdDir, "kobe2iotc.rds"))
message("Saved ", file.path(rdDir, "kobe2iotc.rds"))
print(km3)
print(kmP)
