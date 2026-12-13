## ----libraries, message=FALSE, warning=FALSE, class.source="fold-show"---------------------
suppressPackageStartupMessages(suppressWarnings({
  library(FLCore)
  library(FLife)
  library(FLBRP)
  library(JABBA3)
  library(FishLife)
  library(ggplot2)}))


## ----folders, message=FALSE, warning=FALSE-------------------------------------------------
stock_lab=c(
  "bsh-iotc" = "Indian Ocean",
  "bsh-natl" = "North Atlantic",
  "bsh-satl" = "South Atlantic")
lab_stock<-function(x)
  ifelse(x %in% names(stock_lab), unname(stock_lab[x]), as.character(x))

pal=c(
  navy = "#1b4f72", rust = "#b03a2e",
  orange = "#d4762c", green = "#1a7a4c")

theme_om<-function() {
  theme_bw(base_size = 12) +
    theme(
      legend.position = "bottom",
      legend.title = element_blank(),
      strip.background = element_rect(fill = "grey95", colour = NA),
      panel.grid.minor = element_blank(),
      plot.title = element_text(face = "bold", size = 12))
}


## ----traits--------------------------------------------------------------------------------

trait_nm=c(
  "linf", "k", "winf", "amax", "amat", "m", "l50", "temperature",
  "lnvar", "rho", "lnmasps", "lnmargsd", "s", "logits", "fmsym",
  "fmsy", "lnr", "r", "lhg", "g")
log_trait=c("linf", "k", "winf", "amax", "amat", "m", "l50", "fmsy")

# FishBase_and_RAM: Search_species() expects an older rfishbase table.
db=FishLife::FishBase_and_RAM
taxon="Elasmobranchii_Carcharhiniformes_Carcharhinidae_Prionace_glauca"
row=match(taxon, db$ParentChild_gz[, "ChildName"])
if (is.na(row)) stop("Prionace glauca was not found in FishLife")

mu=db$beta_gv[row, ]
names(mu)=trait_nm
cov=db$Cov_gvv[row, , ]
dimnames(cov)=list(trait_nm, trait_nm)

natural=mu
natural[log_trait]=exp(mu[log_trait])

knitr::kable(
  data.frame(
    Trait = c("Linf (cm)", "k", "L50 (cm)", "Age at maturity", "M",
              "Steepness", "r", "Fmsy"),
    Value = round(c(
      natural["linf"], natural["k"], natural["l50"], natural["amat"],
      natural["m"], natural["s"], natural["r"], natural["fmsy"]), 3)),
  align = "lr", col.names = c("Trait", "FishLife mean"))


## ----flife---------------------------------------------------------------------------------
t0_l50<-function(amat, L50, linf, k)
  amat + log(1 - L50 / linf) / k

lw_a<-function(winf, linf)
  unname(winf) / unname(linf)^3

# Plain names: jb3_leslie and jb3_asem_prior break when a trait still carries a dimname.
lh_params<-function(linf, k, t0, M, L50, a, h, amax = NULL) {
  v=c(
    linf = unname(linf), k = unname(k), t0 = unname(t0), M = unname(M),
    L50 = unname(L50), L95 = unname(L50) + 0.1 * unname(linf),
    a = unname(a), b = 3, s = unname(h))
  if (!is.null(amax))
    v=c(v, amax = unname(amax))
  v
}

linf=unname(natural["linf"])
k=unname(natural["k"])
L50=unname(natural["l50"])
amat=unname(natural["amat"])
h=unname(natural["s"])
winf=unname(natural["winf"])
t0=t0_l50(amat, L50, linf, k)
a=lw_a(winf, linf)

par=lhPar(FLPar(linf = linf, k = k, t0 = t0, l50 = L50, s = h, a = a, b = 3))
eq=brp(lhEql(
  par,
  m = unname(natural["m"]),
  range = c(min = 0, max = 30, minfbar = 1, maxfbar = 20, plusgroup = 30)))

age=0:30
growth=data.frame(
  age = age,
  length = c(vonB(FLQuant(age, dimnames = list(age = age)), par)))

knitr::kable(
  data.frame(
    Item = c("t0", "a50", "FLife Fmsy", "FishLife Fmsy"),
    Value = round(c(
      c(par["t0"]), c(par["a50"]),
      c(refpts(eq)["msy", "harvest"]), unname(natural["fmsy"])), 3)),
  align = "lr", col.names = c("Item", "Value"))


## ----growth--------------------------------------------------------------------------------
ggplot(growth, aes(age, length)) +
  geom_line(linewidth = 0.8, colour = pal[["navy"]]) +
  geom_hline(yintercept = L50, linetype = "dashed", colour = pal[["rust"]]) +
  labs(title = "von Bertalanffy growth",
       subtitle = "Dashed line: FishLife length at 50% maturity",
       x = "Age", y = "Length (cm)") +
  theme_om()


