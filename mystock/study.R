# From one case to a study: does advice carry the risk it claims?
#
# An age-based operating model is the truth. Data are simulated from it, JABBA is
# fitted with more or less information, and the catch limit is set at the same
# accepted risk each time. The limit is then compared with the true catch at Fmsy.
#
#   setwd("mystock"); source("study.R")      # from the project folder
#
# Needs om/*.rds from Rmd/02.0_cond-om.Rmd. Change the first block only.

# ---- Change this block -------------------------------------------------------
if (!exists("oms"))   oms   = list.files("../om", "matsel-rand\\.rds$", full.names = TRUE)  # the truths
if (!exists("nsim"))  nsim  = 50        # 200 or more for results to report
if (!exists("cores")) cores = max(1, parallel::detectCores() - 1)
risk  = 0.3                             # accepted chance of F above Fmsy
sdIdx = 0.2                             # observation error of the index, log scale
rLogSd = 0.3                            # width of the r prior
rBias = c("Prior centred on the truth" = 1, "r prior 1.5 times too high" = 1.5)
sdbLogSd = 0.2                          # width of the process-error prior when it comes from the truth
procErr = c("Process error: JABBA3 default" = FALSE, "Process error: from the truth" = TRUE)
nuts  = list(iter = 2000, chains = 2)   # catch only is sampled, about 30 s a fit; use iter = 4000, chains = 3 to report
info  = c("Index, 30 years" = 30, "Index, 10 years" = 10, "Catch only" = 0)
# ------------------------------------------------------------------------------

suppressPackageStartupMessages({
  library(FLCore); library(FLBRP); library(FLRebuild); library(JABBA3); library(data.table); library(ggplot2)
})

source("../methods/my-stock.R")          # catchAtFmsy()

# The truth: catch, exploitable biomass and its production function
getTruth = function(file) {
  om = readRDS(file)
  stk = simplify(om$stk)
  par = pellatParams(refsEB(om$eql))
  eb = c(ebiomass(stk))
  hmsy = c(par["msy"]) / c(par["bmsy"])
  list(name = sub("\\.rds$", "", basename(file)), year = as.numeric(dimnames(stk)$year), catch = c(catch(stk)), eb = eb,
       r = c(par["r"]), shape = c(par["bmsy"]) / c(par["k"]), b1 = eb[1] / c(par["k"]),
       sdb = sd(c(FLBRP::procerr(om$stk, om$eql, metric = FLRebuild::ebiomass)), na.rm = TRUE),
       BBmsy = tail(eb, 1) / c(par["bmsy"]), cmsy = tail(eb, 1) * hmsy)
}

# One simulated data set, one fit, one catch limit
oneRun = function(tr, ny, bias, sdbTruth) {
  ix = NULL
  if (ny > 0) {
    ix = data.frame(year = tr$year, index = tr$eb / mean(tr$eb) * rlnorm(length(tr$eb), 0, sdIdx))
    ix = ix[ix$year > max(ix$year) - ny, ]
  }
  d = jb3_data(data.frame(year = tr$year, catch = tr$catch), ix, stock = tr$name)
  # The prior is wrong by chance as well as by the bias, as it would be for a real stock
  pr = jb3_priors(d, r = c(tr$r * bias * rlnorm(1, 0, rLogSd), rLogSd), bkinit = c(min(tr$b1, 0.95), 0.25),
                  sdb = if (sdbTruth) c(tr$sdb, sdbLogSd) else "fishlife")
  fit = tryCatch(suppressWarnings(suppressMessages(
    jabba3(d, pr, jb3_model(shape = "pella", BmsyK = tr$shape), ndraws = 1000, nuts = nuts))), error = function(e) NULL)
  if (is.null(fit)) return(data.table(BBmsy = NA_real_, best = NA_real_, limit = NA_real_, converged = FALSE))
  x = catchAtFmsy(fit)
  data.table(BBmsy = median(x$BBmsy), best = median(x$cmsy), limit = quantile(x$cmsy, risk, names = FALSE),
             converged = if (is.null(fit$nuts)) all(jb3_convergence(fit)$pass) else fit$nuts$rhat.max < 1.05)
}

truths = setNames(lapply(oms, getTruth), sub("\\.rds$", "", basename(oms)))
todo = CJ(stock = names(truths), process = names(procErr), prior = names(rBias), data = names(info), sim = seq_len(nsim), sorted = FALSE)

# The seed depends on the simulation only, so each comparison uses the same errors
oneTask = function(i) {
  x = todo[i]
  set.seed(2027 + x$sim)
  tr = truths[[x$stock]]
  cbind(x, trueBBmsy = tr$BBmsy, trueCmsy = tr$cmsy, oneRun(tr, info[[x$data]], rBias[[x$prior]], procErr[[x$process]]))
}
message(nrow(todo), " fits on ", cores, " cores")
cl = parallel::makeCluster(cores)
invisible(parallel::clusterEvalQ(cl, suppressPackageStartupMessages({library(JABBA3); library(data.table)})))
parallel::clusterExport(cl, c("todo", "truths", "info", "rBias", "sdIdx", "rLogSd", "procErr", "sdbLogSd", "risk", "nuts", "oneRun", "catchAtFmsy"))
runs = rbindlist(parallel::parLapplyLB(cl, seq_len(nrow(todo)), oneTask, chunk.size = 1))
parallel::stopCluster(cl)
runs[, `:=`(process = factor(process, names(procErr)), prior = factor(prior, names(rBias)), data = factor(data, names(info)))]

# Realised risk: how often the limit is above the true catch at Fmsy.
# Buffer: the multiplier on the best estimate that would have given the accepted risk.
smry = runs[is.finite(limit), .(n = .N, converged = mean(converged),
  error = exp(sqrt(mean(log(BBmsy / trueBBmsy)^2))) - 1,
  accepted = risk, realised = mean(limit > trueCmsy),
  modelBuffer = median(limit / best),
  neededBuffer = quantile(trueCmsy / best, risk, names = FALSE),
  catchGivenUp = 1 - median(limit / trueCmsy)), by = .(stock, process, prior, data)]

dir.create("results", showWarnings = FALSE)
saveRDS(list(runs = runs, summary = smry), "results/study.rds")
fwrite(smry, "results/study.csv")
print(smry, digits = 2)

print(ggplot(smry, aes(data, realised, fill = data)) + geom_col(width = 0.6) + geom_hline(yintercept = risk, linetype = 2) +
  facet_grid(stock + process ~ prior) + scale_y_continuous(limits = c(0, 1)) + theme_bw(12) + theme(legend.position = "none") +
  labs(x = NULL, y = "Realised chance that the limit is above the true catch at Fmsy", caption = "Dashed: accepted risk"))

# Next: other truths (steepness, M, process error), under-reported catch, a FLicc arm,
# an age-structured reference fitted to the same data, and then feedback in an MSE.
