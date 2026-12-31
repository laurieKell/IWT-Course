# What-if apps for managers

Each app takes one question from a manager session. Change one thing, read the answer, then say what you would advise.

Open `IWT-Course.Rproj`, then run an app from the project folder:

```r
shiny::runApp("shiny/catch-options")
```

In RStudio you can also open the app's `app.R` and click **Run App**.

The manager apps need only `shiny` and `ggplot2`, which `scripts/pkgs.R` installs. They run without internet. Apps that need data read the CSV in their own folder.

| App | Session | What if |
|:---|:---|:---|
| [`status-page`](status-page/app.R) | 1. Case studies | The estimates move across a line? |
| [`production`](production/app.R) | 1. Kobe framework | The production curve has another shape? |
| [`catch-options`](catch-options/app.R) | 1. Kobe framework, 3. Risk tolerance | We catch this much every year? |
| [`frameworks`](frameworks/app.R) | 2. CITES & IUCN, Framework comparison | One framework changes its answer? |
| [`psa`](psa/app.R) | 3. ERA/PSA | A measure lowers susceptibility? |
| [`risk-buffer`](risk-buffer/app.R) | 3. Risk tolerance | We know less, or accept less risk? |
| [`robustness`](robustness/app.R) | 3. Risk tolerance | The assessment is wrong? |
| [`information`](information/app.R) | 3. Risk tolerance | We could buy better data, or better control? |
| [`mcs`](mcs/app.R) | 4. MCS, Stock-by-stock measures | We cannot see it? |

[`prior`](prior/app.R) is for scientists. From the project folder:

```r
shiny::runApp("shiny/prior")
```

It reads `prior/lhs.csv`, with `Genus`, `Species`, `r` and `fmsy` (ln \(F_{MSY}\)). Scientists now use [03.2_bsh-prior](../Rmd/03.2_bsh-prior.Rmd), which reads FishLife directly and writes `data/bsh-lh-prior.rds`.

## In a browser, without R

`scripts/build-apps-site.R` exports every app with `shinylive`, so that it runs in a web browser, and writes an index page. From the project folder:

```r
source("scripts/build-apps-site.R")
httpuv::runStaticServer("apps-site")
```

`.github/workflows/apps-site.yml` builds the same site and publishes it on GitHub Pages. The first visit downloads R and the packages, so it needs internet and takes longer than later ones. Offline, run the apps from R as above.

## Questions for class

**`catch-options`**

1. Shortfin mako, 1,217 t, by 2032. What is the chance of not being overfished? Answer: 50%. The chance of no overfishing is 67%.
2. Now choose the green quadrant. Why is the answer a range? Answer: 17% to 50%. The published table gives B and F separately, not both together.
3. North Atlantic blue shark, 30,000 t, by 2033. What if you ask for 70% instead of 60%? Answer: The chance is 67%. It meets 60% and fails 70%. The largest catch in the table that passes falls to 27,500 t.
4. Indian Ocean blue shark at 25,877 t shows 100%. Why is the advice still no increase? Answer: The assessment used an estimated catch of 25,877 t. The nominal catch is about 9,500 t. Until the series is revised, the table's tonnes cannot be compared with reported tonnes.

**`frameworks`**

1. Blue shark is green. Can we raise the catch? Answer: The colour alone does not authorise it.
2. Move blue shark to CITES Appendix I. Does its IOTC status change? Answer: No. Export for commercial trade stops, and the colour stays green.
3. Can we land a mako? Answer: Only if it was dead when hauled and an observer or working camera system verified it. An oceanic whitetip can never be kept.

**`psa`**

1. Which measure lowers vulnerability most? Answer: With equal weights, one step on any score has the same effect.
2. Set P to 1. What is the lowest vulnerability a measure can reach? Answer: 2. Biology sets the floor.

**`risk-buffer`**

1. Accept 50% risk. What does thin data cost? Answer: Nothing. Both limits are 1,930 t, so there is no precaution in the number.
2. Accept 30%. Answer: 1,785 t with good data and 1,507 t with thin data.
3. Now overshoot by 20%. Answer: The risk becomes 76% with good data and 44% with thin data. The thin-data limit started lower, so it has more room.

**`robustness`**

1. Leave the starting values, 8,000 t a year. What is the chance of falling below the limit? Answer: 75% if the stock is less productive than assessed, 4% if the assessment is right, and 0% if the stock is more productive.
2. What is the largest catch that is within 10% risk in all three? Answer: About 5,000 t, against about 8,500 t if the assessment is right. The difference is what robustness costs.
3. Make both things wrong, by 60%. Answer: If the stock is worse than assessed the chance is 100%, and no catch, not even zero, is within 10% in all three. The advice has to say so.

**`information`**

1. Leave the starting values. What is better data worth? Answer: $2.88m. The average limit rises by 1,439 t, but there is a 38% chance that the new data lower it.
2. The limit will not change whatever the data say. What are they worth now? Answer: Nothing. Data have value only through a decision.
3. Accept 50% risk. Data or control? Answer: Control. It is worth $2.38m and data $1.41m, at a cost of $2m each.

**`mcs`**

1. Mako landings are 930 t. Set unreported landings to 50%. Is the catch within 1,217 t? Answer: No. With the starting values it is 1,615 t, and the landings record alone would show compliance.
2. Every crew obeys the retention ban. How many of 1,000 sharks live? Answer: 400, if half are dead when hauled and 20% of the rest die after release.
3. Ten trips break the ban. What is the chance of seeing one at 5% coverage, and at 20%? Answer: 40% and 89%.

## Published numbers and examples

| Published | Source |
|:---|:---|
| Mako catch options, 1,217.2 t advice, MSY | [IOTC-2025-SC28-ES20](https://iotc.org/sites/default/files/content/Stock_status/2025/English/IOTC-2025-SC28-ES20_SMAE.pdf), Table 3 |
| Indian Ocean blue shark catch options | [IOTC-2025-SC28-ES17](https://iotc.org/sites/default/files/content/Stock_status/2025/English/IOTC-2025-SC28-ES17_BSHE.pdf), Table 3 |
| North Atlantic blue shark catch options | [`figs/iccat-k2sm-bsh-natl.png`](../figs/iccat-k2sm-bsh-natl.png) |
| Retention ban: oceanic whitetip, threshers | [IOTC Resolution 25/08](https://iotc.org/sites/default/files/documents/compliance/cmm/iotc_cmm_2508_0.pdf) |
| Mako release rule | [IOTC Resolution 25/09](https://zenodo.org/records/20485048/files/IOTC_Resolution_25-09.pdf?download=1) |

These are examples, to be replaced by the group: the PSA scores, the two CVs in `risk-buffer`, the stock and the size of the errors in `robustness`, the CVs, prices and costs in `information`, and in `mcs` the discards, release deaths, percentage kept and observer coverage.

## Add a stock

Add rows to `catch-options/kobe2.csv` or `frameworks/stocks.csv`. In `kobe2.csv`, `p_b` is the chance that B is at least BMSY, `p_f` the chance that F is at most FMSY, and `p_green` the chance of both. Leave `p_green` empty if the table does not print it. A new stock in `catch-options` also needs one source line in `notes`, at the top of `app.R`.
