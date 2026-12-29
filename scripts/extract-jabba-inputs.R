# Extract JABBA3 inputs from an operating model.
# Run from the project folder: source("scripts/extract-jabba-inputs.R")
# Reads om/<stock>.rds (written by Rmd/02.0_cond-om.Rmd) and writes
# data/<stock>/jabba_inputs.rds, a list of data.frames: data, priors and robustness.
# The calculation and the prior CVs follow Rmd/04.0_jabba.Rmd.

suppressPackageStartupMessages(suppressWarnings({
  library(FLCore)
  library(FLBRP)
  library(FLasher)
  library(JABBA3)
}))
invisible(suppressWarnings(loadNamespace("icesdata")))

stockId = "bsh-iotc"
omFile = file.path("om", paste0(stockId, ".rds"))
outFile = file.path("data", stockId, "jabba_inputs.rds")
if (!file.exists(omFile))
  stop("Missing ", omFile, ". Knit Rmd/02.0_cond-om.Rmd first.")

om = readRDS(omFile)
eql = om$eql

# Catch and exploitable biomass. Exploitable biomass is the abundance index.
stk = FLCore::simplify(om$stk)
mf = model.frame(
  FLQuants(catch = catch(stk), index = icesdata::ebiomass(stk)),
  drop = TRUE)
data = data.frame(year = mf$year, catch = mf$catch, index = mf$index, se = 0.2)

# ebiomass() is NaN on an FLBRP at F = 0, so exploitable biomass
# is numbers times catch weight times selectivity on the F grid.
sel = c(landings.sel(eql))
sel = sel / max(sel)
n = stock.n(eql)@.Data[, , 1, 1, 1, 1]
curve = data.frame(
  f = c(fbar(eql)),
  eb = as.numeric(colSums(n * c(catch.wt(eql)) * sel)))
rp = refpts(eql)
fmsy = c(rp["msy", "harvest"])
msy = c(rp["msy", "yield"])
K = curve$eb[which.min(curve$f)]
ebmsy = curve$eb[which.min(abs(curve$f - fmsy))]
BmsyK = ebmsy / K
r = as.numeric(jb3_fmsy2r(msy / ebmsy, BmsyK = BmsyK, shape = "pella"))
B1K = data$index[which.min(data$year)] / K

cv = c(0.25, 1, 0.25, NA)
priors = data.frame(
  param = c("r", "K", "bkinit", "BmsyK"),
  value = c(r, K, B1K, BmsyK),
  cv = cv,
  logSd = sqrt(log(1 + cv^2)))

prior = function(k) unlist(priors[priors$param == k, c("value", "logSd")], use.names = FALSE)
fitJabba = function(d) {
  dat = jb3_data(d[c("year", "catch")], d[c("year", "index")],
                 data.frame(year = d$year, index = d$se), stock = stockId)
  pr = jb3_priors(dat, r = prior("r"), K = prior("K"), bkinit = prior("bkinit"),
                  sdb = "igamma", igamma = c(4, 0.01))
  mod = jb3_model(shape = "pella", BmsyK = prior("BmsyK")[1], start = "index")
  suppressWarnings(jabba3(dat, pr, mod, ndraws = 0, osa = FALSE, se = FALSE, nstart = 1))
}

# Robustness: the same JABBA advice rule on alternative operating models.
a = c(params(om$sr)["a"]); b = c(params(om$sr)["b"]); s0 = c(params(om$sr)["spr0"])
R0 = a - b / s0
h = a * s0 / (a * s0 + 4 * b)
bevholt = function(R0, h) c(a = 4 * h * R0 / (5 * h - 1), b = s0 * R0 * (1 - h) / (5 * h - 1))
alternatives = list(
  "Base" = bevholt(R0, h),
  "Lower steepness (0.6)" = bevholt(R0, 0.6),
  "Recruitment 25% lower" = bevholt(0.75 * R0, h))

years = max(data$year) + 1:30
B0 = c(rp["virgin", "ssb"])

closedLoop = function(name) {
  d = data
  # Name the model explicitly; fwd() otherwise recruits at the asymptote a.
  sr = list(model = "bevholt", params = FLPar(alternatives[[name]]))
  stk = stf(om$stk, length(years), wts.nyears = 1)
  for (y in years) {
    if ((y - years[1]) %% 3 == 0) {
      fit = fitJabba(d)
      B = tail(fit$ts$est[fit$ts$quant == "B"], 1)
      bb = tail(fit$ts$est[fit$ts$quant == "B/Bmsy"], 1)
      # 40% of Fmsy, reduced linearly to zero between B/Bmsy 1 and 0.3.
      H = 0.4 * fit$refpts["Fmsy", "est"] * min(1, max(0, (bb - 0.3) / 0.7))
      last = tail(d$catch, 1)
      C = min(max(H * B, 0.8 * last), 1.2 * last)
    }
    ctrl = fwdControl(data.frame(year = y, quant = "catch", value = C))
    stk = suppressWarnings(fwd(stk, control = ctrl, sr = sr))
    eb = c(icesdata::ebiomass(stk)[, ac(y)])
    d = rbind(d, data.frame(
      year = y, catch = c(catch(stk)[, ac(y)]),
      index = eb, se = 0.2))
  }
  data.frame(om = name, year = years,
             catch = c(catch(stk)[, ac(years)]),
             ssbB0 = c(ssb(stk)[, ac(years)]) / B0)
}

robustness = do.call(rbind, lapply(names(alternatives), closedLoop))

jabbaInputs = list(stock = stockId, data = data, priors = priors, robustness = robustness)
saveRDS(jabbaInputs, outFile)

print(head(data))
print(priors)
