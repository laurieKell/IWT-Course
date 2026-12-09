# IWT course

Attendee materials for the IOTC managers and scientists courses. The worked example is blue shark: read a fitted SS3 assessment, condition an operating model, then fit JABBA3 and FLicc and put the result on a Kobe plot.

| | |
|:---|:---|
| [Timetable](timetable.md) | Five days: managers, then scientists |
| [Tutorial](tutorial.md) | Operating model, then a simulated length fit |
| [References](references.md) | Software and papers |
| [Outline](course-outline.md) | Aims and the IOTC shark summaries |
| [Case studies](casestudies-iotc.md) | Stocks used in class |

## Getting started

Open `IWT-Course.Rproj`. Knit the notebooks from `Rmd/`. From that folder the data path is `../data/<stock>`.

Each stock folder holds `Report.sso` and an `RData/` extract (`stk`, `u`, `kb`, `crv`, `lns`, `meta`).

| Stock id | Stock |
|:---|:---|
| `bsh-iotc` | Indian Ocean blue shark |
| `bsh-natl` | North Atlantic blue shark |
| `bsh-satl` | South Atlantic blue shark |
| `sma-natl` | North Atlantic shortfin mako |
| `sma-satl` | South Atlantic shortfin mako |

The class path uses blue shark. `01` also reads shortfin mako. Later notebooks leave mako out.

## Notebooks

| Notebook | What it does |
|:---|:---|
| [01_ss-out](Rmd/01_ss-out.Rmd) | Read a fitted SS3 folder and save the extracts |
| [02_cond-om](Rmd/02_cond-om.Rmd) | Condition the blue shark operating models |
| [03_bsh-prior](Rmd/03_bsh-prior.Rmd) | Life-history prior for \(r\) |
| [04_jabba](Rmd/04_jabba.Rmd) | JABBA3 with priors from the operating-model equilibrium |
| [05_flicc-sim](Rmd/05_flicc-sim.Rmd) | Simulate lengths and fit FLicc |
| [05.1_flicc-bsh-io](Rmd/05.1_flicc-bsh-io.Rmd) | FLicc on Indian Ocean blue shark lengths |
| [06_diags](Rmd/06_diags.Rmd) | Index residuals and process deviations |
| [06.1_diags-3strands](Rmd/06.1_diags-3strands.Rmd) | Three-strand diagnostic checklist |
| [06.2_diags-peelback](Rmd/06.2_diags-peelback.Rmd) | Retrospective, hindcast, and backtest |
| [07_advice](Rmd/07_advice.Rmd) | Kobe status, phase plot, catch relative to MSY |
| [07.1_kobe-bsh-io](Rmd/07.1_kobe-bsh-io.Rmd) | MVLN cloud, JABBA Kobe, Kobe II strategy matrix |
| [07.2_forecast-mvln-bsh-io](Rmd/07.2_forecast-mvln-bsh-io.Rmd) | Projections at \(F = 0\) and \(F = F_{MSY}\) |
| [08_scenarios](Rmd/08_scenarios.Rmd) | Indian Ocean, North Atlantic, and South Atlantic |
| [09_jabba-len](Rmd/09_jabba-len.Rmd) | JABBA3 selectivity from the simulated lengths |

`07.1` and `07.2` use the Indian Ocean extract, `data/bsh-iotc`.
