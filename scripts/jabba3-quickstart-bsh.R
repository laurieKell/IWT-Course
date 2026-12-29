# Quick start from https://github.com/Henning-Winker/JABBA3
# The bigeye data are replaced by the North Atlantic blue shark series
# used in sessions/slides/scientists/S3_01_JABBADiagnostics.Rmd.

library(JABBA3)
library(FLCore)
suppressWarnings(loadNamespace("icesdata"))

root = if (file.exists("om/bsh-natl-matsel-rand.rds")) "." else
  if (file.exists("../om/bsh-natl-matsel-rand.rds")) ".." else
    stop("Run from the course folder or from scripts/.")
om = readRDS(file.path(root, "om", "bsh-natl-matsel-rand.rds"))

# Catch and exploitable biomass, as in S3_01_JABBADiagnostics.Rmd.
# The index is exploitable biomass with lognormal observation error.
stk0 = FLCore::simplify(om$stk)
mf = model.frame(FLQuants(catch = catch(stk0), index = icesdata::ebiomass(stk0)), drop = TRUE)
indexSd = 0.2
set.seed(2026)
dat = data.frame(
  year = mf$year,
  catch = mf$catch,
  index = mf$index * rlnorm(nrow(mf), 0, indexSd),
  se = 0.2)

if (!interactive()) {
  pdf(file.path(tempdir(), "jabba3-quickstart-bsh.pdf"))
  on.exit(dev.off(), add = TRUE)
}

d   <- jb3_data(dat[c("year", "catch")], dat[c("year", "index")],
                data.frame(year = dat$year, index = dat$se), stock = "bsh-natl")
pr  <- jb3_priors(d, r = c(0.2, 0.5))                           # JABBA JAGS defaults, FishLife sdb prior
fit <- jabba3(d, pr, jb3_model(shape = "fox"), ndraws = 1000)   # ~1 s, OSA residuals included
fit; summary(fit)

plot(fit)                    # one-page summary (3 x 3, as SPiCT plot()); plot(fit, "simple") for 2 x 2
jbplot_advice(fit); jbplot_kobe(fit); jbplot_fits(fit)
jbplot_runs(fit); jbplot_spdiags(fit); jbplot_priorpost(fit)

# BioProcDyn workflows, automatic or step by step
# Blue shark age at maturity is 9, from the FishLife lag used for this stock.
wf <- jabba3(d, pr, jb3_model(shape = "fox"), workflow = "tier2", amat = 9)
jbplot_steps(wf)

# BioProcDyn recommended configuration: lag at amat + AR(1) process error (rho = 0.75)
rec <- jabba3(d, pr, jb3_model(shape = "fox", lag = 9, rho = 0.75))

# fast point estimates for simulation testing (~0.1 s per fit)
fq <- jabba3(d, pr, jb3_model(shape = "fox"), se = FALSE, osa = FALSE)

# full posterior with NUTS
fn <- jabba3(d, pr, jb3_model(shape = "fox"), engine = "nuts", nuts = list(cores = 3))   # 3 x 4000 iterations, convergence checked
jb3_nuts_diags(fn)$sampler; jbplot_nutsdiags(fn); jbplot_nuts(fn, "pairs", pars = c("logK", "logr", "logq"))

# retrospective, hindcast, projections, FLR
rt <- jb3_retro(fit, 5); hc <- jb3_hindcast(fit, 5)
pj <- jb3_project(fit, fmsy = c(0, 0.5, 0.75, 1, 1.25)); jb3_projtable(pj); jb3_kobematrix(pj)
jb3_partable(fit); jb3_tstable(fit)
stk <- jb3_FLStockR(fit, ndraws = 500)               # FLStockR with refpts (Bthr = 0.5, Blim = 0.3 Bmsy)
jbplot_all(fit, "plots", retro = rt, hc = hc, proj = pj)
flq <- jb3_flqs(fit)
