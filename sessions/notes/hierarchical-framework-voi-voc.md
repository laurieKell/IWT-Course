---
title: "Hierarchical Scientific Advice Frameworks"
output:
  html_document:
    toc: false
  pdf_document:
    geometry: "landscape,margin=1.5cm"
  word_document: default
---

```{=html}
<style>
/* Wide tiers table: scroll on screen; landscape page when printing HTML */
.tiers-landscape { overflow-x: auto; width: 100%; }
.tiers-landscape table { width: max-content; min-width: 100%; font-size: 0.85rem; }
@media print {
  @page { size: A4 landscape; margin: 1.2cm; }
}
</style>
```

# Hierarchical Scientific Advice Frameworks

A hierarchical (or tiered) scientific advice framework matches the assessment method—and the advice—to the data that are available. Lower tiers use limited information (e.g. life histories, lengths) and provide precautionary, often qualitative or proxy-based, products. Higher tiers add catch, abundance indices, and size or age composition, and support status relative to reference points plus forecasts of alternative measures.

The aim is not to push every stock to the top tier, but to be explicit about which tier a stock is in, what that tier can and cannot claim, and what would be needed to move up—and what benefit that would bring. That means summarising information needs, suitable methods, and monitoring–control–surveillance (MCS). Managers and scientists can then discuss **value of information (VoI)**, **value of control (VoC)**, and **risk equivalence**.

- **VoI:** Economic and social benefits of better data and knowledge. A more precise status estimate should allow higher yield for the same level of precaution (same risk of breaching a limit).

- **VoC:** Economic and social benefits of better MCS. If measures are implemented as intended and respond to stock variation and assessment uncertainty, conservation outcomes can be held even when status is uncertain.

Often the choice is not “more science *or* more control” but a mix that keeps risk acceptable.

- **Risk equivalence:** The risk of missing targets or breaching limits stays the same across tiers, information quality, and assessment method. Limited data does **not** justify higher risk; it usually means stronger control, greater precaution, or both.

------------------------------------------------------------------------

## Assessment Tiers

Each row adds data to the row above. **VoI** = what to invest in to climb or shrink uncertainty. **MCS** = controls that keep risk equivalent at that tier. **Risk** = how to treat uncertainty in the advice.

::: tiers-landscape
| Tier | Information | Methods | Advice | VoI | MCS | Risk |
|:-------:|:------------|:----------|:----------|:----------|:----------|:----------|
| **0** | Species; life history; habitat/fishery overlap | ERA/PSA; CITES/IUCN | Rankings, and priorities | Life history (FishLife / regional); gear–habitat overlap; post-release mortality | Retention / gear bans; move-on; observer or EMS where bans apply | High uncertainty → **robust, simple controls** |
| **1** | \+ length samples | Length indicators; FLicc/LBSPR | SPR or *F* proxy; selectivity | Representative lengths (sex, fleet, area); $L_{mat}$, *M*, *k* | Size sampling; discard monitoring; size / gear rules | Proxies are assumption-heavy → **buffers** |
| **2** | \+ catch (removals) time series | Catch-only, i.e. JABBA with strong priors | MSY but status prior-dependent | Catch reconstruction (IUU, discards, mix); justify *r*, *K*, $B_1/K$ | Catch verification; port sampling; effort / catch caps; closed seasons | Status→ **artefact of priors**, how to update? |
| **3** | \+ abundance index (CPUE or survey) | JABBA catch + index; status and forecasts | $B/B_{\mathrm{MSY}}$, $F/F_{\mathrm{MSY}}$ with uncertainty | Index standardisation | Effort verification (VMS/AIS); observers on index fleets; catch / effort compliance | **Kobe framework** |
| **4** | \+ size/age composition | SS3,  integrated model | Status relative to, reference points,  forecasts | Size compostion sampling | Fleet catch and effort | **Kobe framework** |
:::

