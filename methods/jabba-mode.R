# JABBA3 mode fit used by 04.0, 06.0, 07.0 and 08.0.
#
#   source("../methods/course-style.R")
#   source("../methods/jabba-mode.R")
#
# Priors come from the operating-model equilibrium on exploitable biomass.
# ndraws = 0 keeps the posterior mode. osa = FALSE skips the particle filter.

if (!exists("cv2lsd", mode = "function"))
  cv2lsd<-function(cv) sqrt(log(1 + cv^2))

cv=list(r = 0.25, K = 1, bk = 0.25)

# ebiomass() is NaN on an FLBRP at F = 0. Numbers run along the F grid
# and catch weight is one age vector, so the product is formed on the arrays.
ebCurve<-function(eql) {
  sel=c(landings.sel(eql))
  sel=sel / max(sel)
  n=stock.n(eql)@.Data[, , 1, 1, 1, 1]
  data.frame(
    f = c(fbar(eql)),
    eb = as.numeric(colSums(n * c(catch.wt(eql)) * sel)))
}

pellaR<-function(eql) {
  curve=ebCurve(eql)
  rp=refpts(eql)
  fmsy=c(rp["msy", "harvest"])
  msy=c(rp["msy", "yield"])
  i=which.min(abs(curve$f - fmsy))
  eb0=curve$eb[which.min(curve$f)]
  ebmsy=curve$eb[i]
  bmsyk=ebmsy / eb0
  r=as.numeric(jb3_fmsy2r(msy / ebmsy, BmsyK = bmsyk, shape = "pella"))
  list(r = r, K = eb0, BmsyK = bmsyk, MSY = msy)
}

priorOne<-function(id, omDir = "../om") {
  om=readRDS(file.path(omDir, paste0(id, ".rds")))
  ref=pellaR(om$eql)

  stk=FLCore::simplify(om$stk)
  mf=model.frame(
    FLQuants(catch = catch(stk), ebiomass = icesdata::ebiomass(stk)),
    drop = TRUE)
  bk=mf$ebiomass[which.min(mf$year)] / ref$K

  se=data.frame(year = mf$year, ebiomass = 0.2)
  dat=jb3_data(mf[c("year", "catch")], mf[c("year", "ebiomass")], se, stock = id)
  pr=jb3_priors(
    dat,
    r = c(ref$r, cv2lsd(cv$r)),
    K = c(ref$K, cv2lsd(cv$K)),
    bkinit = c(bk, cv2lsd(cv$bk)),
    sdb = "igamma",
    igamma = c(4, 0.01))
  m=jb3_model(shape = "pella", BmsyK = ref$BmsyK, start = "index")

  list(
    id = id, dat = dat, pr = pr, model = m,
    tab = data.frame(
      stock = id, r = ref$r, K = ref$K, BmsyK = ref$BmsyK,
      B1K = bk, MSY = ref$MSY))
}

fitMode<-function(id, omDir = "../om") {
  p=priorOne(id, omDir = omDir)
  jabba3(p$dat, p$pr, p$model, ndraws = 0, osa = FALSE)
}

# Production curve is NaN at B = 0, and terminal surplus production is empty.
# na.rm drops those rows on plot(fit).
quietNa<-function(p) {
  fix<-function(g) {
    if (!inherits(g, "ggplot")) return(g)
    g$layers=lapply(g$layers, function(l) {
      l$geom_params$na.rm=TRUE
      l
    })
    g
  }
  if (inherits(p, "patchwork") && length(p$patches$plots)) {
    extra=lapply(p$patches$plots, fix)
    p=fix(p)
    p$patches$plots=extra
    return(p)
  }
  fix(p)
}
