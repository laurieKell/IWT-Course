# IWT course

Attendee materials for the IOTC managers and scientists courses. The worked example is blue shark: read a fitted SS3 assessment, condition an operating model, then fit JABBA3 and FLicc and put the result on a Kobe plot.

| | |
|:---|:---|
| [Timetable](sessions/timetable.md) | Sessions that can be slotted into the host course, with one five-day layout |
| [Tutorial](sessions/notes/tutorial.md) | Operating model, then a simulated length fit |
| [Running the notebooks](sessions/notes/running-notebooks.md) | Knit, purl, hidden code, and folder paths |
| [Notebook 01 handout](sessions/notes/ss3-extracts.md) | Run `01`, what it extracts, and which notebooks read each file |
| [Simple examples](examples/README.md) | Short Rmds that purl to adaptable R scripts |
| [Your own stock](mystock/README.md) | What to collect before the course, then six steps from data to advice in one report |
| [References](sessions/references.md) | Software and papers |
| [`references.bib`](references.bib) | Shared BibTeX file cited by the notebooks |
| [Case studies](sessions/notes/casestudies-iotc.md) | Stocks used in class |
| [VoI / VoC framework](sessions/notes/hierarchical-framework-voi-voc.md) | Data tiers, value of information, and value of control |
| [Install the course](sessions/notes/install.md) | Attendees: install from a USB stick or the internet, then check it works |
| [Offline bundle](sessions/notes/offline-bundle.md) | Course team: build the USB bundle, and test it on a Windows PC with no internet |
| [Manager slides](sessions/timetable.md#manager-sessions) | Executive summaries, Kobe, CITES and IUCN, ERA/PSA, risk, MCS |
| [What-if apps](shiny/README.md) | One Shiny app per manager question. From the project folder, `shiny::runApp("shiny/catch-options")` |
| [Scientist slides](sessions/timetable.md#scientist-sessions) | Kobe framework, stock assessment, life history, operating model, JABBA, FLicc, diagnostics, oceans, forecasts |
| [Joint cases slides](sessions/slides/joint/D5_01_Joint.Rmd) | Own cases, transfer, and the expectations check |
| [Kobe framework slides](sessions/slides/scientists/S1_01_KobeFramework.Rmd) | Scientists: introduce the advice problem, then IOTC blue shark Kobe advice |
| [Stock assessment slides](sessions/slides/scientists/S1_02_StockAssessment.Rmd) | Scientists: data-rich stock assessment, and how the course uses it |
| [Life history slides](sessions/slides/scientists/S1_03_LifeHistory.Rmd) | Scientists: data-limited life history, traits, priors, ERA/PSA, size limits |
| [Prior app](shiny/prior/app.R) | Scientists: FishLife \(r\) and \(F_{MSY}\) interval. Reads `data/lhs.RData`; see [what-if apps](shiny/README.md) |
| [Operating model slides](sessions/slides/scientists/S1_04_OperatingModel.Rmd) | Scientists: condition an SS3 assessment into an OM |
| [JABBA slides](sessions/slides/scientists/S2_01_JABBA.Rmd) | Scientists: JABBA3 fit, diagnostics, status, and OM check |
| [FLicc slides](sessions/slides/scientists/S2_02_FLicc.Rmd) | Scientists: length compositions, F, and SPR |
| [Forecast slides](sessions/slides/scientists/S4_01_Forecasts.Rmd) | Scientists: status uncertainty, projections, and the Kobe II matrix |

## Getting started

Attendees: follow [Install the course](sessions/notes/install.md). The steps below give the detail.

1. Install R 4.6 and RStudio.
   - Windows: the course packages are bundled as binaries. `04.1` also needs Rtools, because the JABBA3 NUTS fit compiles the model.
   - macOS: also install the Xcode command line tools (`xcode-select --install`) and GSL (`brew install gsl`).
   - Linux: also install a compiler and GSL (on Ubuntu, `sudo apt install build-essential libgsl-dev`).
2. Clone or download this repository and open `IWT-Course.Rproj`.
3. Install the packages once, from the R console:

   ```r
   source("scripts/pkgs.R")
   ```

   It ends with "All course packages are installed." On macOS and Linux it builds seven packages from GitHub, which takes a few minutes. Notebooks only load packages; if one is missing they stop and point back to `source("scripts/pkgs.R")`.

   No internet (Windows, R 4.6 only): see [Offline bundle](sessions/notes/offline-bundle.md). Short version: download `iwt-offline-win-r4.6.zip` from the [offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline), unzip it inside the `IWT-Course` folder so that `IWT-Course/offline/` exists, then run `source("scripts/pkgs.R")`. It should end with "All course packages are installed (offline)." To build your own USB bundle (R, Rtools and RStudio installers, course files and packages, with a one-click `INSTALL.cmd`), double-click `scripts/make-bundle.cmd` (or run `source("scripts/make-offline-bundle.R")`); see the offline-bundle notes.
4. Run the course in this order, from the project folder.

   First the SS3 scripts. Knitting does not start SS3.

   ```r
   source("scripts/run-ss3.R")
   ```

   Or from a terminal: `Rscript scripts/run-ss3.R`. This runs `scripts/run-ss3-fwd.R` and then `scripts/run-mh-grid.R`. The constant-catch forecasts are written under `data/bsh-natl/fwd/`, and the `M` by `h` fits and forecasts under `data/bsh-natl/mh/`. A folder that already has `Report.sso` and `covar.sso` is skipped. The clone already contains those results, so this step finishes without calling `ss3.exe`. `07.3` reads the base forecasts. `07.6` reads the grid. Indian Ocean constant-catch forecasts are `scripts/run-iotc-fwd.R`; they write `data/bsh-iotc/fwd/` and `data/bsh-iotc/RData/kobe2iotc.rds`. Session figures for IOTC are `scripts/export-iotc-figs.R` after `01.0_ss-out`. The strategy matrix uses IOTC-2025-SC28-ES17, Table 3.

   Then knit the notebooks. `04.1` fits JABBA3 with NUTS and needs `tmbstan`; that fit is about 8 minutes on a fresh clone, because the cache is not in the repo. `01.0_ss-out` comes first. It reads each stock's `Report.sso` and writes the `RData/` extract that the later notebooks read: `metadata`, the entire results `report`, the length compositions `lenComp`, the series `cpue` and `kobe`, `majuro`, the phase object `kobePhase`, the production function `production`, and the `FLR` objects `flstock`, `flsr`, `lenObs` and `lenFit`. The notebook reads each report with `r4ss` and writes one `.rds` file per object. `02.0_cond-om` then writes the operating models to `om/`, which `03.2`, `04`, `06` and `08` read. `04.1` writes the JABBA3 fit that `07.3`, `07.4` and `07.7` read. `07.1` writes the JABBA Kobe II matrices `kobe2jabba`. `07.3` writes the pooled matrix `kobe2`. `07.6` writes the grid matrix `kobe2mh`. From `Rmd/` the data path is `../data/<stock>`.

   Knit them one by one in numbered order, or knit every notebook in one go. `knit-all.R` uses course order, so `07.0_advice` runs before `07.1`. HTML goes under `Rmd/`, with a pass/fail summary:

   ```r
   source("scripts/knit-all.R")
   ```

   Or from a terminal: `Rscript scripts/knit-all.R`. Pass notebook basenames to limit the run, e.g. `Rscript scripts/knit-all.R 04.0_jabba 05.0_flicc-sim`. Needs pandoc (RStudio’s bundled copy is fine).

`renv.lock` records the exact package versions used to test the course, for anyone who prefers `renv::restore()`.

| Stock id | Stock |
|:---|:---|
| `bsh-iotc` | Indian Ocean blue shark |
| `bsh-natl` | North Atlantic blue shark |
| `bsh-satl` | South Atlantic blue shark |
| `sma-natl` | North Atlantic shortfin mako |
| `sma-satl` | South Atlantic shortfin mako |

The class path uses blue shark. `01` also reads shortfin mako. Later notebooks leave mako out.

## Notebooks

All notebooks follow the same outline:

1. **Title and subtitle**, then a short opening paragraph: what the notebook does, what it reads or creates, and which notebooks use the results.
2. **`# Running`**: a link to [Running the notebooks](sessions/notes/running-notebooks.md), then what this notebook reads and writes.
3. **`## Libraries and packages`** and **`## Objects`**, under Running.
4. **The analysis**, with any block you are meant to change (marked `Change this block`) near the top.

The sub-documents (`03.1`, `03.2`, `03.3` and `06.1`) say in the opening paragraph which notebook they belong to.

Citations use the shared BibTeX file `references.bib`. In a notebook, write `@methot2013ss3` or `[@taylor2021r4ss]`. Knit the notebook to turn those keys into author–year citations and a References list. Add a new work to `references.bib` before citing it. The annotated course list is [References](sessions/references.md).

| Notebook | What it does |
|:---|:---|
| [01.0_ss-out](Rmd/01.0_ss-out.Rmd) | Read a fitted SS3 folder and save the extracts, including the Kobe and Majuro phase objects |
| [02.0_cond-om](Rmd/02.0_cond-om.Rmd) | Condition the blue shark operating models |
| [03.0_priors](Rmd/03.0_priors.Rmd) | Demographic and production rates, and how traits become a production prior |
| [03.1_lh-indonesia](Rmd/03.1_lh-indonesia.Rmd) | Comparison of life-history methods and the products they give for assessment and management |
| [03.2_bsh-prior](Rmd/03.2_bsh-prior.Rmd) | Data-rich comparison: blue shark demographic and production rates, and the operating model |
| [03.3_lh-scores](Rmd/03.3_lh-scores.Rmd) | Productivity score, length ratio, and what a change of method does to the rank and the prior |
| [04.0_jabba](Rmd/04.0_jabba.Rmd) | JABBA3 with priors from the operating-model equilibrium |
| [04.1_jabba-bsh-natl](Rmd/04.1_jabba-bsh-natl.Rmd) | Recreation of the ICCAT 2023 North Atlantic blue shark JABBA assessment from catch and CPUE |
| [05.0_flicc-sim](Rmd/05.0_flicc-sim.Rmd) | Simulate lengths and fit FLicc |
| [05.1_flicc-bsh-io](Rmd/05.1_flicc-bsh-io.Rmd) | FLicc on Indian Ocean blue shark lengths |
| [06.0_diags](Rmd/06.0_diags.Rmd) | Index residuals and process deviations |
| [06.1_diags-3strands](Rmd/06.1_diags-3strands.Rmd) | Three-strand diagnostic checklist, with the retrospective, hindcast and backtest |
| [07.0_advice](Rmd/07.0_advice.Rmd) | Kobe status, phase plot, catch relative to MSY |
| [07.1_kobe-bsh-io](Rmd/07.1_kobe-bsh-io.Rmd) | MVLN cloud, JABBA Kobe, projections at \(F = 0\) and \(F = F_{MSY}\), Kobe II strategy matrix |
| [07.3_kobe-bsh-pooled](Rmd/07.3_kobe-bsh-pooled.Rmd) | North Atlantic Kobe II matrix pooling the SS3 and JABBA3 models (SS3 constant-catch forecasts from `scripts/run-ss3-fwd.R`, JABBA3 from `04.1`) |
| [07.4_kobe-bsh-natl](Rmd/07.4_kobe-bsh-natl.Rmd) | North Atlantic SS3 and JABBA3 on the same Kobe plots; medians and tails |
| [07.5_kobe-phase](Rmd/07.5_kobe-phase.Rmd) | Kobe and Majuro phase plots from `kobePhase.rds`, with production functions for each BSH assessment |
| [07.6_mh-grid](Rmd/07.6_mh-grid.Rmd) | M by h grid: production and Kobe plots, forecasts, and Kobe II matrix (SS3 runs from `scripts/run-mh-grid.R`) |
| [07.7_ssb-eb-natl](Rmd/07.7_ssb-eb-natl.Rmd) | North Atlantic spawning, exploitable and total biomass from SS3, by age and through time |
| [08.0_scenarios](Rmd/08.0_scenarios.Rmd) | Indian Ocean, North Atlantic, and South Atlantic |
| [09.0_jabba-len](Rmd/09.0_jabba-len.Rmd) | JABBA3 selectivity from the simulated lengths |

`07.1` uses the Indian Ocean extract, `data/bsh-iotc`.
`03.1` reads `data/indonesia/elasmo.csv` and `elasmo_data.csv`, and writes `lh-traits.rds`. `03.3` reads that file and writes `lh-indonesia.rds`.
