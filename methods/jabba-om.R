# JABBA3 inputs from a conditioned operating model, om/<stock>.rds.
#
#   source("../methods/course-style.R")
#   source("../methods/jabba-om.R")
#
# Needs FLCore, FLBRP, FLRebuild and JABBA3. Used by 04.0, 06.0, 07.0 and 08.0,
# so a change to a prior here changes all four.

# r, K, Bmsy/K and MSY on the exploitable biomass of the equilibrium.
omRef<-function(eql) {
  # ebiomass() is NaN on an FLBRP at F = 0, so exploitable biomass
  # is numbers times catch weight times selectivity on the F grid.
  sel=c(landings.sel(eql))
  sel=sel / max(sel)
  n=stock.n(eql)@.Data[, , 1, 1, 1, 1]
  curve=data.frame(
    f = c(fbar(eql)),
    eb = as.numeric(colSums(n * c(catch.wt(eql)) * sel)))
  rp=refpts(eql)
  fmsy=c(rp["msy", "harvest"])
  msy=c(rp["msy", "yield"])
  K=curve$eb[which.min(curve$f)]
  ebmsy=curve$eb[which.min(abs(curve$f - fmsy))]
  BmsyK=ebmsy / K
  r=as.numeric(jb3_fmsy2r(msy / ebmsy, BmsyK = BmsyK, shape = "pella"))
  list(r = r, K = K, BmsyK = BmsyK, MSY = msy)
}

# Stocks with a one-sided K prior, 8 times the largest catch. The index of the
# Indian Ocean stock gives a lower limit for K and no upper limit, so a prior
# centred on the operating-model K lets the estimate run to twice that value.
halfK="bsh-iotc"

# Data, priors and model for jabba3(), with the prior values in tab.
omPrior<-function(om, id, cv = list(r = 0.25, K = 1, bk = 0.25)) {
  ref=omRef(om$eql)
  stk=FLCore::simplify(om$stk)
  mf=model.frame(
    FLQuants(catch = catch(stk), ebiomass = FLRebuild::ebiomass(stk)),
    drop = TRUE)
  B1K=mf$ebiomass[which.min(mf$year)] / ref$K

  se=data.frame(year = mf$year, ebiomass = 0.2)
  dat=jb3_data(mf[c("year", "catch")], mf[c("year", "ebiomass")], se, stock = id)
  K=if (id %in% halfK) "half8" else c(ref$K, cv2lsd(cv$K))
  pr=jb3_priors(
    dat,
    r = c(ref$r, cv2lsd(cv$r)),
    K = K,
    bkinit = c(B1K, cv2lsd(cv$bk)),
    sdb = "igamma",
    igamma = c(4, 0.01))
  model=jb3_model(shape = "pella", BmsyK = ref$BmsyK, start = "index")

  list(
    id = id, dat = dat, pr = pr, model = model, K = K,
    tab = data.frame(
      stock = id, r = ref$r, K = ref$K, BmsyK = ref$BmsyK, B1K = B1K,
      MSY = ref$MSY))
}
