# Course Outline

The course is organised around half-day sessions, each one introduces a concept, followed by examples and applications, then there is a chance to work on case studies. Following a session these applications can be further developed in attendees' own time.

**Participants:** are encouraged to bring their own stocks. Attendees can work with the prepared IOTC/ICCAT stocks or adapt the notebooks to their own case studies.

**Half Day Sessions:** based on i) theory, ii) worked example, iii) application to RFMO stocks (prepared in advance) and iv) participant case studies. In the latter case ideally case studies are agreed in advance so attendees can collaborate and apply methods to their own case studies.

**Examples:** are available as R Markdown notebooks based on i) data-rich stocks assessed by [IOTC](https://iotc.org/sites/default/files/content/Stock_status/2025/English/IOTC-2025-SC28-ES17_BSHE.pdf) and ICCAT [casestudies-iotc](notes/casestudies-iotc.md); and ii) Indonesian sharks, as examples. The data-rich stocks are assessed using Stock Synthesis (SS3; [Methot and Wetzel, 2013](references.md)). The data inputs are used to run data-limited length-based ([FLicc](https://github.com/Henning-Winker/FLicc)) and data-moderate biomass-based ([JABBA3](https://github.com/Henning-Winker/JABBA3)) methods. The SS3 estimates can be used as the “truth” to validate the simpler methods. The notebooks are the primary resource, and can be adapted by scientists to work with their own stocks. Shiny-apps are also available for managers in the form of [what-if apps](../shiny/README.md) to ask what-if questions about risk, uncertainty and the value of information.

**Notebooks:** numbered under [Rmd/](../Rmd/), starting at [01.0_ss-out](../Rmd/01.0_ss-out.Rmd). Open the project and knit from `Rmd/`, as in the [course README](../README.md#getting-started) and [Running the notebooks](notes/running-notebooks.md). Full list: [README](../README.md).

**What-if apps:** manager sessions use the apps in [shiny/README.md](../shiny/README.md). From the project folder, run e.g. `shiny::runApp("shiny/catch-options")`. Scientists can use [`prior`](../shiny/prior/app.R); it reads `shiny/prior/lhs.csv`.

# Aims

## Managers

**Aims:** Interpretation of IOTC executive summaries, setting of targets and limits, agree on Conservation and Management Measures (CMMs), and appropriate Monitoring, Control & Surveillance.

1.  **IOTC Executive Summaries**
2.  **Kobe advice framework** — status, reference points, forecasts, uncertainty.
3.  **CITES & IUCN** — comparison with IOTC.
4.  **ERA/PSA** — Ranking v MSY reference points.
5.  **Risk Tolerance** — Links to precaution & advice
6.  **Advice** — Measures and associated monitoring required; stock-by-stock.

## Scientists

**Aims:** development of scientific advice frameworks. Stock assessment requires assessing the historical state of stocks relative to reference points and to evaluate the impact of management measures. Fit data-moderate (biomass, [JABBA3](https://github.com/Henning-Winker/JABBA3)) and limited (length, [FLicc](https://github.com/Henning-Winker/FLicc)) methods, use goodness-of-fit diagnostics and validate against data-rich assessments, summarise status and forecasts using the Kobe advice framework.

1.  **Case studies:** — introduction to data-rich stock assessment, and how those assessments are used in the course. SS3 as operating model ("truth") — extract catch, CPUE and lengths from the fitted report.
2.  **Priors, ERA/PSA:** — use life history to derive $r$, $F_{MSY}$; qualitative (ranking) v quantitative (reference points).
3.  **JABBA:** with defaults — fit, plot, summarise, diagnostics.
4.  **FLicc:** with defaults — fit, plot, summarise, diagnostics.
5.  **Sensitivities:** — to uncertainty about growth/maturity/M; Internal/External/Robustness.
6.  **Diagnostics:** — Internal/External/Robustness.
7.  **Validation:** — Use data-rich assessment as truth.

# Sessions

Use the suggested order within a track. A session can move to another day when its “Before this session” column is already covered. Drop a session the audience does not need, and keep the sessions that feed the joint cases session if both tracks will meet.

Scientist notebooks that read `01.0_ss-out` or the operating models need those files first. `01.0` writes the extracts. `02.0` writes `om/`. Later notebooks read those files.

## Manager sessions

| Session | Suggested length | Before this session | Slides and apps |
|:-----------------|:-----------------|:-----------------|:-----------------|
| Case studies | 75 min | — | [slides](slides/managers/M1_01_CaseStudies.Rmd), `shiny::runApp("shiny/status-page")` |
| Kobe framework | 75 min | Case studies | [slides](slides/managers/M1_02_KobeManagers.Rmd), `shiny::runApp("shiny/production")`, `shiny::runApp("shiny/catch-options")` |
| CITES and IUCN | 75 min | Case studies | [slides](slides/managers/M2_01_CitesIucn.Rmd), `shiny::runApp("shiny/frameworks")` |
| Framework comparison | 60 min | CITES and IUCN | [slides](slides/managers/M2_02_Frameworks.Rmd), `shiny::runApp("shiny/frameworks")` |
| ERA/PSA ranking | 75 min | Case studies | [slides](slides/managers/M3_01_EraPsa.Rmd), `shiny::runApp("shiny/psa")` |
| Risk tolerance and catch advice | 75 min | Kobe framework | [slides](slides/managers/M3_02_RiskAdvice.Rmd), `shiny::runApp("shiny/risk-buffer")`, `shiny::runApp("shiny/robustness")`, `shiny::runApp("shiny/information")`, `shiny::runApp("shiny/catch-options")` |
| MCS | 75 min | Risk tolerance, or a measure already chosen | [slides](slides/managers/M4_01_Mcs.Rmd), `shiny::runApp("shiny/mcs")` |
| Stock-by-stock measures | 60 min | MCS | [slides](slides/managers/M4_02_StockMeasures.Rmd), `shiny::runApp("shiny/mcs")` |

## Scientist sessions

| Session | Suggested length | Before this session | Notebooks and slides | Examples |
|:-----------------|:-----------------|:-----------------|:-----------------|:-----------------|
| Course overview | 15 min | — | [slides](slides/scientists/S0_01_Overview.Rmd) | — |
| Kobe framework | 75 min | Project setup in the [README](../README.md#getting-started) | [07](../Rmd/07.0_advice.Rmd), [07.1](../Rmd/07.1_kobe-bsh-io.Rmd), [slides](slides/scientists/S1_01_KobeFramework.Rmd) | [01](../examples/01_kobe_status.Rmd), [07](../examples/07_kobe_plot.Rmd) |
| Stock assessment | 75 min | Kobe framework | [01](../Rmd/01.0_ss-out.Rmd), [slides](slides/scientists/S1_02_AssessmentDiags.Rmd), [notebook 01 handout](notes/ss3-extracts.md) | [06](../examples/06_cpue_residuals.Rmd) |
| Data-limited life history | 75 min | Stock assessment | [03](../Rmd/03.0_priors.Rmd), [03.1](../Rmd/03.1_lh-indonesia.Rmd), [03.3](../Rmd/03.3_lh-scores.Rmd), [slides](slides/scientists/S1_03_LifeHistory.Rmd), [`prior` app](../shiny/prior/app.R) | [03](../examples/03_fishlife_traits.Rmd) |
| Operating model | 60 min | Stock assessment, and life history | [02](../Rmd/02.0_cond-om.Rmd), [03.2](../Rmd/03.2_bsh-prior.Rmd), [slides](slides/scientists/S1_04_OperatingModel.Rmd) | [02](../examples/02_om_msy.Rmd) |
| JABBA | 75 min | Life history, and operating model | [04](../Rmd/04.0_jabba.Rmd), [slides](slides/scientists/S2_01_JABBA.Rmd) | [04](../examples/04_jabba_mode.Rmd) |
| FLicc | 60 min | Life history, and operating model | [05](../Rmd/05.0_flicc-sim.Rmd), [05.1](../Rmd/05.1_flicc-bsh-io.Rmd), [slides](slides/scientists/S2_02_FLicc.Rmd) | [05](../examples/05_flicc_lengths.Rmd), [09](../examples/09_lengths_z.Rmd), [10](../examples/10_flicc_om.Rmd) |
| Sensitivities and diagnostics | 45 min | JABBA | [06](../Rmd/06.0_diags.Rmd), [06.1](../Rmd/06.1_diags-3strands.Rmd) | [06](../examples/06_cpue_residuals.Rmd) |
| Compare the three oceans | 60 min | Operating model, and JABBA for the length bridge | [08](../Rmd/08.0_scenarios.Rmd), [09](../Rmd/09.0_jabba-len.Rmd), [slides](slides/scientists/S3_01_Oceans.Rmd) | — |
| Forecasts and rebuilding | 60 min | Kobe framework, life history, and JABBA | [07.1](../Rmd/07.1_kobe-bsh-io.Rmd), [03.1](../Rmd/03.1_lh-indonesia.Rmd), [slides](slides/scientists/S4_01_Forecasts.Rmd) | [08](../examples/08_catch_options.Rmd), [12](../examples/12_rebuild_time.Rmd) |

The course overview opens the scientist track in the welcome, and the Kobe slides follow. Notebooks `07` and `07.1` read files written by `01` and `02`, so run them once those files exist. The JABBA and FLicc slides already work through the three strands, so the diagnostics session is for the notebooks.

Attendees who bring a stock work through [`mystock/`](../mystock/README.md) alongside the sessions: [data](../mystock/01_data.Rmd) with stock assessment, [prior](../mystock/02_prior.Rmd) with life history, [JABBA](../mystock/03_jabba.Rmd) and its [self-test](../mystock/05_selftest.Rmd) with the JABBA session, [FLicc](../mystock/04_flicc.Rmd) with FLicc, and [advice](../mystock/06_advice.Rmd) and [rebuilding](../mystock/08_rebuild.Rmd) with forecasts and rebuilding. [Value of information](../mystock/07_information.Rmd) goes with the research case studies. [`assessment`](../mystock/assessment.Rmd) joins them for the joint cases, and [`casestudy.R`](../mystock/casestudy.R) runs every step as one script. Send attendees [what to collect](../mystock/README.md#before-the-course) well before the course.

The examples are short notebooks for questions that come up in discussion. The [examples README](../examples/README.md) lists the question each one answers.

`04.1` recreates the ICCAT North Atlantic JABBA assessment. Use it with the methods check when that stock is on the table. `07.3`–`07.7` are the North Atlantic Kobe and forecast notebooks for the same check.

## Joint cases

| Session | Suggested length | Before this session | Slides |
|:-----------------|:-----------------|:-----------------|:-----------------|
| Research case studies | 45 min | Scientist sessions; managers need risk tolerance | [slides](slides/scientists/S4_02_CaseStudies.Rmd) |
| Cases, transfer, and expectations | One working day, or the time the host course has | Research case studies, manager advice sessions and scientist status sessions that the cases will use | [slides](slides/joint/D5_01_Joint.Rmd) |

Research case studies opens the day. It joins the questions and the R examples from all the sessions, and shows how to turn a stock into a study. Then other prepared stocks, participant cases, and discussion of what transfers to domestic assessments. Managers and scientists work together.

# One layout

This five-day layout places the sessions in the suggested order. Each day runs 09:00–16:00. Coffee is 15 minutes. Lunch is an hour. Move a session when the host course has a different number of days.

## Managers, reading advice

| Time        | Session              |
|:------------|:---------------------|
| 09:00–09:15 | Welcome              |
| 09:15–10:30 | Case studies         |
| 10:30–10:45 | Coffee               |
| 10:45–12:00 | Kobe framework       |
| 12:00–13:00 | Lunch                |
| 13:00–14:15 | CITES and IUCN       |
| 14:15–14:30 | Coffee               |
| 14:30–15:30 | Framework comparison |
| 15:30–16:00 | Wrap up              |

## Managers, status to a measure

| Time        | Session                         |
|:------------|:--------------------------------|
| 09:00–09:15 | Recap                           |
| 09:15–10:30 | ERA/PSA ranking                 |
| 10:30–10:45 | Coffee                          |
| 10:45–12:00 | Risk tolerance and catch advice |
| 12:00–13:00 | Lunch                           |
| 13:00–14:15 | MCS                             |
| 14:15–14:30 | Coffee                          |
| 14:30–15:30 | Stock-by-stock measures         |
| 15:30–16:00 | Close                           |

## Scientists, Kobe to the operating model

| Time        | Session                   |
|:------------|:--------------------------|
| 09:00–09:15 | Welcome, course overview  |
| 09:15–10:30 | Kobe framework            |
| 10:30–10:45 | Coffee                    |
| 10:45–12:00 | Stock assessment          |
| 12:00–13:00 | Lunch                     |
| 13:00–14:15 | Data-limited life history |
| 14:15–14:30 | Coffee                    |
| 14:30–15:30 | Operating model           |
| 15:30–16:00 | Wrap up                   |

## Scientists, JABBA to forecasts

| Time        | Session                       |
|:------------|:------------------------------|
| 09:00–09:15 | Recap                         |
| 09:15–10:30 | JABBA                         |
| 10:30–10:45 | Coffee                        |
| 10:45–11:45 | FLicc                         |
| 11:45–12:30 | Sensitivities and diagnostics |
| 12:30–13:30 | Lunch                         |
| 13:30–14:30 | Compare the three oceans      |
| 14:30–14:45 | Coffee                        |
| 14:45–15:45 | Forecasts and rebuilding      |
| 15:45–16:00 | Close                         |

## Joint cases

Managers and scientists together. Open with [research case studies](slides/scientists/S4_02_CaseStudies.Rmd) (45 min), then the cases. [Slides](slides/joint/D5_01_Joint.Rmd).
