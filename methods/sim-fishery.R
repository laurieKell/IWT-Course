# Simulated length fishery used by 05.0_flicc-sim.Rmd and 09.0_jabba-len.Rmd.
#
#   source("../methods/sim-fishery.R")
#   sim=simFishery()
#
# Needs FLCore and FLife. Seed 5 is the course default.

simFishery<-function(seed = 5) {
  set.seed(seed)
  par=c(
    linf = 80, k = 0.25, t0 = -0.1, M = 0.3,
    L50 = 45, L95 = 52, a = 1e-5, b = 3, s = 0.75,
    SL50 = 35, SL95 = 46, CVL = 0.1,
    amin = 0, amax = 15, ess = 500, bin = 2, lmax = 1.15,
    R0 = 1000)
  ages=par["amin"]:par["amax"]
  na=length(ages)
  lh=FLPar(linf = par["linf"], k = par["k"], t0 = par["t0"])
  L=c(vonB(FLQuant(ages, dimnames = list(age = ages)), lh))
  logistic<-function(x, x50, x95)
    1 / (1 + exp(-log(19) * (x - x50) / (x95 - x50)))
  mat=logistic(L, par["L50"], par["L95"])
  wt=unname(par["a"] * L^par["b"])
  ialk=invALK(lh, model = vonbert, age = ages, cv = unname(par["CVL"]),
                 lmax = unname(par["lmax"]), bin = unname(par["bin"]))
  A=as(ialk, "array")[, , 1]
  lens=as.numeric(dimnames(ialk)$len)
  Slen=logistic(lens, par["SL50"], par["SL95"])
  use=lens > 0 & lens < par["linf"]
  A=A[, use, drop = FALSE]
  lens=lens[use]
  Slen=Slen[use]
  A=A / rowSums(A)
  sel=pmax(as.numeric(A %*% Slen), 1e-8)
  M=unname(par["M"])
  h=unname(par["s"])
  R0=unname(par["R0"])

  numbers<-function(Fap, rec = 1) {
    Z=M + Fap * sel
    N=numeric(na)
    N[1]=rec
    if (na > 1) for (a in 2:na) N[a]=N[a - 1] * exp(-Z[a - 1])
    N[na]=N[na] / (1 - exp(-Z[na]))
    N
  }
  sbpr<-function(Fap) sum(numbers(Fap) * wt * mat)
  ypr<-function(Fap) {
    Z=M + Fap * sel
    sum(numbers(Fap) * (Fap * sel) / Z * (1 - exp(-Z)) * wt)
  }
  recEq<-function(Fap) {
    phi=sbpr(Fap)
    phi0=sbpr(0)
    max((4 * h * phi - (1 - h) * phi0) / ((5 * h - 1) * phi), 0) * R0
  }
  Fg=seq(0.02, 1.5, by = 0.02)
  Yg=vapply(Fg, function(Fap) recEq(Fap) * ypr(Fap), numeric(1))
  Fmsy=Fg[which.max(Yg)]
  SBmsy=recEq(Fmsy) * sbpr(Fmsy)
  SB0=R0 * sbpr(0)

  years=1990:2020
  ny=length(years)
  Fap=c(seq(0.10, 0.45, length.out = 15), rep(0.45, ny - 15))
  N=numbers(0, R0)
  catch=eb=sb=spr=numeric(ny)
  cn=matrix(0, na, ny)
  for (y in seq_len(ny)) {
    sb[y]=sum(N * wt * mat)
    eb[y]=sum(N * wt * sel)
    spr[y]=sbpr(Fap[y]) / sbpr(0)
    Z=M + Fap[y] * sel
    C=N * Fap[y] * sel / Z * (1 - exp(-Z))
    cn[, y]=C
    catch[y]=sum(C * wt)
    Ns=N * exp(-Z)
    Nn=numeric(na)
    if (na > 1) Nn[2:na]=Ns[1:(na - 1)]
    Nn[na]=Nn[na] + Ns[na]
    Nn[1]=4 * h * sb[y] / (SB0 * (1 - h) + (5 * h - 1) * sb[y]) * R0
    N=Nn
  }

  lenYr=2016:2020
  obsYr=1996:2020
  draws=sapply(match(lenYr, years), function(y) {
    p=as.numeric(crossprod(cn[, y] / sel, sweep(A, 2, Slen, "*")))
    rmultinom(1, unname(par["ess"]), p / sum(p))[, 1]
  })
  lfdDf=data.frame(
    len = rep(lens, times = length(lenYr)),
    year = rep(lenYr, each = length(lens)),
    data = as.numeric(draws),
    qname = "Survey")
  keep=years %in% obsYr
  index=eb * rlnorm(ny, -0.5 * 0.2^2, 0.2)
  list(
    par = par,
    lfdDf = lfdDf,
    catch = data.frame(year = years[keep], catch = catch[keep]),
    index = data.frame(year = years[keep], ebiomass = index[keep]),
    pop = data.frame(
      year = years, F = Fap, catch = catch, eb = eb, sb = sb, spr = spr,
      BK = sb / SB0, FFmsy = Fap / Fmsy, BBmsy = sb / SBmsy),
    truth = c(
      SL50 = unname(par["SL50"]), SL95 = unname(par["SL95"]),
      FTerminal = tail(Fap, 1), SPRTerminal = tail(spr, 1),
      SB0 = SB0, Fmsy = Fmsy, SBmsy = SBmsy,
      BKTerminal = tail(sb, 1) / SB0,
      FFmsyTerminal = tail(Fap, 1) / Fmsy,
      BBmsyTerminal = tail(sb, 1) / SBmsy),
    B1K = sb[keep][1] / SB0)
}
