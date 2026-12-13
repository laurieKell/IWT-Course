# Hierarchical scientific–management framework

Data / information needs, assessment products, and monitoring–control–surveillance (MCS) requirements side by side — so managers and scientists can discuss **value of information (VoI)**, **value of control (VoC)**, and **risk equivalence**.

**Risk equivalence:** allowed risk of missing targets or breaching limits stays the same across tiers. Thin data does **not** justify higher risk; it usually means stronger control, wider precaution, or both — unless better information reduces uncertainty enough to support the same risk with less blunt measures.

**VoI:** what new data would buy (narrower status, better method tier, less reliance on priors).  
**VoC:** what tighter MCS would buy (same conservation outcome when status is uncertain).  
Often the choice is not “more science *or* more control” but which mix keeps risk equivalent at acceptable cost.

Worked course methods: life-history / ERA–PSA → FLicc (length) → JABBA3 (catch ± index) → SS3 as validation truth (not re-run in class).

---

## Master table

| Tier | What you have (minimum) | Scientific product (examples) | Advice you can defend | Information needs (VoI — invest here to move up or shrink uncertainty) | MCS / control needs (VoC — keep risk equivalent at this tier) | Risk-equivalence rule of thumb |
|:---:|:---|:---|:---|:---|:---|:---|
| **0** | Species ID, fishery overlap, expert/life-history only | Qualitative ranking; ERA/PSA productivity × susceptibility; CITES/IUCN listing context | Ranked concern; trigger for measures; **no** Kobe cell from rank alone | Taxonomy & gear overlap; post-release mortality; basic life history (FishLife / regional); which fleets interact | Retention bans / no-retention; gear bans or modifications; move-on; trade documentation; high observer or EMS coverage where retention is prohibited | Treat as high uncertainty: prefer **strong, simple controls**; do not invent B/Bmsy or F/Fmsy from a score |
| **1** | + reliable length samples (snapshot or short series) | Length indicators; FLicc / LBSPR-type SPR and F/M; selectivity check | Current exploitation signal vs SPR or F proxy; sensitivity to growth/M | Representative lengths (sex, fleet, area); growth, Lmat, M/K or equivalent; sampling design & coverage | Landing inspections for size composition; discard monitoring; enforcement of size/gear rules if used; verify that sampled catch = managed catch | SPR/F proxies are assumption-heavy: **wider buffers** or default-to-precaution if dome-shaped sel / non-equilibrium suspected |
| **2** | + catch (or removals) time series; little or no index | Catch-only / prior-heavy biomass model (JABBA3 PMPD or strong priors); heuristics on depletion | Order-of-magnitude K, MSY; highly prior-dependent status — use with explicit CV | Catch reconstruction (IUU, discards, species mix); prior justification (r, K, B1/K); process for updating priors | Catch documentation & verification; port sampling; capacity limits / effort caps; closed seasons; trade tracking if landings under-reported | Status often **artefact of priors**: management weight on **controls and monitoring of removals**, not on the point estimate alone |
| **3** | + relative abundance index (CPUE or survey) | JABBA3 (or similar) catch + CPUE; Kobe status & simple forecasts | B/Bmsy, F/Fmsy with uncertainty; F=0 vs F=Fmsy projections | Index standardisation; shared systematics across fleets; SE floor / process error; retrospective & residual diagnostics | Effort/logbook verification tied to the index fleet; VMS/AIS for effort; observer coverage for catch composition of indexed fleets; compliance with catch/effort limits | Same Kobe language as data-rich advice; **intervals and diagnostics** decide whether the cell is usable; if index breaks, drop tier or widen precaution |
| **4** | + size/age composition time series; integrated model | SS3 (or equivalent); composition + index + catch; MVLN / Hessian uncertainty | Full status, reference points, structured forecasts; validation “truth” for simpler methods | Age/size sampling design; ageing QA; fleet structure; model diagnostics (3 strands); external check vs simpler methods | Fleet-specific catch & effort QA; observer/EMS programmes sized to composition needs; MCS sufficient to make catch & discards match what the model assumes | Risk can be expressed as probabilities in Kobe/K2SM; **VoI** is often refining selectivity/M; **VoC** still required so removals match advice |

