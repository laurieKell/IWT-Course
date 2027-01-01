# Notebook 01: reading a fitted SS3 assessment

Handout for the stock assessment session ([S1_02](../slides/scientists/S1_02_AssessmentDiags.Rmd)). It covers how to run [01](../../Rmd/01.0_ss-out.Rmd), what it extracts, and which later notebooks read the files. General instructions are in [Running the notebooks](running-notebooks.md).

## How to run notebook 01

Open the project. Knit from `Rmd/`, or purl to a script. Paths in the notebook are `../data`. From the slides folders the same objects sit under `../../../data/<stock>/RData/`.

``` r
# working directory: the project folder
knitr::purl("Rmd/01.0_ss-out.Rmd", output = "scripts/01.0_ss-out.R")

# working directory: scripts
source("01.0_ss-out.R")
```

- Each fitted assessment is a folder under `data/` that contains `Report.sso`.
- The notebook reads that report with `r4ss` and writes one `.rds` file per object.
- Code in the knitted page is hidden until you open the Code tab.
- If a later cache is missing, rebuild the extract from `01`.

## What 01 extracts

`01` reads a fitted assessment and writes the pieces later notebooks need.

| Piece | File | Used for |
|:---|:---|:---|
| Catch, biomass, harvest | `flstock.rds` | Operating-model conditioning, catch plots, some JABBA inputs |
| CPUE and residuals | `cpue.rds` | Index plots and residual diagnostics |
| Length compositions | `lenComp.rds`, `lenObs.rds`, `lenFit.rds` | Length checks and FLicc inputs |
| Status | `kobe.rds` | $B/B_{\mathrm{MSY}}$ (`stock`) and $F/F_{\mathrm{MSY}}$ (`harvest`) |
| End year and fleets | `metadata.rds` | Cut series at the assessment year |

`01` also writes the MVLN status cloud used later for Kobe uncertainty. That cloud is a draw from the saved assessment.

## Objects 01 writes for the later notebooks

| Later notebook | Reads from the extract |
|:---|:---|
| [02](../../Rmd/02.0_cond-om.Rmd) | `flstock.rds`, `flsr.rds` |
| [04](../../Rmd/04.0_jabba.Rmd) | `kobe.rds` for the SS3 status track |
| [05.1](../../Rmd/05.1_flicc-bsh-io.Rmd) | length objects from the extract |
| [06](../../Rmd/06.0_diags.Rmd) | `cpue.rds` residuals |
| [07](../../Rmd/07.0_advice.Rmd), [07.1](../../Rmd/07.1_kobe-bsh-io.Rmd) | `kobe.rds`, `kobePhase.rds` |
| [08](../../Rmd/08.0_scenarios.Rmd) | `kobe.rds` and `metadata.rds` for each ocean |

`01` loops over every `data/` folder that contains `Report.sso`, including the Atlantic blue shark and shortfin mako folders. The data-rich truth check stays Indian Ocean blue shark.
