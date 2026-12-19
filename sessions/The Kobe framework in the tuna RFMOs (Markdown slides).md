---
title: "The Kobe framework of the tuna RFMOs"
subtitle: "What the plot standardised, and what it left to each Commission"
author: "Laurie Kell"
date: "2027"
---

# Motivation

**Harmonise how advice is communicated, but not how decisions are made**

- Standardises the presentation of current status and projections.

- Each Commission is left to decide i) which reference points, ii) what probabilities, and iii) time frames.

- **Plot:** Current stock status relative to reference points

- **Strategy Matrix (K2SM):** looks to the future, a common decision table of probabilities under alternative TACs or effort levels

::::: columns
::: {.column width="50%"}
![](../figs/kpp-bsh-iotc.png)
:::

::: {.column width="50%"}
![](../figs/ksm-bsh-iotc.png)
:::
:::::

::: notes
Indian Ocean blue shark (IOTC). Left: Kobe phase plot (current status). Right: Kobe II strategy matrix (probabilities under alternative catches).
:::

## The two Kobe products

|             | Kobe plot                     | Kobe II strategy matrix          |
|-------------|-------------------------------|----------------------------------|
| Question    | Where is the stock now?       | What happens if we do A, B or C? |
| Axes / rows | B/B~MSY~ vs F/F~MSY~          | Management option × time frame   |
| Output      | Quadrant (green, yellow, red) | P(meeting target) by year        |
| Uncertainty | Point, cloud or pie chart     | Probability in each cell         |

# How Commissions use it

## IOTC: targets and limits separated

- Resolution 15/10 sets interim reference points
  - Target: B~MSY~, F~MSY~
  - Limit: 0.4 B~MSY~ and 1.4 F~MSY~ (albacore, yellowfin, swordfish)
  - Default limit 0.2 B~0~ where MSY quantities cannot be estimated robustly
- Harvest control rules should "achieve Target Reference Points on average and avoid the Limit Reference Points with a high probability"
- **Target judged on the median; limit judged on the tail**

::: notes
Source: IOTC Resolution 15/10, para. 1-2 and Annex 1 para. 2. This is the clearest statement in any tuna RFMO measure of the median/tail distinction.
:::

## WCPFC: the Majuro plot

- x-axis: depletion, SB/SB~F=0~; red zone below the limit of 0.2 SB~F=0~
- y-axis: F/F~MSY~; orange above F~MSY~
- One point per model in the uncertainty grid, with the median highlighted
- Usually shown alongside the Kobe plot
- No Majuro plot for sharks: no agreed depletion reference points

::: notes
Sources: WCPFC-SC bigeye summary; WCPFC stock status updates. Some versions show grid members without estimation error, so the spread is structural only.
:::

## ICCAT: a counter-example

- Rec. 11-13 bases decisions on the Kobe quadrants
  - Green: "high probability" of staying green
  - Yellow or red: end overfishing and rebuild "in as short a period as possible"
- Objectives often framed as at least 60% probability of being in the green quadrant
- **A 60% probability of B \> B~MSY~ treats B~MSY~ as a limit, not a target**
- Same plot as IOTC, but a different part of the distribution decides the advice

::: notes
Sources: ICCAT Rec. 11-13; ICCAT compendium of recommendations. If the target were judged on the median, a stock fished at F_MSY would sit on the quadrant boundary half the time. Requiring 60% green forces fishing below F_MSY.
:::

## Tuna RFMOs

|   | Biomass limit | Target | Decision rule |
|----|----|----|----|
| IOTC | 0.4 B~MSY~ (or 0.2 B~0~) | B~MSY~ | Target on average; avoid limit with high probability |
| ICCAT | Stock-specific; B~MSY~ boundary drives action | Green quadrant | High (often ≥ 60%) probability of green |
| IATTC | S~0.5R0~ (h = 0.75) | S~MSY~ (dynamic) | If P(S \< S~LIMIT~) \> 10%: ≥ 50% chance of restoring S~MSY~ |
| WCPFC | 20% SB~F=0~ | Interim: 2012–15 depletion (BET, YFT) | Stay at or above interim depletion level |

