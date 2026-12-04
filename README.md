# IWT Course

Attendee materials for the IOTC / IWT managers and scientists courses: case studies, R Markdown notebooks, prepared inputs, and Shiny demos around IOTC sharks and the Kobe advice framework.

## Layout

| Path | Purpose |
|:---|:---|
| `course-outline.md` | Aims and case-study stock summaries |
| `timetable.md` | Day-by-day schedule |
| `casestudies-iotc.md` | IOTC case-study notes |
| `Rmd/` | Worked notebooks |
| `data/` | Small prepared inputs (`bsh-io` RData extracts) |
| `scripts/install-packages.R` | One-shot package installer |
| `shiny/` | Interactive demos |

## Getting started

1. Clone this repository and open `IWT-Course.Rproj` in RStudio.
2. Install packages once:
   ```r
   source("scripts/install-packages.R")
   ```
   or knit `Rmd/install-packages.Rmd`.
3. Work through notebooks under `Rmd/`. Paths use `../data/bsh-io` when knitting from `Rmd/`.

### Blue shark path (default)

| Order | Notebook | Notes |
|:---|:---|:---|
| 0 | `install-packages.Rmd` | CRAN, FLR, JABBA3, FLicc |
| 1 | `jabba3-bsh-io.Rmd` | Biomass-dynamic fit to catch + CPUE |
| 2 | `jabba3-flstock.Rmd` | Same catch; ExpBio + SSB from `FLStock` |
| 3 | `flicc-bsh-io.Rmd` | Length-based fit |
| 4 | `diags-flicc-bsh-io.Rmd` | Three-strand diagnostics for FLicc |
| 5 | `kobe-bsh-io.Rmd` | Kobe / K2SM (JABBA parts run without full SS3) |

Notebooks that read a full SS3 `Report.sso` (`ss3-bsh-io.Rmd`, `diags-bsh-io.Rmd`, MVLN panels) need a local SS3 folder — they are included as reference; the class path above uses the prepared `data/bsh-io` extracts only.

## What is not in this repo

Full SS3 assessment trees, IOTC PDF packs, instructor PO notes, and WIP slide decks.
