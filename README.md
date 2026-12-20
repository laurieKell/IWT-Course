# IWT course

Attendee materials for the IOTC managers and scientists courses. The worked example is blue shark: read a fitted SS3 assessment, condition an operating model, then fit JABBA3 and FLicc and put the result on a Kobe plot.

| | |
|:---|:---|
| [Timetable](sessions/timetable.md) | Five days: managers, then scientists |
| [Tutorial](sessions/tutorial.md) | Operating model, then a simulated length fit |
| [References](sessions/references.md) | Software and papers |
| [Case studies](sessions/casestudies-iotc.md) | Stocks used in class |
| [VoI / VoC framework](sessions/hierarchical-framework-voi-voc.md) | Data tiers, value of information, and value of control |
| [Offline bundle](sessions/offline-bundle.md) | Install packages on a Windows PC with no internet |

## Getting started

1. Install R 4.6 and RStudio.
   - Windows: the course packages are bundled as binaries. `04.1` also needs Rtools, because the JABBA3 NUTS fit compiles the model.
   - macOS: also install the Xcode command line tools (`xcode-select --install`) and GSL (`brew install gsl`).
   - Linux: also install a compiler and GSL (on Ubuntu, `sudo apt install build-essential libgsl-dev`).
2. Clone or download this repository and open `IWT-Course.Rproj`.
3. Install the packages once, from the R console:

   ```r
   source("scripts/pkgs.R")
   ```

   It ends with "All course packages are installed." On macOS and Linux it builds seven packages from GitHub, which takes a few minutes.

   No internet (Windows, R 4.6 only): see [Offline bundle](sessions/offline-bundle.md). Short version: download `iwt-offline-win-r4.6.zip` from the [offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline), unzip it inside the `IWT-Course` folder so that `IWT-Course/offline/` exists, then run `source("scripts/pkgs.R")`. It should end with "All course packages are installed (offline)." To build your own USB bundle (R, Rtools and RStudio installers, course files and packages, with a one-click `INSTALL.cmd`), double-click `scripts/make-bundle.cmd` (or run `source("scripts/make-offline-bundle.R")`); see the offline-bundle notes.
4. Run the course in this order, from the project folder.

   First the SS3 scripts. Knitting does not start SS3.

   ```r
   source("scripts/run-ss3.R")
   ```

   Or from a terminal: `Rscript scripts/run-ss3.R`. This runs `scripts/run-ss3-fwd.R` and then `scripts/run-mh-grid.R`. The constant-catch forecasts are written under `data/bsh-natl/fwd/`, and the `M` by `h` fits and forecasts under `data/bsh-natl/mh/`. A folder that already has `Report.sso` and `covar.sso` is skipped. The clone already contains those results, so this step finishes without calling `ss3.exe`. `07.3` reads the base forecasts. `07.6` reads the grid.

   Then knit the notebooks. `04.1` fits JABBA3 with NUTS and needs `tmbstan`; that fit is about 8 minutes on a fresh clone, because the cache is not in the repo. `01_ss-out` comes first. It reads each stock's `Report.sso` and writes the `RData/` extract that the later notebooks read: `metadata`, the entire results `report`, the length compositions `lenComp`, the data frames `cpue` and `kobe`, the production function `production`, and the `FLR` objects `flstock`, `flsr`, `lenObs` and `lenFit`. `02_cond-om` then writes the operating models to `om/`, which `03`, `04`, `06` and `08` read. `04.1` writes the JABBA3 fit that `07.3` and `07.4` read. From `Rmd/` the data path is `../data/<stock>`.

   Knit them one by one in numbered order, or knit every notebook in one go. `knit-all.R` uses course order, so `07_advice` runs before `07.1`. HTML goes under `sessions/knit-check/`, with a pass/fail summary:

   ```r
   source("scripts/knit-all.R")
   ```

   Or from a terminal: `Rscript scripts/knit-all.R`. Pass notebook basenames to limit the run, e.g. `Rscript scripts/knit-all.R 04_jabba 05_flicc-sim`. Needs pandoc (RStudio’s bundled copy is fine).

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
2. **`# Libraries and packages`**: the packages the notebook loads.
3. **`# Running this notebook`**: how to run it (`knit`, or extract the code with `knitr::purl` into `scripts/` and `source` it), that code is hidden until the `Code` or `show/hide` tab is clicked, that folders sit one level under the project folder so paths such as `../data` and `../om` work, and what the notebook reads and writes under `data/` and `om/`.
4. **The analysis**, with any block you are meant to change (marked `Change this block`) near the top.