---

## How to use the table in discussion

### 1. Value of information (columns “Information needs”)

Ask: *If we spent the next unit of budget on data, which cell’s uncertainty would fall enough to change the measure?*

Examples:

| Investment | Typical effect |
|:---|:---|
| Species composition & discards | Can move Tier 0→1 or clean Tier 2 catch |
| Length programme | Enables FLicc / Tier 1; checks JABBA selectivity story |
| CPUE standardisation / new index | Enables Tier 3; reduces prior dominance |
| Composition + ageing | Enables Tier 4; validates Tiers 1–3 |

VoI is high when better data would **change the control**, not only shrink a credible interval.

### 2. Value of control (columns “MCS / control needs”)

Ask: *If status stays uncertain, what control buys the same risk reduction as a better assessment?*

Examples:

| Control | When it substitutes for information |
|:---|:---|
| No-retention + high compliance monitoring | Tier 0–1 oceanic sharks with ERA concern |
| Effort/catch caps with verification | Tier 2–3 when priors or CPUE contested |
| Spatial/seasonal closures | When overlap (susceptibility) drives risk more than Fmsy precision |
| Trade / CDS measures | When landings or IUU dominate catch uncertainty |

VoC is high when compliance is weak: more assessment without MCS often fails risk equivalence.

### 3. Risk equivalence (last column)

Across tiers, keep a fixed risk tolerance (e.g. probability of being overfished / subject to overfishing, or of not rebuilding in time). Then:

- **More uncertainty → more precautionary measure or stronger MCS**, not a higher allowed catch “because we don’t know”.  
- Moving up a tier only relaxes controls if uncertainty and compliance both support the same risk.  
- ERA rank and Fmsy prior are the **same biology** on different scales; they should not tell opposite stories without an explicit reason.

---

## One-page checklist (managers + scientists together)

| Question | VoI lens | VoC lens |
|:---|:---|:---|
| What tier are we actually in (not the tier we wish for)? | List missing data that block the next tier | List controls that already assume that tier |
| What decision is on the table this year? | Will new data arrive before the decision? | Can a control be implemented before the decision? |
| What is the risk tolerance? | Does the assessment report a probability or only a point? | Does the measure keep that risk if the point is wrong? |
| What fails first? | Index break, catch bias, prior dominance, length non-rep. | Non-compliance, misreporting, effort creep |
| After the course practicals | Prior → FLicc → JABBA → vs SS3: which tier did each product support? | For that tier, which MCS line in the table is non-negotiable? |

---

## IOTC shark examples (illustrative)

| Stock / situation | Likely tier today | Science emphasis | MCS emphasis (risk equivalence) |
|:---|:---|:---|:---|
| Blue shark (assessed; SS3 + JABBA history) | 3–4 | Index + catch QA; diagnostics; forecasts | Catch/effort verification for indexed fleets; measures consistent with Kobe advice |
| Shortfin mako (low productivity) | 2–3 + strong productivity prior / ERA | Priors and sensitivity; do not ignore low Fmsy | Precautionary catch/effort or retention rules until status intervals are usable |
| Oceanic whitetip / threshers (ERA, retention bans) | 0–1 | Life history + susceptibility; monitoring of ban effectiveness | Compliance with retention prohibition; observer/EMS; trade controls — **VoC dominates** |

---

## Link to course sessions

| Course block | Use this table for |
|:---|:---|
| Managers Day 1 (ES / Kobe / CITES) | Which tier does the executive summary imply? What is missing for a Kobe cell? |
| Managers Day 2 (ERA/PSA, risk, MCS) | VoI vs VoC; draft measure + monitoring for one stock |
| Scientists Day 3 (priors, FLicc, JABBA) | Which tier each notebook product supports |
| Scientists Day 4 (diags, truth, forecasts) | When to stay at tier vs claim a higher tier |
| Joint Day 5 | Fill the table for a participant’s stock |

Related notes: `specification-indonesia.md`, HAF risk-equivalence language in studies/haf, notebooks `02_assessment`, `04_prior`, `07`–`09`, `14`–`15`.
