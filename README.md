# IWT course

Attendee materials for the IOTC managers and scientists courses. The worked example is blue shark: read a fitted SS3 assessment, condition an operating model, then fit JABBA3 and FLicc and put the result on a Kobe plot.

| | |
|:---|:---|
| [Timetable](timetable.md) | Five days: managers, then scientists |
| [Tutorial](tutorial.md) | Operating model, then a simulated length fit |
| [References](references.md) | Software and papers |
| [Outline](course-outline.md) | Aims and the IOTC shark summaries |
| [Case studies](casestudies-iotc.md) | Stocks used in class |
| [VoI / VoC framework](docs/hierarchical-framework-voi-voc.md) | Data tiers, value of information, and value of control |

## Getting started

1. Install R 4.6 and RStudio.
   - Windows: nothing else is needed; the course packages are bundled as binaries.
   - macOS: also install the Xcode command line tools (`xcode-select --install`) and GSL (`brew install gsl`).
   - Linux: also install a compiler and GSL (on Ubuntu, `sudo apt install build-essential libgsl-dev`).
2. Clone or download this repository and open `IWT-Course.Rproj`.
3. Install the packages once, from the R console:

   ```r
   source("scripts/pkgs.R")
   ```

   It ends with "All course packages are installed." On macOS and Linux it builds six packages from GitHub, which takes a few minutes.

   No internet (Windows, R 4.6 only): download `iwt-offline-win-r4.6.zip` from the [offline release](https://github.com/laurieKell/IWT-Course/releases/tag/v1.0-offline) and unzip it inside the `IWT-Course` folder, so that `IWT-Course/offline/` exists. Then run `source("scripts/pkgs.R")` as above; it installs everything from `offline/` and ends with "All course packages are installed (offline)."

   Windows, one step (PowerShell option): put these in one folder, for example a USB stick: `scripts/install-windows.ps1`, `scripts/install-windows.cmd`, `R-4.6.x-win.exe`, `RStudio-*.exe`, the course ZIP (`IWT-Course-*.zip`) and `iwt-offline-win-r4.6.zip`. Double-click `install-windows.cmd`. It installs R and RStudio if they are missing, unzips the course to `Documents\IWT-Course`, unpacks the offline bundle and runs `scripts/pkgs.R`, with no internet. Options, passed after the file name in a PowerShell window: `-Online` (packages from the internet, and downloads any missing installer), `-Dest <folder>`, `-SkipRStudio`, and `-DryRun` (report the steps without installing anything). Run from inside a cloned repo, it uses that folder instead of unzipping.
4. Knit the notebooks in `Rmd/` in numbered order. From that folder the data path is `../data/<stock>`.

   To knit every notebook in one go (HTML under `docs/knit-check/`, with a pass/fail summary):

   ```r
   source("scripts/knit-all.R")
   ```

   Or from a terminal at the project folder: `Rscript scripts/knit-all.R`. Pass notebook basenames to limit the run, e.g. `Rscript scripts/knit-all.R 04_jabba 05_flicc-sim`. Needs pandoc (RStudio’s bundled copy is fine).

Run `01_ss-out` first. It reads each stock's `Report.sso` and writes the `RData/` extract (`stk`, `u`, `kb`, `crv`, `lns`, `meta`, `srr`) that the later notebooks read. `02_cond-om` then writes the operating models to `om/`, which `03`, `04`, `06` and `08` read.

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

| Notebook | What it does |
|:---|:---|
| [01_ss-out](Rmd/01_ss-out.Rmd) | Read a fitted SS3 folder and save the extracts |
| [02_cond-om](Rmd/02_cond-om.Rmd) | Condition the blue shark operating models |
| [03_bsh-prior](Rmd/03_bsh-prior.Rmd) | Life-history prior for \(r\) |
| [04_jabba](Rmd/04_jabba.Rmd) | JABBA3 with priors from the operating-model equilibrium |
| [05_flicc-sim](Rmd/05_flicc-sim.Rmd) | Simulate lengths and fit FLicc |
| [05.1_flicc-bsh-io](Rmd/05.1_flicc-bsh-io.Rmd) | FLicc on Indian Ocean blue shark lengths |
| [06_diags](Rmd/06_diags.Rmd) | Index residuals and process deviations |
| [06.1_diags-3strands](Rmd/06.1_diags-3strands.Rmd) | Three-strand diagnostic checklist |
| [06.2_diags-peelback](Rmd/06.2_diags-peelback.Rmd) | Retrospective, hindcast, and backtest |
| [07_advice](Rmd/07_advice.Rmd) | Kobe status, phase plot, catch relative to MSY |
| [07.1_kobe-bsh-io](Rmd/07.1_kobe-bsh-io.Rmd) | MVLN cloud, JABBA Kobe, Kobe II strategy matrix |
| [07.2_forecast-mvln-bsh-io](Rmd/07.2_forecast-mvln-bsh-io.Rmd) | Projections at \(F = 0\) and \(F = F_{MSY}\) |
| [08_scenarios](Rmd/08_scenarios.Rmd) | Indian Ocean, North Atlantic, and South Atlantic |
| [09_jabba-len](Rmd/09_jabba-len.Rmd) | JABBA3 selectivity from the simulated lengths |
| [10_lh-indonesia](Rmd/10_lh-indonesia.Rmd) | Indonesian sharks and rays: FishLife priors, size limits, rebuilding |

`07.1` and `07.2` use the Indian Ocean extract, `data/bsh-iotc`.
`10` reads `data/indonesia/elasmo.csv` and `elasmo_data.csv`.