The sub-documents (`06.1` and `06.2`) say in the opening paragraph which notebook they belong to.

| Notebook | What it does |
|:---|:---|
| [01_ss-out](Rmd/01_ss-out.Rmd) | Read a fitted SS3 folder and save the extracts |
| [02_cond-om](Rmd/02_cond-om.Rmd) | Condition the blue shark operating models |
| [03_bsh-prior](Rmd/03_bsh-prior.Rmd) | Life-history prior for \(r\) |
| [04_jabba](Rmd/04_jabba.Rmd) | JABBA3 with priors from the operating-model equilibrium |
| [04.1_jabba-bsh-natl](Rmd/04.1_jabba-bsh-natl.Rmd) | Recreation of the ICCAT 2023 North Atlantic blue shark JABBA assessment from catch and CPUE |
| [05_flicc-sim](Rmd/05_flicc-sim.Rmd) | Simulate lengths and fit FLicc |
| [05.1_flicc-bsh-io](Rmd/05.1_flicc-bsh-io.Rmd) | FLicc on Indian Ocean blue shark lengths |
| [06_diags](Rmd/06_diags.Rmd) | Index residuals and process deviations |
| [06.1_diags-3strands](Rmd/06.1_diags-3strands.Rmd) | Three-strand diagnostic checklist |
| [06.2_diags-peelback](Rmd/06.2_diags-peelback.Rmd) | Retrospective, hindcast, and backtest |
| [07_advice](Rmd/07_advice.Rmd) | Kobe status, phase plot, catch relative to MSY |
| [07.1_kobe-bsh-io](Rmd/07.1_kobe-bsh-io.Rmd) | MVLN cloud, JABBA Kobe, Kobe II strategy matrix |
| [07.2_forecast-mvln-bsh-io](Rmd/07.2_forecast-mvln-bsh-io.Rmd) | Projections at \(F = 0\) and \(F = F_{MSY}\) |
| [07.3_kobe-bsh-pooled](Rmd/07.3_kobe-bsh-pooled.Rmd) | North Atlantic Kobe II matrix pooling the SS3 and JABBA3 models (SS3 constant-catch forecasts from `scripts/run-ss3-fwd.R`, JABBA3 from `04.1`) |
| [07.4_kobe-bsh-natl](Rmd/07.4_kobe-bsh-natl.Rmd) | North Atlantic SS3 and JABBA3 on the same Kobe plots; SSB vs exploitable biomass |
| [07.5_kobePhase](Rmd/07.5_kobePhase.Rmd) | Kobe and Majuro phase plots with MVLN marginals, and production functions for each BSH assessment |
| [07.6_mh-grid](Rmd/07.6_mh-grid.Rmd) | M by h grid: production and Kobe plots, forecasts, and Kobe II matrix (SS3 runs from `scripts/run-mh-grid.R`) |
| [08_scenarios](Rmd/08_scenarios.Rmd) | Indian Ocean, North Atlantic, and South Atlantic |
| [09_jabba-len](Rmd/09_jabba-len.Rmd) | JABBA3 selectivity from the simulated lengths |
| [10_lh-indonesia](Rmd/10_lh-indonesia.Rmd) | Indonesian sharks and rays: FishLife priors, size limits, rebuilding |

`07.1` and `07.2` use the Indian Ocean extract, `data/bsh-iotc`.
`10` reads `data/indonesia/elasmo.csv` and `elasmo_data.csv`.