::: notes
Sources: IOTC Res. 15/10; ICCAT Rec. 11-13; IATTC Res. C-16-02; WCPFC CMM 2023-01. IATTC triggers on the tail but sets recovery on the median. WCPFC does not use MSY for its biomass limit.
:::

## Kobe and Majuro plots disagree on what "low" means

- WCPO estimates of SB~MSY~/SB~F=0~
  - Yellowfin: median 0.21
  - Skipjack: median 0.17
- So WCPFC's limit (0.2 SB~F=0~) sits close to B~MSY~
- IOTC's limit is 0.4 B~MSY~
- **The same stock can look comfortable on one plot and near its limit on the other**

::: notes
Sources: NZ MPI Fisheries Assessment Plenary 2024, yellowfin and skipjack chapters (reporting WCPFC assessments). Suggested visual: Kobe and Majuro plots side by side for the same stock.
:::

# Issues

## MSY as target, threshold or limit

- In the Kobe plot B~MSY~ is the quadrant boundary, so it acts as a threshold
- Fishing at F~MSY~ leaves about half the probability mass outside the green quadrant
- "Green with high probability" therefore requires F \< F~MSY~
- MSY quantities move with selectivity and the gear mix, and depend on poorly estimated steepness
- **The boundaries of the plot are themselves uncertain and time-varying**

::: notes
Source: Maunder and Aires-da-Silva (2011), IATTC SAC-02. Lead into the recommendation: judge targets on medians and limits on calibrated tail probabilities.
:::

## Medians, tails, targets and limits

- Median: locates the stock in the plot; compared with **targets**
- Tail: probability of being overfished or of overfishing; compared with **limits**
- A weighting scheme that improves the median need not calibrate the tail
- Averaging point estimates across models shrinks the tails; pooling distributions preserves them
- **Statements about targets are robust to weighting; statements about limits are not**

::: notes
This is the argument of the ensemble-weighting paper (Wang, Punt, Kell and Zhang). IATTC's 10% rule is a tail statement; IOTC's "on average" is a median statement.
:::

## Choice of scenarios: weights decide the action

| EPO bigeye: F multiplier for P(F \< F~MSY~) | 95%  | 90%  | 80%  |
|---------------------------------------------|------|------|------|
| Base case only                              | 0.83 | 0.86 | 0.90 |
| A priori structural weights                 | 0.54 | 0.60 | 0.67 |
| Equal weights                               | 0.43 | 0.49 | 0.59 |

::: notes
Source: Maunder, Aires-da-Silva and Deriso (2012), IATTC SAC-03. Key message: the action is more sensitive to how structural uncertainty is weighted than to the probability level chosen. Weights: M 0.3/0.4/0.5 at 0.1/1/0.1; steepness 0.8/0.9/1.0 equal; mean length of old fish 175-195 cm at 0.1/0.5/1/0.5/0.1.
:::

## Choice of scenarios: North Atlantic shortfin mako 2026

- Three SS3 growth scenarios; one retained
  - Scenario 2 rejected: steepness 0.196 judged biologically implausible
  - Scenario 3 rejected: Mohn's rho (SSF) 5.4, anomalous R~0~ profile
- Status: SS3 scenario 1 at 50% weight, three JABBA runs share 50%
- Projections and Kobe II matrix: SS3 scenario 1 alone
- **Grid design, filtering and rejection are implicit weighting**

::: notes
Sources: SCRS/2026/009 §§3.2, 4.4, 5; SCRS/2026/178 p.2. Projections set recruitment deviations to zero, and the Kobe II matrix now sets the retention allowance. The Group rejected configurations, not the growth hypotheses behind them, and noted that one scenario does not represent the full uncertainty in growth.
:::

