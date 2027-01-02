# Your own stock

Eight short notebooks take one stock from data to advice. `casestudy.R` runs them all, `assessment.Rmd` joins them into one report, and `study.R` turns one stock into a study. [`example/`](example/) is a complete stock to copy.

- [Before the course](#before-the-course): the data to collect. Send this part to attendees.
- [Run the steps](#run-the-steps)
- [Make the assessment](#make-the-assessment)
- [From one stock to a study](#from-one-stock-to-a-study)

## Before the course

Please bring data for one stock you know. You do not need all of it: life history plus either lengths, or catch and an index, is enough. Please send or bring it by **[date]**, to **[contact]**.

Copy the folder `mystock/example`, rename it after your stock without spaces (for example `silky_wio`), and replace the numbers. Keep the file names and the column names. Excel can open the files; save them as CSV.

| File | What to collect | Needed for | Useful minimum |
|:---|:---|:---|:---|
| `stock.csv` | Stock, area, units, what the catch includes, and who may use the data | All steps | |
| `lifehistory.csv` | Growth, maturity, $M$, weight at length, steepness, maximum age, each with its source | All steps | All rows except `t0`, `SL50` and `SL95` |
| `catch.csv` | `year`, `catch` | JABBA | Every year, from as near the start of the fishery as you can |
| `index.csv` | `year`, then one column per index. A column ending in `_se` holds its standard error on the log scale | JABBA | 10 years |
| `lengths.csv` | `year`, `len` in cm, `n` | FLicc | 100 fish in one year. Two or more years allow a prediction test |

**Life history.** Borrow from a nearby stock or a related species if you have to, and say so under `source`. `cv` is how unsure you are of the value, and is used for `linf`, `M` and `s`. If you have no lengths, fill in `SL50` and `SL95`, the lengths at which half and nearly all fish are caught, even if they are a guess from the fishery: without them step 2 assumes that fish are caught from maturity, and on the example that nearly doubles $B/B_{MSY}$. The [life history session](../sessions/slides/scientists/S1_03_LifeHistory.Rmd) covers where values come from.

**Catch.** One total per year for all fleets, in tonnes. Include discards if you can, and say in `stock.csv` what is left out. Do not fill gaps silently: leave the year empty and note why. Zero means that nothing was caught, not that nothing was recorded.

**Index.** Standardised CPUE or a survey. If it is nominal CPUE, say so in the column name. Leave years with no value empty.

**Lengths.** One row for each year and length, with the number measured, or one row per fish without the `n` column. Use one length type, the same one as growth and maturity, and one main gear. Do not raise the numbers to the catch.

**Permission.** Check that you may share the data, and answer the last line of `stock.csv`. Remove vessel and observer names. If you may not share them, keep the folder on your own laptop: every step runs there without internet. Git ignores all folders in `mystock/` except `example/`, so your data are not published with the course.

If you have no data, use `example/` or one of the course stocks.

## Run the steps

Open `IWT-Course.Rproj`. In each notebook change one line, `stockDir = "example"`, to the name of your folder, then knit it. Run them in order, because each one saves what the next one reads in `mystock/<your stock>/results/`.

| Step | Question | Needs | Session |
|:---|:---|:---|:---|
| [01_data](01_data.Rmd) | Are the data ready? | Any | [Stock assessment](../sessions/slides/scientists/S1_02_AssessmentDiags.Rmd) |
| [02_prior](02_prior.Rmd) | What does life history say about productivity? | `lifehistory.csv` | [Life history](../sessions/slides/scientists/S1_03_LifeHistory.Rmd) |
| [03_jabba](03_jabba.Rmd) | Where is the stock, from catch and an index? | `catch.csv`, `index.csv` | [JABBA](../sessions/slides/scientists/S2_01_JABBA.Rmd) |
| [04_flicc](04_flicc.Rmd) | What do the lengths say? | `lengths.csv` | [FLicc](../sessions/slides/scientists/S2_02_FLicc.Rmd) |
| [05_selftest](05_selftest.Rmd) | Would the method work on a stock like this? | Step 3 | [JABBA](../sessions/slides/scientists/S2_01_JABBA.Rmd) |
| [06_advice](06_advice.Rmd) | What is the advice, and how sure are we? | Steps 3 and 4, if you have them | [Forecasts](../sessions/slides/scientists/S4_01_Forecasts.Rmd) |
| [07_information](07_information.Rmd) | What are better data worth, at the same risk? | Step 3 | [Three oceans](../sessions/slides/scientists/S3_01_Oceans.Rmd) |
| [08_rebuild](08_rebuild.Rmd) | From how low could the stock rebuild in time? | Step 2; step 3 if you have it | [Forecasts](../sessions/slides/scientists/S4_01_Forecasts.Rmd) |

Step 1 marks each check "ok", "look" (read it before going on) or "fix". Steps 3 and 4 are laid out by the three strands: internal, external and robustness.

To run every step that your data allow, from the project folder:

```r
stock = "silky_wio"
source("mystock/casestudy.R", chdir = TRUE)
```

Results and `figures.pdf` go to `mystock/silky_wio/results/`. To work on one step as an R script:

```r
knitr::purl("mystock/03_jabba.Rmd", output = "mystock/03_jabba.R")
source("mystock/03_jabba.R", print.eval = TRUE, chdir = TRUE)
```

## Make the assessment

```r
rmarkdown::render("mystock/assessment.Rmd", params = list(stock = "silky_wio"),
                  output_file = "silky_wio.html")
```

This runs all eight steps on your stock and makes one page. It leaves out a step that has no data. The example takes five to ten minutes. Each step ends with the text to write yourself: the report gives the results, not the interpretation.

`example/` is simulated by [`scripts/make-my-stock-example.R`](../scripts/make-my-stock-example.R) from the course operating model, so its true status is known.

## From one stock to a study

[`study.R`](study.R) asks whether catch advice carries the risk it claims. It simulates data from the course operating model, fits JABBA with a long index, a short index and catch only, and compares the accepted risk with the realised risk. It needs `om/` from [notebook 02](../Rmd/02.0_cond-om.Rmd).

```r
setwd("mystock")
nsim = 50            # 200 or more for results to report
source("study.R")    # writes results/study.rds and results/study.csv
```

The research questions it can start from are in the [case study slides](../sessions/slides/scientists/S4_02_CaseStudies.Rmd).
