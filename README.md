# IWT course — instructor workspace (`mine/`)

Working tree for the IOTC / IWT managers and scientists courses.  
**Attendee GitHub repo** is built from this folder into `../course/` (remote: `laurieKell/IWT-Course`).

## Layout

| Path | Role |
|:---|:---|
| `Rmd/` | Worked notebooks (source of truth) |
| `data/` | Lean extracts for notebooks (`bsh-io/*.RData`) — **not** full SS3 trees |
| `scripts/` | Installer, sync, SS3 helpers (instructor) |
| `shiny/` | Interactive demos |
| `docs/` | Instructor planning (PO, Indonesia spec, inventory) |
| `refs/iotc/` | IOTC executive summaries / supporting PDFs |
| `sessions/` | Slide decks |
| `nicola/` | Collaborator materials |
| `ATTENDEE.manifest` | Paths copied into `../course/` |

Full SS3 assessments live outside this tree: `../ss3/` (e.g. `bsh-io`).

## Notebook map (blue shark worked example)

| Notebook | Needs | Strand / topic |
|:---|:---|:---|
| `06_ss3-bsh-io.Rmd` | `../ss3/bsh-io` | Read SS3 once |
| `07_jabba3-bsh-io.Rmd` | `data/bsh-io/smry.RData` | JABBA on survey CPUE |
| `08_jabba3-flstock.Rmd` | `fls.RData` (+ optional score) | JABBA on ExpBio + SSB |
| `09_flicc-bsh-io.Rmd` | `flicc_inputs.RData` | Length-based fit |
| `12_diags-bsh-io.Rmd` | `../ss3/bsh-io` | 3diags for SS3 / JABBA |
| `13_diags-flicc-bsh-io.Rmd` | `flicc_inputs.RData` | 3diags for FLicc |
| `07_advice.Rmd` / `07.1_kobe-bsh-io.Rmd` / `07.2_forecast-mvln-bsh-io.Rmd` | `kb` (+ `smry` and SS3 for MVLN and K2SM) | Kobe / forecasts |
| `06_diags.Rmd` / `06.1_diags-3strands.Rmd` / `06.2_diags-peelback.Rmd` | `u`, `crv` | Residuals and the three-strand / peel-back checklists |
| `02_assessment` / `03_lifeHistories` / `04_prior` / `05_production` | varies | Supporting sessions |

## Sync to attendee repo

```powershell
powershell -File scripts/sync-to-course.ps1
# preview: powershell -File scripts/sync-to-course.ps1 -DryRun
```

Edit `ATTENDEE.manifest` to control what is published. Keep it lean: RData extracts and Rmds only — never full SS3 folders.

## Getting started (instructor)

1. Install packages: `source("scripts/install-packages.R")`. The same steps are in the [course README](../course/README.md#getting-started).
2. Open notebooks under `Rmd/`; paths resolve `../data/bsh-io` when knitting from `Rmd/`.
3. For notebooks that need `Report.sso`, point at `C:/work/courses/iwt/ss3/bsh-io`.