# Outcome

## Has it been successful?

- **For:** ISSF (November 2026): 70% of the 23 major tuna stocks at healthy abundance, none overfished, 96% not subject to overfishing
- **Against:**
  - Pons et al. (2017): status depended mostly on biology, price and exploitation history; enforced TACs did most to rebuild stocks
  - Success is judged against the Kobe quadrants, so the measure is partly circular
- **Verdict:** a successful common language for advice; less successful as a decision framework

::: notes
The move to management procedures (MSE-tested harvest strategies) is partly a response to the limits of the Kobe framework as a decision tool.
:::

## Recommendations for Kobe advice

1.  State whether each reference point is a target, threshold or limit
2.  Judge targets on the median and limits on calibrated tail probabilities
3.  Report how scenarios were chosen, filtered and weighted, as part of the advice
4.  Pool member distributions rather than averaging point estimates
5.  Use the same model set for status and for projections, or explain why not

## References

- [IOTC Secretariat (2015) Kobe plots and K2MSM. IOTC-2015-SMWS03-04a](https://iotc.org/sites/default/files/documents/2015/02/IOTC-2015-SMWS03-04a_-_Kobe_Plots_and_K2MSM.pdf)
- [IOTC (2014) Kobe plots. IOTC-2014-SMWS01-05b](https://iotc.org/sites/default/files/documents/2014/09/IOTC-2014-SMWS01-05b_-_KOBE_plots.pdf)
- [Restrepo, V. (2016) Fishing strategies and management terms in international organizations](https://gima.nsysu.edu.tw/var/file/265/1265/img/703/Dr.Restrepo_1.pdf)
- [IOTC Resolution 15/10](https://iotc.org/sites/default/files/documents/compliance/cmm/iotc_cmm_1510.pdf)
- [ICCAT Rec. 11-13](https://www.iccat.int/Documents/Recs/compendiopdf-e/2011-13-e.pdf)
- [ICCAT compendium of recommendations (2017)](https://www.iccat.int/com2017/DocENG/PLE_102_ENG.pdf)

## References (continued)

- [IATTC Resolution C-16-02](https://www.iattc.org/GetAttachment/79173db8-ebc3-49ca-9fa6-c46d0ffe5979/Harvest%20control%20rules)
- [WCPFC CMM 2023-01](https://cmm.wcpfc.int/sites/default/files/cmm_attachments/CMM%202023-01%20Tropical%20Tuna%20CMM.pdf)
- [WCPFC bigeye stock status summary](https://meetings.wcpfc.int/file/6621/download)
- [WCPFC stock status and fisheries update](https://meetings.wcpfc.int/file/19557/download)
- [NZ MPI (2024) Fisheries Assessment Plenary: yellowfin](https://www.mpi.govt.nz/dmsdocument/66432/direct)
- [NZ MPI (2024) Fisheries Assessment Plenary: skipjack](https://www.mpi.govt.nz/dmsdocument/66417/direct)

## References (continued)

- [Maunder & Aires-da-Silva (2011) IATTC SAC-02](https://www.iattc.org/GetAttachment/e90bd758-8774-4044-bba5-e0dc3fe794d9/SAC-02-PRES_Evaluation-of-Kobe-plot-and-matrix.pdf)
- [Maunder, Aires-da-Silva & Deriso (2012) IATTC SAC-03](https://www.iattc.org/getattachment/5aa96f17-8023-4086-9598-95a0a4cb4f35/SAC-03-PRES_Kobe-plot-and-strategy-matrix.pdf)
- ICCAT SCRS (2026) SCRS/2026/009 and SCRS/2026/178 (North Atlantic shortfin mako)
- [ISSF (2026) Status of the world fisheries for tuna, November 2026](https://www.iss-foundation.org/downloads/44060/?tmstv=1795317461)
- [Pons et al. (2017) Fish and Fisheries 18: 1–21](https://doi.org/10.1111/faf.12163)