## ----draws---------------------------------------------------------------------------------
use=c("linf", "k", "winf", "m", "l50", "amat", "s")
set.seed(1)
mvn=MASS::mvrnorm(400, mu[use], cov[use, use])

one_draw<-function(d) {
  linf=unname(exp(d["linf"]))
  k=unname(exp(d["k"]))
  L50=unname(exp(d["l50"]))
  h=unname(d["s"])
  if (!is.finite(L50) || L50 >= 0.9 * linf || h < 0.21 || h > 0.95)
    return(NULL)
  t0=t0_l50(unname(exp(d["amat"])), L50, linf, k)
  if (!is.finite(t0)) return(NULL)
  lh=lh_params(
    linf, k, t0, M = exp(d["m"]), L50 = L50,
    a = lw_a(exp(d["winf"]), linf), h = h, amax = 40)
  pr=tryCatch(
    jb3_asem_prior(
      lh,
      selpar = c(SL50 = L50, SL95 = L50 + 0.15 * linf),
      nsim = 1, state = "EB"),
    error = function(e) NULL)
  if (is.null(pr)) return(NULL)
  data.frame(Hmsy = pr$draws$Hmsy, BmsyK = pr$BmsyK, Fmsy = pr$draws$Fmsy)
}

sim=do.call(rbind, lapply(seq_len(nrow(mvn)), function(i) one_draw(mvn[i, ])))

bmsyk=median(sim$BmsyK)
shape=jb3_model(shape = "pella", BmsyK = bmsyk)
sim$r=sim$Hmsy * shape$m
r_med=median(sim$r)
r_sd=sd(log(sim$r))

model=jb3_model(shape = "pella", BmsyK = bmsyk, start = "index")
prior=jb3_priors(
  r = c(r_med, r_sd),
  K = "half8",
  sdb = "fishlife")

leslie_r=unname(jb3_leslie(lh_params(
  linf, k, t0, M = natural["m"], L50 = L50, a = a, h = h))["r"])

knitr::kable(
  data.frame(
    Item = c("Draws kept", "Leslie r at the FishLife mean", "JABBA r", "log-SD of r",
             "Bmsy/K", "Pella m", "K prior"),
    Value = c(
      nrow(sim),
      sprintf("%.3f", leslie_r),
      sprintf("%.3f", r_med),
      sprintf("%.3f", r_sd),
      sprintf("%.3f", bmsyk),
      sprintf("%.3f", shape$m),
      "half8")),
  align = "lr", col.names = c("Item", "Value"))


## ----r-plot--------------------------------------------------------------------------------
# Same array product as 04_jabba.Rmd. ebiomass() is NaN on an FLBRP at F = 0.
eb_curve<-function(eql) {
  sel=c(landings.sel(eql))
  sel=sel / max(sel)
  n=stock.n(eql)@.Data[, , 1, 1, 1, 1]
  data.frame(
    f = c(fbar(eql)),
    eb = as.numeric(colSums(n * c(catch.wt(eql)) * sel)))
}

pella_r<-function(eql) {
  curve=eb_curve(eql)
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

om_r<-function(id) {
  path=file.path("../om", paste0(id, ".rds"))
  if (!file.exists(path)) return(NULL)
  pella_r(readRDS(path)$eql)$r
}

marks=do.call(rbind, lapply(names(stock_lab), function(id) {
  r=om_r(id)
  if (is.null(r)) return(NULL)
  data.frame(stock = lab_stock(id), r = r)
}))

p=ggplot(sim, aes(r)) +
  geom_histogram(bins = 30, fill = pal[["navy"]], alpha = 0.85, colour = "white") +
  geom_vline(xintercept = r_med, linewidth = 0.6) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = "Life-history r prior",
       subtitle = "Dashed lines: r from each operating-model equilibrium",
       x = "r", y = "Draws") +
  theme_om()
if (NROW(marks) > 0)
  p=p +
    geom_vline(data = marks, aes(xintercept = r, colour = stock),
               linewidth = 0.7, linetype = "dashed") +
    scale_colour_manual(values = c(
      "Indian Ocean" = pal[["orange"]],
      "North Atlantic" = pal[["green"]],
      "South Atlantic" = pal[["rust"]]))
p


## ----save----------------------------------------------------------------------------------
dir.create("../data", showWarnings = FALSE)
saveRDS(
  list(
    species = "Prionace glauca",
    r = c(median = r_med, log.sd = r_sd),
    BmsyK = bmsyk,
    model = model,
    prior = prior,
    draws = sim),
  "../data/bsh-lh-prior.rds")

