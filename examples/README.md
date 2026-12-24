# Simple examples

Short notebooks for one method each. Knit one to see the result. Extract the R with `knitr::purl()`, then change the marked block for another stock.

Knit from this folder, or from the project folder:

```r
rmarkdown::render("examples/01_kobe_status.Rmd")
```

Extract R, then run the script from `examples/`:

```r
knitr::purl("examples/01_kobe_status.Rmd", output = "examples/01_kobe_status.R")
# working directory: examples
source("01_kobe_status.R")
```

The full course notebooks stay in [`Rmd/`](../Rmd/). These files only show the first useful step.

| Example | Needs | What you get |
|:---|:---|:---|
| [01_kobe_status](01_kobe_status.Rmd) | `01.0_ss-out.Rmd` | SS3 $B/B_{MSY}$ and $F/F_{MSY}$ at the assessment end year |
| [02_om_msy](02_om_msy.Rmd) | `02.0_cond-om.Rmd` | Operating-model MSY and $B_{MSY}$ |
| [03_fishlife_traits](03_fishlife_traits.Rmd) | FishLife | Trait means for one species |
| [04_jabba_mode](04_jabba_mode.Rmd) | `02.0_cond-om.Rmd` | JABBA3 mode fit and a status series |
| [05_flicc_lengths](05_flicc_lengths.Rmd) | `data/bsh-iotc/flicc_inputs.rds` | Length fit: $F$ and SPR |
| [06_cpue_residuals](06_cpue_residuals.Rmd) | `01.0_ss-out.Rmd` | Index residuals by fleet |
| [07_kobe_plot](07_kobe_plot.Rmd) | `01.0_ss-out.Rmd` | Kobe phase plot with the MVLN cloud |
| [08_catch_options](08_catch_options.Rmd) | `shiny/catch-options/kobe2.csv` | Catch versus P(not overfished). Indian Ocean blue shark years in that table are 2028 and 2035 |

Run `01` and `02` before the examples that read their files. See the [course README](../README.md#getting-started).
