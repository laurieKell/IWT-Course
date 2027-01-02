# Simple examples

Short notebooks for one method each. Knit one to see the result. Extract the R with `knitr::purl()`, then change the marked block for another stock.

Knit from this folder, or from the project folder:

```r
rmarkdown::render("examples/01_kobe_status.Rmd")
```

Extract the R, then run the script from the project folder. `print.eval = TRUE` shows the tables and plots, and `chdir = TRUE` makes the file paths work:

```r
knitr::purl("examples/01_kobe_status.Rmd", output = "examples/01_kobe_status.R")
source("examples/01_kobe_status.R", print.eval = TRUE, chdir = TRUE)
```

Add `documentation = 2` to `knitr::purl()` to keep the text as comments. Git ignores `examples/*.R`. Running `purl()` again overwrites the script, so save an adapted copy under another name.

To take your own stock from data to advice, use [`mystock/`](../mystock/README.md). [`casestudy.R`](../mystock/casestudy.R) runs every step, and [`study.R`](../mystock/study.R) tests advice on a stock with known truth.

The full course notebooks stay in [`Rmd/`](../Rmd/). These files only show the first useful step.

| If someone asks | Example | Session | Needs | What you get |
|:---|:---|:---|:---|:---|
| Where is the stock now? | [01_kobe_status](01_kobe_status.Rmd) | Kobe framework | `01.0_ss-out.Rmd` | SS3 $B/B_{MSY}$ and $F/F_{MSY}$ at the assessment end year |
| What is the "truth"? | [02_om_msy](02_om_msy.Rmd) | Operating model | `02.0_cond-om.Rmd` | Operating-model MSY and $SSB_{MSY}$ |
| Which $r$ is this? | [03_fishlife_traits](03_fishlife_traits.Rmd) | Data-limited life history | FishLife | Trait means for one species, including the demographic rate |
| What does the simplest JABBA fit need? | [04_jabba_mode](04_jabba_mode.Rmd) | JABBA | `02.0_cond-om.Rmd` | JABBA3 mode fit and a status series |
| Can I get SPR from my own lengths? | [05_flicc_lengths](05_flicc_lengths.Rmd) | FLicc | `data/bsh-iotc/flicc_inputs.rds` | Length fit: $F$ and SPR |
| Do the indices fit? | [06_cpue_residuals](06_cpue_residuals.Rmd) | Stock assessment; sensitivities and diagnostics | `01.0_ss-out.Rmd` | Index residuals by fleet |
| How sure are we of the status? | [07_kobe_plot](07_kobe_plot.Rmd) | Kobe framework | `01.0_ss-out.Rmd` | Kobe phase plot with the MVLN cloud |
| What catch meets our risk level? | [08_catch_options](08_catch_options.Rmd) | Forecasts and rebuilding | `shiny/catch-options/kobe2.csv` | Catch versus P(not overfished). Indian Ocean blue shark years in that table are 2028 and 2035 |
| What can lengths tell me without fitting a model? | [09_lengths_z](09_lengths_z.Rmd) | FLicc | `02.0_cond-om.Rmd` | $Z$ from mean length above a cutoff, against the operating model |
| Does FLicc recover a known answer? | [10_flicc_om](10_flicc_om.Rmd) | FLicc | `02.0_cond-om.Rmd` | SPR and $Z$ against the operating model, and sensitivity to $M$ and $L_\infty$ |
| What if the early years do not fit? | [11_jabba_bsh_iotc](11_jabba_bsh_iotc.Rmd) | JABBA | `01.0_ss-out.Rmd` | Indian Ocean blue shark: selection by year, four JABBA3 fits, and a profile on $K$ |
| How long does it take to rebuild? | [12_rebuild_time](12_rebuild_time.Rmd) | Forecasts and rebuilding | `02.0_cond-om.Rmd` | Years to reach $B_{MSY}$ without fishing, from an age-based and a production model of the same stock |

Run notebooks `01.0` and `02.0` before the examples that read their files. Sessions are in the [timetable](../sessions/timetable.md#scientist-sessions). See the [course README](../README.md#getting-started).
