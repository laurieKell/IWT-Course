# IWT Course

Attendee materials for the IOTC / IWT managers and scientists courses: case-study notes, SS3 operating-model inputs, extraction helpers, Shiny demos, and session packs around sharks and the Kobe advice framework.

Methods focus: **JABBA3** (biomass) and **FLicc** (length), with **SS3** as the data-rich “truth” (do not re-fit SS3 in class).

## Navigate

| Doc | What it is |
|:---|:---|
| [course-outline.md](course-outline.md) | Aims and case-study stock summaries |
| [timetable.md](timetable.md) | Day-by-day schedule (managers + scientists) |
| [casestudies-iotc.md](casestudies-iotc.md) | IOTC shark case-study notes |
| [Rmd/](Rmd/) | Worked notebooks (see below) |
| [data/](data/) | SS3 **input** files only (`control.ss`, `data.ss`, `forecast.ss`, `starter.ss`) |
| [scripts/](scripts/) | Installer and SS3 helpers |
| [shiny/](shiny/) | Interactive demos |
| [sessions/prior/](sessions/prior/) | Prior session slides (managers + scientists) |

## Getting started

1. Clone this repository and open `IWT-Course.Rproj` in RStudio.
2. Install packages once:
   ```r
   source("scripts/install-packages.R")
   ```
   or knit [Rmd/00_install-packages.Rmd](Rmd/00_install-packages.Rmd).
3. For SS3 extraction you need a **full fitted SS3 folder** with `Report.sso` (not shipped here). Point the marked block in [Rmd/01_ss3-oms.Rmd](Rmd/01_ss3-oms.Rmd) at that folder, or run:
   ```r
   source("scripts/read_ss3.R")
   ss <- read_ss3("path/to/ss3/folder")   # or several named dirs
   ```

## Notebooks (current)

| # | Notebook | Notes |
|:---|:---|:---|
| 00 | [00_install-packages.Rmd](Rmd/00_install-packages.Rmd) | CRAN, FLR, JABBA3, FLicc, r4ss / helpers |
| 01 | [01_ss3-oms.Rmd](Rmd/01_ss3-oms.Rmd) | Read one or more SS3 folders into a list (`ssOut`, `kb`, `stk`, …) |

Further scientist notebooks (priors, JABBA3, FLicc, diagnostics, Kobe, forecasts) live in the instructor `mine` tree and will be added here after review.

## Data

Under [data/](data/), only the four SS3 input files per stock are tracked (see [data/.gitignore](data/.gitignore)):

| Folder | Stock |
|:---|:---|
| `bsh-iotc` | Indian Ocean blue shark |
| `bsh-natl` | North Atlantic blue shark |
| `bsh-satl` | South Atlantic blue shark |
| `sma-natl` | North Atlantic shortfin mako (Scenario 1 inputs) |
| `sma-satl` | South Atlantic shortfin mako (s01 inputs) |

These are **inputs**, not a runnable assessment: `Report.sso`, `ss3.exe`, and run outputs are not in the repo.

## Scripts

| Script | Use |
|:---|:---|
| [scripts/install-packages.R](scripts/install-packages.R) | One-shot package install |
| [scripts/read_ss3.R](scripts/read_ss3.R) | `read_ss3(dirs)` → list(s) of extracted objects |
| [scripts/prior-another-stock.R](scripts/prior-another-stock.R) | Standalone productivity prior for a second stock |

## Shiny

From the repo root:

```r
shiny::runApp("shiny/status-page")   # managers — Kobe / status
shiny::runApp("shiny/production")  # production curve / trajectory
shiny::runApp("shiny/prior")         # FishLife / typed FMSY prior interval
```

## Session pack (prior)

[sessions/prior/](sessions/prior/) — scientists and managers PowerPoints for the productivity-prior session. Shiny companion: `shiny/prior`.

## What is not in this repo

- Full SS3 assessment trees (`Report.sso`, binaries, peels)
- Prepared JABBA/FLicc `RData` extracts (until re-published)
- IOTC PDF packs and instructor PO / specification notes
- Python helpers (`*.py` are gitignored)
