# Internal, external and robustness runs of the Indian Ocean blue shark SS3
# base case, for sessions/slides/scientists/S1_02_AssessmentDiags.Rmd.
#
# Each run is a copy of data/bsh-iotc/ with one change, refitted without the
# Hessian (about 1 minute each). Runs go to data/bsh-iotc/diags/<run>/, which is
# not in git. run-ss3-ensemble.R continues from these runs and writes
# data/bsh-iotc/diags/ss3diags2.rds, which is the file the deck reads.
#
# Needs r4ss, data.table, FLCore and JABBA3, the extracts of 01.0_ss-out.Rmd,
# and ss3.exe in data/bsh-iotc/ (or the path of another SS3 build in SS3_EXE).
#
# working directory: scripts
#   source("run-ss3-diags.R")

suppressPackageStartupMessages({
  library(FLCore)
  library(data.table)
  library(r4ss)
})

ssDir=normalizePath(file.path("..", "data", "bsh-iotc"))
runDir=file.path(ssDir, "diags")
exe=Sys.getenv("SS3_EXE", file.path(ssDir, "ss3.exe"))
nCores=max(1, parallel::detectCores() - 1)
nSelf=24          # self-test replicates
nominal=9500      # t, nominal catch in the 2025 executive summary

input=c(starter = "starter.ss", ctl = "BSH_IO_CTL.SS", dat = "BSH_IO_DAT.SS",
        fc = "forecast.ss")
base=lapply(input, function(f) readLines(file.path(ssDir, f), warn = FALSE))

# ---- the changes ---------------------------------------------------------------
swap<-function(x, from, to) {
  i=grep(from, x)
  stopifnot(length(i) == 1)
  x[i]=sub(from, to, x[i])
  x
}
starter<-function(from, to) {
  b=base
  b$starter=swap(b$starter, from, to)
  b
}
steep<-function(h) {
  b=base
  b$ctl=swap(b$ctl, "^(\\s+0\\.1\\s+0\\.9\\s+)0\\.8(\\s)", paste0("\\1", h, "\\2"))
  b
}
# M at age: two rows, females then males
mort<-function(mult) {
  b=base
  i=grep("agespec_withseasinterpolate", b$ctl)[1] + 1:2 + 1
  for (j in i) {
    m=scan(text = b$ctl[j], quiet = TRUE)
    b$ctl[j]=paste("", paste(sprintf("%.4f", m * mult), collapse = " "))
  }
  b
}
# likelihood weight of the indices: survey fleets 9 to 15, 1 if fitted
fitted<-function(fleets) {
  b=base
  for (f in 9:15)
    b$ctl=swap(b$ctl, sprintf("^( 1 %d 1) [01] ", f),
               sprintf("\\1 %d ", as.integer(f %in% fleets)))
  b
}
catchRows<-function(x) {
  i=grep("^-999 1 1 50 0.01", x)[1]
  i:(i - 1 + which(grepl("^-9999", x[i:length(x)]))[1] - 1)
}
scaleCatch<-function(f) {
  b=base
  for (j in catchRows(b$dat)) {
    p=strsplit(trimws(b$dat[j]), "\\s+")[[1]]
    if (length(p) < 5 || !grepl("^-?[0-9]+$", p[1])) next
    p[4]=sprintf("%.3f", as.numeric(p[4]) * f(as.numeric(p[1])))
    b$dat[j]=paste(p, collapse = " ")
  }
  b
}
rows=base$dat[catchRows(base$dat)]
last=sum(as.numeric(vapply(
  strsplit(trimws(rows[grepl("^2023 ", rows)]), "\\s+"), `[`, "", 4)))
# 1 up to 1990, then a straight line to the nominal catch in 2023
ramp<-function(y) if (y <= 1990) 1 else 1 + (nominal / last - 1) * (y - 1990) / 33

runs=c(
  list(base = base),
  setNames(lapply(1:5, function(p) starter("^0 # retrospective year",
    sprintf("-%d # retrospective year", p))), paste0("retro", 1:5)),
  setNames(lapply(1:10, function(i) {
    b=starter("^0 # jitter", "0.1 # jitter")
    b$starter=swap(b$starter, "^-1 # random number seed",
                   sprintf("%d # random number seed", 100 + i))
    b
  }), sprintf("jit%02d", 1:10)),
  list(h0.6 = steep(0.6), h0.7 = steep(0.7), h0.9 = steep(0.9),
       M0.8 = mort(0.8), M1.2 = mort(1.2),
       noJPN = fitted(11:12), noESP = fitted(c(9, 12)), noTWN = fitted(c(9, 11)),
       plusPOR = fitted(9:12),
       catchHalf = scaleCatch(function(y) 0.5), catchRamp = scaleCatch(ramp)))