The course uses these numbers throughout. FAO numbers its tiers the other way: 1 is a formal assessment accepted as reliable, 2 is status inferred from a surplus-production model, and 3 is weight of evidence ([FAO 2025](https://doi.org/10.4060/cd5538en)). FAO tiers also depend on who did the assessment, so the two do not match one to one.

------------------------------------------------------------------------

### 1. Value of information (column VoI)

I*f budget increased how would this affect the advice framework, i.e. how would data reduce uncertainty and measures available chnage?*

| Investment | Typical effect |
|:------------------------------|:----------------------------------------|
| Species composition and discards | Move Tier 0→1, or clean Tier 2 catch |
| Length programme | Enables FLicc / Tier 1; checks JABBA selectivity |
| CPUE standardisation / new index | Enables Tier 3; reduces prior dominance |
| Composition and ageing | Enables Tier 4; validates Tiers 1–3 |

VoI is high when better data would **change the control**, not only reduce an uncertainty interval.

### 2. Value of control (column MCS)

*If status is uncertain, what control would reduce risk?*

| Control | Where information is lacking |
|:----------------|:------------------------------------------------------|
| Non-retention, with  compliance monitoring | Tier 0–1 where ERA flags concern |
| Effort or catch caps with verification | Tier 2–3 when priors or CPUE are uncertain |
| Spatial / seasonal closures | When overlap (susceptibility) drives risk more than $F_{\mathrm{MSY}}$ |
| Trade measures, Catch Documentation Scheme | When landings or IUU uncertain |

VoC is high when compliance is weak: assessment without appropriate MCS will fail risk equivalence.

### 3. Risk equivalence (column Risk)

Keep a fixed risk tolerance (e.g. probability of being overfished / subject to overfishing, or of not rebuilding in time). Then:

- **More uncertainty → more precautionary measure or stronger MCS**, not a higher allowed catch “because we don’t know”.
- Moving up a tier only relaxes controls if uncertainty and compliance both support the same risk.
- ERA ranks and $F_{\mathrm{MSY}}$ proxies should be based on the **same biology;** so should not tell different stories without an good reason.

------------------------------------------------------------------------

## Managers + Scientists

| Question | VoI lens | VoC lens |
|:-----------------------|:-----------------------|:-----------------------|
| What tier are we actually in (not the tier we wish for)? | Missing data that block the next tier | Controls that already assume that tier |
| What decision is on the table this year? | Will new data arrive before the decision? | Can a control be implemented before the decision? |
| What is the risk tolerance? | Probability or only a point? | Does the measure keep that risk if the point is wrong? |
| What fails first? | Index break, catch bias, prior dominance, non-representative lengths | Non-compliance, misreporting, effort creep |
| After the course practicals | Prior → FLicc → JABBA → vs SS3: which tier did each product support? | For that tier, which MCS line is non-negotiable? |

------------------------------------------------------------------------

## IOTC shark examples (illustrative)

| Stock / situation | Likely tier today | Science emphasis | MCS emphasis (risk equivalence) |
|:---------------|:---------------|:---------------|:-----------------------|
| Blue shark (SS3 + JABBA history) | 3–4 | Index and catch QA; diagnostics; forecasts | Catch / effort verification for indexed fleets; measures consistent with Kobe advice |
| Shortfin mako (low productivity) | 2–3 + strong productivity prior / ERA | Priors and sensitivity; do not ignore low $F_{\mathrm{MSY}}$ | Precautionary catch / effort or retention until status intervals are usable |
| Oceanic whitetip / threshers (ERA, retention bans) | 0–1 | Life history and susceptibility; ban effectiveness | Compliance with retention prohibition; observer / EMS; trade controls — **VoC dominates** |

------------------------------------------------------------------------

## Link to course sessions

| Course block | Use this table for |
|:-----------------------------|:-----------------------------------------|
| Managers, reading advice (ES / Kobe / CITES) | Which tier does the executive summary imply? What is missing for a Kobe cell? |
| Managers, status to a measure (ERA/PSA, risk, MCS) | VoI vs VoC; draft measure and monitoring for one stock |
| Scientists, methods (priors, FLicc, JABBA) | Which tier each notebook product supports |
| Scientists, diagnostics and advice (diags, truth, forecasts) | When to stay at a tier vs claim a higher one |
| Joint cases | Fill the table for a participant’s stock |

Related: [casestudies-iotc](casestudies-iotc.md), notebooks `01`–`04`, `05.1`, `06`–`08`, `07.1`.
