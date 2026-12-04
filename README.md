# IWT Course

Attendee materials for the IOTC / IWT managers and scientists courses: case studies, R Markdown notebooks, prepared inputs, and Shiny demos around IOTC sharks and the Kobe advice framework.

## Layout

| Path | Purpose |
|:---|:---|
| `course-outline.md` | Aims and case-study stock summaries |
| `timetable.md` | Day-by-day schedule |
| `casestudies-iotc.md` | IOTC case-study notes |
| `Rmd/` | Worked notebooks (numbered in course order) |
| `data/` | Small prepared inputs (`bsh-io` RData extracts) |
| `scripts/install-packages.R` | One-shot package installer |
| `shiny/` | Interactive demos |

## Getting started

1. Clone this repository and open `IWT-Course.Rproj` in RStudio.
2. Install packages once:
   ```r
   source("scripts/install-packages.R")
   ```
   or knit `Rmd/01_install-packages.Rmd`.
3. Work through notebooks under `Rmd/` in numeric order. Paths use `../data/bsh-io` when knitting from `Rmd/`.

### Notebook order

| # | Notebook | Notes |
|:---|:---|:---|
| 01 | `01_install-packages.Rmd` | CRAN, FLR, JABBA3, FLicc |
| 02 | `02_assessment.Rmd` | What an IOTC assessment involves |
| 03 | `03_lifeHistories.Rmd` | Life histories |
| 04 | `04_prior.Rmd` | Priors / productivity |
| 05 | `05_production.Rmd` | Production curve |
| 06 | `06_ss3-bsh-io.Rmd` | SS3 extract (needs local `Report.sso`) |
| 07 | `07_jabba3-bsh-io.Rmd` | JABBA on catch + CPUE |
| 08 | `08_jabba3-flstock.Rmd` | JABBA on ExpBio + SSB from `FLStock` |
| 09 | `09_flicc-bsh-io.Rmd` | Length-based fit |
| 10 | `10_diags-3strands.Rmd` | Three-strand checklist |
| 11 | `11_diags-peelback.Rmd` | Retrospective / hindcast / backtest |
| 12 | `12_diags-bsh-io.Rmd` | 3diags for SS3 / JABBA (needs SS3) |
| 13 | `13_diags-flicc-bsh-io.Rmd` | 3diags for FLicc |
| 14 | `14_kobe-bsh-io.Rmd` | Kobe / K2SM |
| 15 | `15_forecast-mvln-bsh-io.Rmd` | Forecasts / MVLN |

Class path with prepared `data/bsh-io` only: **01 → 07 → 08 → 09 → 13 → 14**. Notebooks 06 / 12 / MVLN panels need a local SS3 folder.

## What is not in this repo

Full SS3 assessment trees, IOTC PDF packs, instructor PO notes, and WIP slide decks.