# ---- run -----------------------------------------------------------------------
write<-function(run, b) {
  d=file.path(runDir, run)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  for (k in names(input)) writeLines(b[[k]], file.path(d, input[[k]]))
  d
}
fit<-function(d, exe) {
  if (file.exists(file.path(d, "Report.sso"))) return(TRUE)
  owd=setwd(d)
  on.exit(setwd(owd))
  system2(exe, "-nohess", stdout = "run.log", stderr = "run.log")
  file.exists("Report.sso")
}
fitAll<-function(dirs) {
  cl=parallel::makeCluster(min(nCores, length(dirs)))
  on.exit(parallel::stopCluster(cl))
  unlist(parallel::parLapplyLB(cl, dirs, fit, exe = exe))
}
if (!isTRUE(getOption("diagsSetupOnly"))) {

# the base run also writes the self-test data, simulated from the fit
runs$base$starter=swap(runs$base$starter, "^1 # Number of datafiles",
                       sprintf("%d # Number of datafiles", nSelf + 2))
runs$base$starter=swap(runs$base$starter, "^-1 # random number seed",
                       "2026 # random number seed")
dirs=mapply(write, names(runs), runs)
fitAll(dirs)

self=sprintf("self%02d", seq_len(nSelf))
selfDirs=vapply(seq_len(nSelf), function(i) {
  b=base
  b$dat=readLines(file.path(dirs[["base"]], sprintf("data_boot_%03d.ss", i)))
  write(self[i], b)
}, "")
fitAll(selfDirs)

# ---- summary -------------------------------------------------------------------
years=1950:2023
read<-function(d) {
  r=suppressMessages(SS_output(d, verbose = FALSE, printstats = FALSE,
                               covar = FALSE, forecast = FALSE, warn = FALSE))
  v=function(x) r$derived_quants[x, "Value"]
  id=basename(d)
  list(
    fit = data.table(
      run = id, nll = r$likelihoods_used["TOTAL", "values"],
      gradient = r$maximum_gradient_component,
      bmsy = v("SSB_MSY"), msy = v("Dead_Catch_MSY"), fmsy = v("annF_MSY"),
      bbmsy = v("SSB_2023") / v("SSB_MSY"), ffmsy = v("F_2023")),
    ts = data.table(
      run = id, year = years, ssb = v(paste0("SSB_", years)),
      bbmsy = v(paste0("SSB_", years)) / v("SSB_MSY"),
      ffmsy = v(paste0("F_", years))),
    cpue = as.data.table(r$cpue)[, .(
      run = id, name = Fleet_name, year = Yr, obs = Obs, hat = Exp)])
}
ok=Filter(function(d) file.exists(file.path(d, "Report.sso")), c(dirs, selfDirs))
out=lapply(ok, read)
bind<-function(k) rbindlist(lapply(out, `[[`, k))

# catch used in the base case and in the ramp
stk=readRDS(file.path(ssDir, "RData", "flstock.rds"))
catches=as.data.table(as.data.frame(unitSums(catch(stk))))[
  year %in% years, .(year, base = data)]
catches[, ramp := base * vapply(year, ramp, 0)]

# selectivity (F at age, mean of the last five years) and maturity
ages=as.numeric(dimnames(stk)$age)
f=rowMeans(harvest(stk)[, as.character(2019:2023)]@.Data)
atAge=data.table(age = ages, selectivity = f / max(f),
                 maturity = c(mat(stk)[, "2023"]@.Data))

# surplus production against the equilibrium curve, and recruitment deviations
pr=as.data.table(readRDS(file.path(ssDir, "RData", "production.rds"))$tseries)
production=pr[, .(year, ssb, sp, equilibrium = pf, recDev = recDevs)]

# cross-test: JABBA on the same catch and indices, settings of 07.1
source(file.path("..", "methods", "course-style.R"))
source(file.path("..", "methods", "jabba-cpue.R"))
library(JABBA3)
jd=cpueData(file.path(ssDir, "RData"), "bsh-iotc",
            c("S1_JPN", "S3_EU_ESP", "S4_TWN"), 2001)
set.seed(1)
jabba=rbindlist(lapply(c(Schaefer = "schaefer", Fox = "fox"), function(s) {
  p=jb3_priors(jd, r = c(0.267, cv2lsd(0.075)), K = "half8",
               bkinit = c(0.9, 0.5), sdb = "igamma")
  j=jabba3(jd, p, jb3_model(shape = s, se.min = 0.25, start = "index"),
           ndraws = 400, run = s)
  as.data.table(j$ts)[quant %in% c("B/Bmsy", "F/Fmsy"),
                      .(year, quant, est, lci, uci, msy = j$refpts["MSY", "est"])]
}), idcol = "shape")

saveRDS(list(fit = bind("fit"), ts = bind("ts"), cpue = bind("cpue"),
             catch = catches, atAge = atAge, production = production,
             jabba = jabba),
        file.path(runDir, "diags3.rds"))
}
