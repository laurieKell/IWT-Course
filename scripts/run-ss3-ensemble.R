# ss3diags2 outputs for the blue shark base case, six SS3 alternatives and two
# JABBA fits: residuals, retrospective, hindcasts, scorecard and ensembles, for
# sessions/slides/scientists/S1_02_AssessmentDiags.Rmd.
#
# Run run-ss3-diags.R first. This adds the Hessian runs (<run>-hess, about 4
# minutes each) and five peels of each alternative (<run>_r1 to _r5) in
# data/bsh-iotc/diags/, which are not in git. The deck reads only
# data/bsh-iotc/diags/ss3diags2.rds.
#
# working directory: scripts
#   source("run-ss3-ensemble.R")

op=options(diagsSetupOnly = TRUE)
source("run-ss3-diags.R")
options(op)
suppressPackageStartupMessages({
  library(JABBA3)
  library(ss3diags2)
})

# JABBA3 draws as the FLStockR that ss3_ensemble() takes: iterations in every
# slot, targets named as in ss3stk(), and the ratios to the targets by draw
jabba2ens<-function(fit) {
  q=lapply(jb3_flqs(fit, draws = TRUE), function(x) {
    quant(x)="age"
    dimnames(x)$age="1"
    x
  })
  n=dims(q$stock)$iter
  s=propagate(iter(jb3_FLStockR(fit, draws = FALSE, rel = FALSE), 1), n)
  one=q$stock
  one[]=1
  stock.n(s)=q$biomass
  catch.n(s)=landings.n(s)=q$catch
  catch.wt(s)=landings.wt(s)=stock.wt(s)=mat(s)=one
  discards.n(s)=discards.wt(s)=m(s)=m.spwn(s)=harvest.spwn(s)=0 * one
  harvest(s)=q$F
  units(harvest(s))="f"
  catch(s)=landings(s)=q$catch
  stock(s)=q$biomass
  rp=rbind(Ftgt = c((q$F / q$harvest)[, 1]), Btgt = c((q$biomass / q$stock)[, 1]))
  refpts(s)=FLPar(array(rp, c(2, n), list(params = rownames(rp), iter = seq_len(n))))
  attr(s, "status")=list(stock = q$stock, harvest = q$harvest)
  attr(s, "basis")=list(B = "Bmsy", F = "Fmsy")
  attr(s, "endyr")=max(fit$years)
  s
}

