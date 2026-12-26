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
- Spawning biomass and exploitable biomass are in tonnes. Exploitable biomass is `icesdata::ebiomass`: numbers times catch weight times selectivity. Each ocean keeps its own vertical scale.
- Steepness is printed from the SS3 stock-recruit parameters. It is not estimated.

The conditioning step fixes that steepness and the unfished spawners per recruit, and estimates virgin biomass with `fmle` on a Beverton-Holt curve in steepness form (`bevholtSV`). `ab()` rewrites the curve as \(a\) and \(b\). `brp()` fills the equilibrium reference points.

Harvest at age is then replaced by one selection pattern for every year: mean catch selectivity times the annual mean \(F\). `ffwd` replays that \(F\) from the second year, with recruitment deviances `exp(residuals)`. On the comparison figure, Assessment is the stock and Replay is that projection. The panels are recruitment, spawning biomass, exploitable biomass, catch, and mean \(F\).

Each stock is saved as `om/<stock>.rds`, a list of three objects.

| Object | What it is |
|:---|:---|
| `stk` | The stock with constant selectivity |
| `eql` | Equilibrium reference points (`FLBRP` after `brp()`) |
| `sr` | Beverton-Holt `FLSR` in \(a\), \(b\) form |

`04.0_jabba.Rmd` reads these files. Its priors for \(r\), \(K\), and \(B_{MSY}/K\) come from exploitable biomass on `eql`, not from spawning biomass.

## 2. Simulate lengths and run FLicc

`05` builds one stock with `simFishery()` (seed 5) from `methods/sim-fishery.R` and does not open `data/` or `om/`. `09.0_jabba-len.Rmd` sources the same file.

Growth is von Bertalanffy: \(L_\infty = 80\) cm, \(k = 0.25\), \(t_0 = -0.1\). Natural mortality is 0.30. Maturity is logistic at 45 and 52 cm. Weight is \(10^{-5} L^{3}\). Steepness is 0.75. Selectivity is logistic at 35 and 46 cm. Length at age has CV 0.10. Ages run from 0 to 15, with a plus group.

`vonB` gives mean length at age. `invALK` spreads each age across length bins. Selectivity is applied at length, catch at age is Baranov, and recruitment is Beverton-Holt. Apical \(F\) rises from 0.10 to 0.45 over 1990–2004 and then stays at 0.45, so the length samples are an equilibrium catch. Each year 2016–2020 is a multinomial sample of 500 fish.

FLicc is then fitted with life history held at those values. Selectivity is logistic. The observation model is Dirichlet-multinomial. The call is one Newton step and one start (`newton = 1`, `n_restart = 1`).

The notebook plots the length frequencies, the fitted lengths, and the selectivity curve. The tables set the simulated selectivity, \(F\), and SPR next to the estimates. A run of this script recovered:

| Parameter | Simulated | Estimated |
|:---|---:|---:|
| SL50 (cm) | 35 | 34.1 |
| SL95 (cm) | 46 | 44.3 |
| \(F\) (2016–2020) | 0.45 | 0.36–0.38 |
| SPR | 0.22 | 0.24–0.25 |

Life history was not estimated. A miss on \(L_\infty\), \(k\), or \(M\) would move these columns. The blue shark length fit, which uses the SS3 compositions rather than this simulation, is `05.1_flicc-bsh-io.Rmd`.

## 3. What to take away

The operating model is the assessment, rewritten so selectivity is constant and the stock-recruit curve is Beverton-Holt with the assessment steepness. The replay figure is the check that this rewrite still tracks recruitment, biomass, catch, and \(F\).

The length exercise is the same idea on a population you simulated. FLicc should return a selectivity close to 35 and 46 cm and an SPR close to the equilibrium value. `09.0_jabba-len.Rmd` takes the same length sample, turns it into a logistic selectivity with `jb3_selex()`, and fits a surplus-production model. That fit is on a different scale: it does not use the length composition as a likelihood.
