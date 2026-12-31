# Tutorial: an operating model, then a length fit

Two notebooks. `02.0_cond-om.Rmd` turns the blue shark SS3 assessments into operating models. `05.0_flicc-sim.Rmd` simulates a length sample from a population you chose and fits FLicc to it. In both cases the truth is known before the simpler model is run.

Run them from `Rmd/` with Knit, or from `scripts/` after purling. Both directories sit under the project folder, so `../data` and `../om` resolve either way.

```r
# working directory: the project folder (IWT-Course)
knitr::purl("Rmd/02.0_cond-om.Rmd", output = "scripts/02.0_cond-om.R")
knitr::purl("Rmd/05.0_flicc-sim.Rmd", output = "scripts/05.0_flicc-sim.R")
```

```r
# working directory: scripts
source("02.0_cond-om.R")
source("05.0_flicc-sim.R")
```

`05` does not read the operating models. Run `02` first if you want the saved stocks; run `05` on its own if you only want the length exercise.

## 1. Condition the operating models

`02` reads `flstock.rds` and `flsr.rds` written by `01.0_ss-out.Rmd`. Shortfin mako is left out. The three blue shark stocks are Indian Ocean (`bsh-iotc`), North Atlantic (`bsh-natl`), and South Atlantic (`bsh-satl`).

Look at three figures before the fit.

- Selectivity is the mean catch selectivity by age. Maturity is scaled so its maximum is 1. The dashed curve is maturity.
- Spawning biomass and exploitable biomass are in tonnes. Exploitable biomass is `FLRebuild::ebiomass`: numbers times catch weight times selectivity. Each ocean keeps its own vertical scale.
- Steepness is printed from the SS3 stock-recruit parameters. It is not estimated.

The conditioning step fixes that steepness and the unfished spawners per recruit, and estimates virgin biomass with `fmle` on a Beverton-Holt curve in steepness form (`bevholtSV`). `ab()` rewrites the curve as \(a\) and \(b\). `brp()` fills the equilibrium reference points.

Harvest at age is then replaced by one selection pattern for every year: mean catch selectivity times the annual mean \(F\). `ffwd` replays that \(F\) from the second year, with recruitment deviances `exp(residuals)`. On the comparison figure, Assessment is the stock and Operating Model is that projection. The panels are recruitment, spawning biomass, exploitable biomass, catch, and mean \(F\).

Each stock is saved as `om/<stock>.rds`, a list of three objects.

| Object | What it is |
|:---|:---|
| `stk` | The stock with constant selectivity |
| `eql` | Equilibrium reference points (`FLBRP` after `brp()`) |
| `sr` | Beverton-Holt `FLSR` in \(a\), \(b\) form |

`04.0_jabba.Rmd` reads these files. Its priors for \(r\), \(K\), and \(B_{MSY}/K\) come from exploitable biomass on `eql`, not from spawning biomass.

## 2. Simulate lengths and run FLicc

`05` simulates length samples from two years, 1985 and 2025, with 200 fish in each. It does not open `data/` or `om/`. The simulator is in the notebook's appendix.

Growth is von Bertalanffy: \(L_\infty = 60\) cm and \(k = 0.2\). Natural mortality is 0.3, length at 50% maturity is 33 cm, and steepness is 0.75. Selectivity is logistic, with 50% selected at 28 cm. \(F\) is 0.06 in the early year and 0.45 now.

FLicc is fitted with life history held at those values and one logistic selectivity for both years. The likelihood is multinomial, and there is no random walk on \(F\).

| Year | True SPR | Estimated SPR | 95% interval |
|:---|---:|---:|:---|
| 1985 | 0.73 | 0.62 | 0.46–0.84 |
| 2025 | 0.18 | 0.23 | 0.17–0.30 |

The notebook then judges the fit by the three strands: convergence and residuals (internal), predicting the early lengths from the recent fit (external), and changing the assumptions and then the truth (robustness). It ends with the value of extra information. The blue shark length fit, which uses the SS3 compositions rather than this simulation, is `05.1_flicc-bsh-io.Rmd`.

## 3. What to take away

The operating model is the assessment, rewritten so selectivity is constant and the stock-recruit curve is Beverton-Holt with the assessment steepness. The comparison figure is the check that this rewrite still tracks recruitment, biomass, catch, and \(F\).

The length exercise is the same idea on a population you simulated. Both intervals contain the true SPR, but they assume the life history and selectivity are right. The robustness section shows how far the answer moves when they are not. `09.0_jabba-len.Rmd` simulates a different stock, turns its lengths into a logistic selectivity with `jb3_selex()`, and fits a surplus-production model. That fit does not use the length composition as a likelihood.