if (!isTRUE(getOption("ensembleSetupOnly"))) {

fitIdx=c("S1_JPN", "S3_EU_ESP", "S4_TWN")
mem=c(base = "Base case", h0.6 = "Steepness 0.6", h0.9 = "Steepness 0.9",
      M0.8 = "M 20% lower", M1.2 = "M 20% higher",
      plusPOR = "With EU-Portugal", catchRamp = "Catch falling to nominal")

# ---- runs ----------------------------------------------------------------------
peelDir<-function(m, p) file.path(runDir, if (m == "base") paste0("retro", p) else
  sprintf("%s_r%d", m, p))
alt=setdiff(names(mem), "base")
todo=expand.grid(p = 1:5, m = alt, stringsAsFactors = FALSE)
peels=mapply(function(m, p) {
  b=runs[[m]]
  b$starter=runs[[paste0("retro", p)]]$starter
  write(basename(peelDir(m, p)), b)
}, todo$m, todo$p)
fitAll(peels)

fitHess<-function(d, exe) {
  if (file.exists(file.path(d, "covar.sso"))) return(TRUE)
  owd=setwd(d)
  on.exit(setwd(owd))
  system2(exe, stdout = "run.log", stderr = "run.log")
  file.exists("covar.sso")
}
hess=vapply(names(mem), function(m) write(paste0(m, "-hess"), runs[[m]]), "")
cl=parallel::makeCluster(min(nCores, length(hess)))
invisible(parallel::parLapplyLB(cl, hess, fitHess, exe = exe))
parallel::stopCluster(cl)

# ---- reports -------------------------------------------------------------------
rep1<-function(d, covar = FALSE)
  suppressMessages(SS_output(d, verbose = FALSE, printstats = FALSE, warn = FALSE,
                             covar = covar, forecast = FALSE))
reps=setNames(lapply(hess, rep1, covar = TRUE), mem)
rets=setNames(lapply(names(mem), function(m)
  c(reps[mem[[m]]], lapply(1:5, function(p) rep1(peelDir(m, p))))), mem)
b=reps[["Base case"]]
rb=rets[["Base case"]]

out=list(
  resid = ss3_iresid(b), osa = ss3_resid(b), francis = ss3_francis(b),
  retro = ss3_retro(rb),
  hc = ss3_hindcast(rb, fleets = fitIdx), hcLen = ss3_hindcast(rb, quant = "len"))
out$osaTest=ss3_osatest(out$osa, nsim = 999)
out$mohn=ss3_mohn(out$retro, c("SSB", "F", "B/Btgt", "F/Ftgt"))

# SS3 reports an index with lambda 0 next to the fitted ones. Keep the fitted
# indices only, so that the scorecard is about the likelihood each model used
only<-function(r, m) {
  use=c(fitIdx, if (m == "With EU-Portugal") "S2_EU_POR")
  r$cpue=r$cpue[r$cpue$Fleet_name %in% use, ]
  r
}
out$sc=ss3_scorecard(Map(only, reps, names(reps)),
                     retro = Map(function(x, m) lapply(x, only, m = m), rets, names(rets)),
                     quant = "len", nsim = 999)

# ---- JABBA, the same checks ----------------------------------------------------
source(file.path("..", "methods", "course-style.R"))
source(file.path("..", "methods", "jabba-cpue.R"))
jd=cpueData(file.path(ssDir, "RData"), "bsh-iotc", fitIdx, 2001)
set.seed(1)
jb=lapply(c("JABBA, Schaefer" = "schaefer", "JABBA, Fox" = "fox"), function(s) {
  p=jb3_priors(jd, r = c(0.267, cv2lsd(0.075)), K = "half8",
               bkinit = c(0.9, 0.5), sdb = "igamma")
  jabba3(jd, p, jb3_model(shape = s, se.min = 0.25, start = "index"),
         ndraws = 1000, run = s)
})
jbRetro=lapply(jb, jb3_retro, n = 5)
jbHc=lapply(jb, jb3_hindcast, n = 5)
residFlq<-function(f) {
  d=as.data.table(f$index)
  FLQuants(lapply(split(d, by = "index"), function(x)
    FLQuant(x$residual, dimnames = list(age = "all", year = x$year))))
}
out$models=rbind(
  data.table(model = "SS3 base case",
             ss3_runs(out$resid[fitIdx])[, .(index, runs = runs.p)],
             mase = out$hc$mase[match(fitIdx, index), MASE],
             rho = out$mohn[quant == "B/Btgt" & peel == "Combined", rho]),
  rbindlist(lapply(names(jb), function(k) data.table(
    model = k, ss3_runs(residFlq(jb[[k]]))[, .(index, runs = runs.p)],
    mase = jbHc[[k]]$mase$MASE, rho = jbRetro[[k]]$rho["B/Bmsy", "rho"]))))

# ---- ensembles -----------------------------------------------------------------
cand=c(reps, lapply(jb, jabba2ens))
mase=c(vapply(rets, function(x) ss3_hindcast(x, fleets = fitIdx)$mase[index == "joint", MASE], 0),
       vapply(jbHc, function(h) with(h$mase, sum(MAE.PR * n.eval) / sum(MAE.base * n.eval)), 0))
weights=list(Equal = rep(1, length(cand)), `By 1/MASE` = 1 / mase,
             `By structure` = c(rep(1 / length(reps), length(reps)), 1/2, 1/2))
ens=lapply(weights, function(w) ss3_ensemble(cand, weights = w, iters = 500))
ratios=c("B/Btgt", "F/Ftgt")
in2023<-function(s) {
  q=ss3_flqs(s, ratios)
  x=c(q[[1]][, "2023"])
  f=c(q[[2]][, "2023"])
  data.table(b = median(x), blo = quantile(x, 0.05), bhi = quantile(x, 0.95),
             f = median(f), flo = quantile(f, 0.05), fhi = quantile(f, 0.95),
             green = 100 * mean(x > 1 & f < 1))
}
each=ens$Equal
out$status=rbindlist(lapply(each, in2023), idcol = "model")
out$joint=rbindlist(lapply(ens, function(e) in2023(e$Joint)), idcol = "weights")
out$weights=rbindlist(lapply(ens, attr, "weights"), idcol = "scheme")
out$trj=rbindlist(lapply(each, function(s)
  rbindlist(lapply(ss3_flqs(s, ratios), function(q) as.data.table(as.data.frame(q))[
    year >= 2001, .(med = median(data), lo = quantile(data, 0.05), hi = quantile(data, 0.95)),
    by = year]), idcol = "quant")), idcol = "model")

# share of the variance of the log ratios in 2023 that is between models
logs=rbindlist(lapply(each[names(each) != "Joint"], function(s)
  rbindlist(lapply(ss3_flqs(s, ratios), function(q) data.table(x = log(c(q[, "2023"])))),
            idcol = "quant")), idcol = "model")
out$between=logs[, .(m = mean(x), v = var(x)), by = .(quant, model)][
  , .(between = mean((m - mean(m))^2) / (mean((m - mean(m))^2) + mean(v))), by = quant]

# MSY by model, lognormal 90% intervals
ci<-function(est, s) data.table(msy = est, lo = est * exp(-1.645 * s), hi = est * exp(1.645 * s))
out$msy=rbindlist(c(
  lapply(reps, function(r) {
    d=r$derived_quants["Dead_Catch_MSY", ]
    ci(d$Value, sqrt(log(1 + (d$StdDev / d$Value)^2)))
  }),
  lapply(jb, function(j) ci(j$refpts["MSY", "est"], j$refpts["MSY", "se.log"]))), idcol = "model")

# ---- objects for the S1_02 plots -------------------------------------------------
# draws for the ensemble plot: 2001 on, no joint, four significant figures
slimEns<-function(e) {
  e=e[setdiff(names(e), "Joint")]
  FLStocks(lapply(as.list(e), function(s) {
    st=attr(s, "status")
    s=window(s, start = 2001)
    for (k in setdiff(names(getSlots("FLStock")), c("name", "desc", "range")))
      slot(s, k)[]=signif(slot(s, k)@.Data, 4)
    if (!is.null(st)) attr(s, "status")=lapply(st, function(q) window(q, start = 2001))
    attr(s, "eqcurve")=NULL
    s
  }))
}
out$ens=slimEns(each)
out$jabbaRes=lapply(jb, residFlq)

# ---- JABBA, one assumption changed at a time -----------------------------------
# initial depletion 0.7 is close to SSB in 2001 / virgin SSB in SS3 (0.71); the catch
# alternative is the one used for SS3
jdRamp=jd
jdRamp$catch=jd$catch * vapply(jd$years, ramp, 0)
jabbaAlt<-function(data = jd, r = 0.267, K = "half8", bk = 0.9) {
  p=jb3_priors(data, r = c(r, cv2lsd(0.075)), K = K, bkinit = c(bk, 0.5), sdb = "igamma")
  set.seed(1)
  jabba3(data, p, jb3_model(shape = "schaefer", se.min = 0.25, start = "index"),
         ndraws = 1000, run = "schaefer")
}
jbAlt=list(
  `Base: Schaefer` = jb[[1]], Fox = jb[[2]],
  `r 20% lower` = jabbaAlt(r = 0.8 * 0.267), `r 20% higher` = jabbaAlt(r = 1.2 * 0.267),
  `K prior: 4 x catch` = jabbaAlt(K = "half4"), `K prior: 16 x catch` = jabbaAlt(K = "half16"),
  `Initial depletion 0.7` = jabbaAlt(bk = 0.7),
  `Catch falling to nominal` = jabbaAlt(data = jdRamp))
out$jabbaEns=slimEns(ss3_ensemble(lapply(jbAlt, jabba2ens), iters = 500))

# ---- JABBA retrospective and hindcast ------------------------------------------
# JABBA retrospective and hindcast in the form that ss3plot_retro(), ss3_mohn()
# and ss3plot_hcxval() take. Both packages define MASE in the same way.
jabbaRetro<-function(x) {
  s=lapply(x$fits, function(f) {
    s=jb3_FLStockR(f, draws = FALSE, rel = FALSE)
    nm=dimnames(s@refpts)$params
    dimnames(s@refpts)$params=replace(nm, match(c("Fmsy", "Bmsy"), nm), c("Ftgt", "Btgt"))
    rp=s@refpts
    end=dims(s)$maxyear
    s=window(s, end = end + 1)       # ss3plot_retro() needs the year after; left as NA
    s@refpts=rp
    attr(s, "endyr")=end
    attr(s, "basis")=list(B = "Bmsy", F = "Fmsy")
    s
  })
  names(s)=vapply(x$fits, function(f) max(f$index$year), 0)
  ts=as.data.table(x$fits[[1]]$ts)
  attr(s[[1]], "se.log")=lapply(c(stock = "B/Bmsy", harvest = "F/Fmsy"), function(k)
    ts[quant == k, FLQuant(se.log, dimnames = list(age = "1", year = year))])
  FLStocks(s)
}
jabbaHc<-function(h) {
  end=h$terminal - 0:h$n
  d=merge(as.data.table(h$pred)[, .(name = index, year, exp = hat, peel, endyr = end[peel + 1])],
          as.data.table(h$obs)[, .(name = index, year, obs, se = sd)], by = c("name", "year"))
  d[, ref := exp[peel == 0], by = .(name, year)]
  d=d[year <= endyr + 1]
  d[, pred := year == endyr + 1 & peel > 0]
  d[, peel := ifelse(peel == 0, "Ref", as.character(endyr))]
  structure(list(data = d, mase = as.data.table(h$mase), quant = "cpue", endyrs = end),
            class = "ss3hc")
}
out$jabbaRetro=lapply(jbRetro, jabbaRetro)
out$jabbaHc=lapply(jbHc, jabbaHc)
# length compositions, for ss3plot_data(): they need CompReport.sso
out$len=FLQuants(lapply(ss3_lencomp(reps[[1]]), function(q) {
  q[]=signif(q@.Data, 3)
  q
}))

# ---- FLicc on the longline lengths (data-limited) ------------------------------
library(FLicc)
x=readRDS(file.path(ssDir, "flicc_inputs.rds"))
lfd=FLQuantLen(lfd_long_to_wide(x$lfdDf), unit = "cm", midL = TRUE)
yrs=tail(as.numeric(dimnames(lfd[[1]])$year), 10)
# ess: effective sample size of each year; the inputs are scaled to 500
fitLen<-function(mult = c(M = 1, linf = 1), sel = "logistic", ess = 500) {
  lfd=FLQuants(lapply(lfd, function(q) q * ess / 500))
  v=setNames(as.list(x$lhDf$value), x$lhDf$param)
  for (k in names(mult)) v[[k]]=v[[k]] * mult[[k]]
  fiticc(lfd, stocklen(lfd, do.call(FLPar, v), m_model = "constant"), sel_fun = sel,
         catch_by_gear = 1, years = yrs, verbose = FALSE,
         settings = list(CVL = 0.1, obs_model = "dm", dm_theta = "saturating", maxsd = 3))
}
len=list(`Base: logistic` = fitLen(), `M 20% lower` = fitLen(c(M = 0.8)),
         `M 20% higher` = fitLen(c(M = 1.2)), `Linf 10% lower` = fitLen(c(linf = 0.9)),
         `Linf 10% higher` = fitLen(c(linf = 1.1)), `Sample size 50` = fitLen(ess = 50),
         `Domed selectivity` = fitLen(sel = "dsnormal"))
out$flicc=rbindlist(lapply(len, function(f) {
  d=as.data.table(spr_ci_flicc(f))[year == max(year)]
  g=flicc_convergence(f)
  d[, ok := as.character(g$value[g$check == "Overall"])]
}), idcol = "model")
# observed and expected numbers at length, for ss3plot_comps()
r=as.data.table(resid_flicc(len[[1]], type = "pearson"))
r[, year := as.numeric(as.character(year))]
out$fliccLen=lapply(c(obs = "obs", exp = "exp"), function(k) {
  m=with(r, tapply(get(k), list(len = lmid, year = year), sum))
  FLQuants(F3_OTHER_LL = FLQuant(m, dimnames = dimnames(m), units = "cm"))
})
# the Anderson-Darling test of the OSA residuals depends on the assumed sample
# size, so p is kept for three sizes and, as the residuals are randomised, three seeds
out$fliccOsa=rbindlist(lapply(c(50, 200, 500), function(e) {
  f=fitLen(ess = e)
  rbindlist(lapply(1:3, function(s) {
    r=as.data.table(resid_flicc(f, type = "osa", seed = s))[is.finite(resid)]
    q=FLQuant(r$resid, dimnames = list(year = seq(nrow(r))))
    data.table(ess = e, seed = s, p = ss3_osatest(FLQuants(a = q))$p)
  }))
}))
out$fliccRes=NULL
# FLicc SPR by alternative, as draws for ss3plot_flqs(): lognormal from the
# estimate and its standard error, cut at 1. The domed fit does not converge.
set.seed(1)
out$fliccSpr=FLQuants(lapply(len[names(len) != "Domed selectivity"], function(f) {
  d=spr_ci_flicc(f)
  FLQuant(t(vapply(seq_len(nrow(d)), function(i)
    pmin(1, rlnorm(500, log(d$spr[i]), d$se_log[i])), numeric(500))),
    dim = c(1, nrow(d), 1, 1, 1, 500),
    dimnames = list(age = "all", year = d$year, iter = 1:500))
}))

saveRDS(out, file.path(runDir, "ss3diags2.rds"), compress = "xz")
}
