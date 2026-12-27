# Course sessions

Sessions are modules. Place each one on the day and clock time the host course has. The suggested length is the teaching time used for that session. Welcome, coffee, lunch, recap, and close are local slots around the sessions.

**Half day sessions:** based on i) theory, ii) worked example, iii) application, e.g. to other RFMO stocks (prepared in advance) or participant case studies. In the latter case agree a single case study in advance so attendees can collaborate, then in the joint cases session let attendees apply methods to their own case studies.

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

# Slotting the sessions

Use the suggested order within a track. A session can move to another day when its “Before this session” column is already covered. Drop a session the audience does not need, and keep the sessions that feed the joint cases session if both tracks will meet.

Scientist notebooks that read `01.0_ss-out` or the operating models need those files first. `01.0` writes the extracts. `02.0` writes `om/`. Later notebooks read those files.

## Manager sessions

| Session | Suggested length | Before this session | Slides and apps |
|:---|:---|:---|:---|
| Case studies | 75 min | — | [slides](slides/managers/M1_01_CaseStudies.Rmd), `shiny::runApp("shiny/status-page")` |
| Kobe framework | 75 min | Case studies | [slides](slides/managers/M1_02_KobeManagers.Rmd), `shiny::runApp("shiny/production")`, `shiny::runApp("shiny/catch-options")` |
| CITES and IUCN | 75 min | Case studies | [slides](slides/managers/M2_01_CitesIucn.Rmd), `shiny::runApp("shiny/frameworks")` |
| Framework comparison | 60 min | CITES and IUCN | [slides](slides/managers/M2_02_Frameworks.Rmd), `shiny::runApp("shiny/frameworks")` |
| ERA/PSA ranking | 75 min | Case studies | [slides](slides/managers/M3_01_EraPsa.Rmd), `shiny::runApp("shiny/psa")` |
| Risk tolerance and catch advice | 75 min | Kobe framework | [slides](slides/managers/M3_02_RiskAdvice.Rmd), `shiny::runApp("shiny/risk-buffer")`, `shiny::runApp("shiny/catch-options")` |
| MCS | 75 min | Risk tolerance, or a measure already chosen | [slides](slides/managers/M4_01_Mcs.Rmd), `shiny::runApp("shiny/mcs")` |
| Stock-by-stock measures | 60 min | MCS | [slides](slides/managers/M4_02_StockMeasures.Rmd), `shiny::runApp("shiny/mcs")` |

## Scientist sessions

| Session | Suggested length | Before this session | Notebooks and slides |
|:---|:---|:---|:---|
| Case studies and operating model | 75 min | Project setup in the [README](../README.md#getting-started) | [01](../Rmd/01.0_ss-out.Rmd), [02](../Rmd/02.0_cond-om.Rmd), [case-study slides](slides/scientists/S1_01_CaseStudies.Rmd), [operating-model slides](slides/scientists/S1_02_OperatingModel.Rmd) |
| Priors and reference points | 75 min | Case studies and operating model | [03](../Rmd/03.0_priors.Rmd), [03.1](../Rmd/03.1_lh-indonesia.Rmd), [03.2](../Rmd/03.2_bsh-prior.Rmd), [slides](slides/scientists/S1_03_LifeHistory.Rmd), [`prior` app](../shiny/prior/app.R) |
| JABBA | 75 min | Operating model | [04](../Rmd/04.0_jabba.Rmd), [slides](slides/scientists/S2_01_JABBA.Rmd) |
| FLicc | 60 min | Case studies | [05](../Rmd/05.0_flicc-sim.Rmd), [05.1](../Rmd/05.1_flicc-bsh-io.Rmd), [slides](slides/scientists/S2_02_FLicc.Rmd) |
| Sensitivities and diagnostics | 75 min | JABBA | [06](../Rmd/06.0_diags.Rmd), [06.1](../Rmd/06.1_diags-3strands.Rmd), [06.2](../Rmd/06.2_diags-peelback.Rmd), [slides](slides/scientists/S3_01_Diagnostics.Rmd) |
| Compare the three oceans | 75 min | Operating model, and JABBA for the length bridge | [08](../Rmd/08.0_scenarios.Rmd), [09](../Rmd/09.0_jabba-len.Rmd), [slides](slides/scientists/S3_02_Oceans.Rmd) |
| Kobe, current state | 75 min | Case studies, and JABBA | [07](../Rmd/07.0_advice.Rmd), [07.1](../Rmd/07.1_kobe-bsh-io.Rmd), [slides](slides/scientists/S4_01_KobeFramework.Rmd) |
| Forecasts and advice | 60 min | Kobe, current state | [07.2](../Rmd/07.2_forecast-mvln-bsh-io.Rmd), [slides](slides/scientists/S4_02_Forecasts.Rmd) |

`04.1` recreates the ICCAT North Atlantic JABBA assessment. Use it with the methods check when that stock is on the table. `07.3`–`07.6` are the North Atlantic Kobe and forecast notebooks for the same check.

## Joint cases

| Session | Suggested length | Before this session | Slides |
|:---|:---|:---|:---|
| Cases, transfer, and expectations | One working day, or the time the host course has | Manager advice sessions and scientist status sessions that the cases will use | [slides](slides/joint/D5_01_Joint.Rmd) |

Other prepared stocks, participant cases, and discussion of what transfers to domestic assessments. Managers and scientists work together.

# One layout

This five-day layout places the sessions in the suggested order. Each day runs 09:00–16:00. Coffee is 15 minutes. Lunch is an hour. Move a session when the host course has a different number of days.

## Managers, reading advice

| Time | Session |
|:---|:---|
| 09:00–09:15 | Welcome |
| 09:15–10:30 | Case studies |
| 10:30–10:45 | Coffee |
| 10:45–12:00 | Kobe framework |
| 12:00–13:00 | Lunch |
| 13:00–14:15 | CITES and IUCN |
| 14:15–14:30 | Coffee |
| 14:30–15:30 | Framework comparison |
| 15:30–16:00 | Wrap up |

## Managers, status to a measure

| Time | Session |
|:---|:---|
| 09:00–09:15 | Recap |
| 09:15–10:30 | ERA/PSA ranking |
| 10:30–10:45 | Coffee |
| 10:45–12:00 | Risk tolerance and catch advice |
| 12:00–13:00 | Lunch |
| 13:00–14:15 | MCS |
| 14:15–14:30 | Coffee |
| 14:30–15:30 | Stock-by-stock measures |
| 15:30–16:00 | Close |

## Scientists, priors, length and biomass methods

| Time | Session |
|:---|:---|
| 09:00–09:15 | Welcome |
| 09:15–10:30 | Case studies and operating model |
| 10:30–10:45 | Coffee |
| 10:45–12:00 | Priors and reference points |
| 12:00–13:00 | Lunch |
| 13:00–14:15 | JABBA |
| 14:15–14:30 | Coffee |
| 14:30–15:30 | FLicc |
| 15:30–16:00 | Wrap up |

## Scientists, diagnostics, Kobe and forecasts

| Time | Session |
|:---|:---|
| 09:00–09:15 | Recap |
| 09:15–10:30 | Sensitivities and diagnostics |
| 10:30–10:45 | Coffee |
| 10:45–12:00 | Compare the three oceans |
| 12:00–13:00 | Lunch |
| 13:00–14:15 | Kobe, current state |
| 14:15–14:30 | Coffee |
| 14:30–15:30 | Forecasts and advice |
| 15:30–16:00 | Close |

## Joint cases

Managers and scientists together. [Slides](slides/joint/D5_01_Joint.Rmd).
