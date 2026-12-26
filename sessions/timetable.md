# Course

Each day runs 09:00–16:00. Coffee is 15 minutes. Lunch is an hour.

**Half day sessions:** based on i) theory, ii) worked example, iii) application, e.g. to other RFMO stocks (prepared in advance) or participant case studies. In the latter case agree a single case study in advance so attendees can collaborate, then on final day let attendees apply methods to their own case studies.

**Examples:** will be made available as R Markdown notebooks using [IOTC shark](https://iotc.org/sites/default/files/content/Stock_status/2025/English/IOTC-2025-SC28-ES17_BSHE.pdf), as the worked example. This stock is assessed using Stock Synthesis (SS3), use i) the input data to run data-limited (length based [FLicc](https://github.com/henning-Winker/FLIcc)) and data-moderate (biomass-based [JABBA3](https://github.com/Henning-Winker/JABBA3)) methods; ii) SS3 estimates as the “truth” to validate the simpler methods. The notebooks are the primary resource. Manager sessions also use the [what-if apps](../shiny/README.md). Scientists run and adapt the notebooks.

**Case studies:** IOTC shark stocks (and ICCAT blue shark as the methods check). Notes: [casestudies-iotc](notes/casestudies-iotc.md). Participants are encouraged to bring their own stocks. Attendees can work with the prepared IOTC/ICCAT stocks or adapt the notebooks to their own case studies.

**Notebooks:** numbered under [Rmd/](../Rmd/), starting at [01.0_ss-out](../Rmd/01.0_ss-out.Rmd). Open the project and knit from `Rmd/`, as in the [course README](../README.md#getting-started) and [Running the notebooks](notes/running-notebooks.md). Full list: [README](../README.md).

**What-if apps:** manager sessions use the apps in [shiny/README.md](../shiny/README.md). From the project folder, run e.g. `shiny::runApp("shiny/catch-options")`. Scientists can use [`prior`](../shiny/prior/app.R); it reads `data/lhs.RData`.

# Outlines

## Managers

**Aims:** Interpretion of an IOTC executive summary, and then decide what actions to take, i.e. Monitoring, Control & Surveillance.

1.  **IOTC Executive Summaries**
2.  **Kobe advice framework** — status, reference points. forecasts, uncertainty.
3.  **CITES & IUCN** — comparison with IOTC.
4.  **ERA/PSA** — ranking v MSY reference points.
5.  **Risk Tolerance** — link to precaution & advice
6.  **Advice** — measure (e.g. retention bans) and monitoring required; stock-by-stock.

## Scientists

**Aims:** fit data-limited (length, [FLicc](https://github.com/henning-Winker/FLIcc)) and moderate assessment methods (biomass, [JABBA3](https://github.com/Henning-Winker/JABBA3)), validate against a data-rich assessment (SS3), and create status and a forecast summaries in the Kobe advice framework.

1.  **Case studies:** — SS3 as operating model ("truth") — extract catch, CPUE and lengths; do not re-run SS3.
2.  **Priors, ERA/PSA:** — use life history to derive $r$, $F_{MSY}$; qualititive (ranking) v qualitative (reference points).
3.  **JABBA:** with defaults — fit, plot, summarise, diagnostics.
4.  **FLicc:** with defaults — fit, plot, summarise, diagnostics.
5.  **Sensitivities:** — to uncertainty about growth/maturity/m; Internal/External/Robustness.
6.  **Diagnostics:** — Internal/External/Robustness.
7.  **Validation:** — Use data-rich assessment as truth.

## Course 1. Managers

### Day 1. Reading advice

| Time        | Item                                                      |
|:------------|:----------------------------------------------------------|
| 09:00–09:15 | Welcome                                                   |
| 09:15–10:30 | Session 1. Case studies — [slides](slides/managers/M1_01_CaseStudies.Rmd) |
| 10:30–10:45 | Coffee                                                    |
| 10:45–12:00 | Session 1. Kobe framework (status, forecast, uncertainty) — [slides](slides/managers/M1_02_KobeManagers.Rmd) |
| 12:00–13:00 | Lunch                                                     |
| 13:00–14:15 | Session 2. CITES & IUCN (local experts) — [slides](slides/managers/M2_01_CitesIucn.Rmd) |
| 14:15–14:30 | Coffee                                                    |
| 14:30–15:30 | Session 2. Framework comparison — [slides](slides/managers/M2_02_Frameworks.Rmd) |
| 15:30–16:00 | Wrap up                                                   |

### Day 2. From status to a measure

| Time | Item |
|:---|:---|
| 09:00–09:15 | Recap |
| 09:15–10:30 | Session 3. ERA/PSA ranking — [slides](slides/managers/M3_01_EraPsa.Rmd) |
| 10:30–10:45 | Coffee |
| 10:45–12:00 | Session 3. Risk tolerance and catch advice — [slides](slides/managers/M3_02_RiskAdvice.Rmd) |
| 12:00–13:00 | Lunch |
| 13:00–14:15 | Session 4. MCS — [slides](slides/managers/M4_01_Mcs.Rmd) |
| 14:15–14:30 | Coffee |
| 14:30–15:30 | Session 4. Stock-by-stock measures and monitoring requirements — [slides](slides/managers/M4_02_StockMeasures.Rmd) |
| 15:30–16:00 | Close |

Manager what-if apps, from the project folder: [shiny/README.md](../shiny/README.md).

| Session | App |
|:---|:---|
| Case studies | `shiny::runApp("shiny/status-page")` |
| Kobe framework | `shiny::runApp("shiny/production")`, `shiny::runApp("shiny/catch-options")` |
| CITES & IUCN, framework comparison | `shiny::runApp("shiny/frameworks")` |
| ERA/PSA | `shiny::runApp("shiny/psa")` |
| Risk tolerance | `shiny::runApp("shiny/risk-buffer")`, `shiny::runApp("shiny/catch-options")` |
| MCS, stock-by-stock measures | `shiny::runApp("shiny/mcs")` |

## Course 2. Scientists

### Day 3. Priors, length and biomass methods

| Time | Item | Notebooks |
|:---|:---|:---|
| 09:00–09:15 | Welcome | [README](../README.md#getting-started) |
| 09:15–10:30 | Session 1. Case studies; SS3 as operating model (IOTC BSH) | [01](../Rmd/01.0_ss-out.Rmd), [02](../Rmd/02.0_cond-om.Rmd), [case-study slides](slides/scientists/S1_01_CaseStudies.Rmd), [operating-model slides](slides/scientists/S1_02_OperatingModel.Rmd) |
| 10:30–10:45 | Coffee |  |
| 10:45–12:00 | Session 1. Priors and reference points | [03](../Rmd/03.0_priors.Rmd), [03.1](../Rmd/03.1_lh-indonesia.Rmd), [03.2](../Rmd/03.2_bsh-prior.Rmd), [slides](slides/scientists/S1_03_LifeHistory.Rmd), [`prior` app](../shiny/prior/app.R) |
| 12:00–13:00 | Lunch |  |
| 13:00–14:15 | Session 2. JABBA — fit, plot, summarise | [04](../Rmd/04.0_jabba.Rmd), [slides](slides/scientists/S2_01_JABBA.Rmd) |
| 14:15–14:30 | Coffee |  |
| 14:30–15:30 | Session 2. FLicc — fit, plot, summarise | [05](../Rmd/05.0_flicc-sim.Rmd), [05.1](../Rmd/05.1_flicc-bsh-io.Rmd), [slides](slides/scientists/S2_02_FLicc.Rmd) |
| 15:30–16:00 | Wrap up |  |

### Day 4. Diagnostics, truth check, Kobe and forecasts

| Time | Item | Notebooks |
|:---|:---|:---|
| 09:00–09:15 | Recap |  |
| 09:15–10:30 | Session 3. Sensitivities and diagnostics | [06](../Rmd/06.0_diags.Rmd), [06.1](../Rmd/06.1_diags-3strands.Rmd), [06.2](../Rmd/06.2_diags-peelback.Rmd), [slides](slides/scientists/S3_01_Diagnostics.Rmd) |
| 10:30–10:45 | Coffee |  |
| 10:45–12:00 | Session 3. Compare the three oceans | [08](../Rmd/08.0_scenarios.Rmd), [09](../Rmd/09.0_jabba-len.Rmd), [slides](slides/scientists/S3_02_Oceans.Rmd) |
| 12:00–13:00 | Lunch |  |
| 13:00–14:15 | Session 4. Kobe — current state | [07](../Rmd/07.0_advice.Rmd), [07.1](../Rmd/07.1_kobe-bsh-io.Rmd), [slides](slides/scientists/S4_01_KobeFramework.Rmd) |
| 14:15–14:30 | Coffee |  |
| 14:30–15:30 | Session 4. Forecasts and advice | [07.2](../Rmd/07.2_forecast-mvln-bsh-io.Rmd), [slides](slides/scientists/S4_02_Forecasts.Rmd) |
| 15:30–16:00 | Close |  |

### Day 5. Free form (managers and scientists together)

Other prepared stocks, participant cases, and discussion of what transfers to domestic assessments. [Slides](slides/joint/D5_01_Joint.Rmd).
