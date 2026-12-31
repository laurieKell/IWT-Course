# Write the example data in mystock/example/ from the course operating model.
# Run from the project folder, after 02.0_cond-om. The CSVs are in the repo, so
# attendees do not need this script.

suppressPackageStartupMessages({
  library(FLCore)
  library(FLife)
  library(FLBRP)
  library(FLasher)
  library(FLRebuild)
})
out <- "mystock/example"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
put <- function(x, file) write.csv(x, file.path(out, file), row.names = FALSE, na = "")

om <- readRDS("om/bsh-natl-matsel-rand.rds")
stk <- om$stk
catch.n(stk)[is.na(catch.n(stk))] <- 0
years <- as.numeric(dimnames(stk)$year)
age <- as.numeric(dimnames(stk)$age)
eb <- c(FLRebuild::ebiomass(FLCore::simplify(stk)))

# Catch, and two indices of exploitable biomass with lognormal error
set.seed(2027)
put(data.frame(year = years, catch = round(c(catch(stk)))), "catch.csv")
obs <- function(yrs, sd, q)
  ifelse(years %in% yrs, round(q * eb * rlnorm(length(eb), 0, sd), 3), NA)
idx <- data.frame(year = years,
                  longline = obs(1990:2021, 0.20, 1e-5), longline_se = 0.20,
                  survey = obs(2005:2021, 0.30, 3e-6), survey_se = 0.30)
put(idx[idx$year >= 1990, ], "index.csv")

# Growth from weight at age; lengths drawn from the catch at age
a <- 3.1841e-6
b <- 3.1313
cf <- coef(nls(data ~ linf * (1 - exp(-k * (age - t0))),
               data = as.data.frame(wt2len(stock.wt(stk), FLPar(a = a, b = b))),
               start = list(linf = 300, k = 0.13, t0 = -1.9)))
alk <- invALK(params = cf, model = vonbert, age = age, lmax = 1.2)
len <- lenSamples(catch.n(stk)[, as.character(2012:2021)], invALK = alk, n = 250)
len <- as.data.frame(group(len, sum, len = len - len %% 5))
put(data.frame(year = len$year, len = len$len, n = len$data)[len$data > 0, ], "lengths.csv")

M <- sum(m(stk) * catch.n(stk)) / sum(catch.n(stk))
a50 <- c(om$sr@params["a"]); b50 <- c(om$sr@params["b"]); spr0 <- c(om$sr@params["spr0"])
s0 <- a50 * spr0 - b50
h <- 0.2 * (b50 + s0) / (b50 + 0.2 * s0)
src <- "Course operating model"
put(data.frame(
  param = c("linf", "k", "t0", "M", "L50", "L95", "a", "b", "s", "amax", "SL50", "SL95"),
  value = c(round(cf[["linf"]], 1), signif(cf[["k"]], 3), round(cf[["t0"]], 2), signif(M, 3),
            200, 221, a, b, round(h, 2), 30, NA, NA),
  cv = c(0.05, "", "", 0.2, "", "", "", "", 0.1, "", "", ""),
  meaning = c("Asymptotic length (cm)", "Growth rate (per year)", "Age at length zero (years)",
              "Natural mortality (per year)", "Length at 50% maturity (cm)", "Length at 95% maturity (cm)",
              "Weight (kg) = a L^b", "Weight (kg) = a L^b", "Steepness of recruitment", "Maximum age (years)",
              "Length at 50% selection (cm)", "Length at 95% selection (cm)"),
  source = c(rep(src, 6), rep("Kohler et al. 1995", 2), rep(src, 2), rep("From your lengths; leave empty if unknown", 2))
), "lifehistory.csv")

bmsy <- c(pellatParams(refsEB(om$eql))["bmsy"])
fmsy <- c(pellatParams(refsEB(om$eql))["msy"]) / bmsy
cat("Truth in", max(years), "on exploitable biomass: B/BMSY", round(tail(eb, 1) / bmsy, 2),
    " H/HMSY", round(tail(c(catch(stk)) / eb, 1) / fmsy, 2), "\n")
