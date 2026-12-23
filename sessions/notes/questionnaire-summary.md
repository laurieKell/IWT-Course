# Pre-course questionnaire summary

Source: the pre-course questionnaire, 28 respondents. The raw spreadsheet is kept out of the repository because it includes names.  
Compared with `../timetable.md` and `aims-objectives-days-1-3-5.md`.

## Who is in the room

Mostly scientists and analysts, with a smaller manager / policy / CITES group.

| Role (multi-select) | n |
|:---|---:|
| Stock assessment scientist | 14 |
| Fisheries scientist / researcher | 13 |
| Data analyst | 11 |
| Shark and ray specialist | 7 |
| CITES / NDF-related | 4 |
| Policy / regulatory | 4 |
| Fisheries manager / decision-maker | 4 |
| Monitoring / data collection | 3 |

**Institutions:** NRIA/BRIN (~7), MMAF (~6), REKAM (~4), universities (~8), NGOs (WCS, WWF, Mobula Indonesia).

**Assessment experience:** most have assisted (14–16); few regularly lead or review (2–3). About half (14) have contributed to a CITES NDF.

## Capability

### R

| Level | n |
|:---|---:|
| Never used | 1 |
| Beginner (run with help) | 10 |
| Basic (modify scripts) | 8 |
| Intermediate | 7 |
| Advanced | 2 |

**19/28** are beginner–basic or never used R. Live demos and notebooks should assume assisted scripting.

### Methods (used independently)

Relative strength: length-based methods and LBSPR.  
Relative weakness: diagnostics, uncertainty, priors, PSA.

| Method | None | Concept | With support | Independent |
|:---|---:|---:|---:|---:|
| Length-based | 2 | 6 | 7 | 12 |
| LBSPR | 3 | 5 | 9 | 10 |
| JABBA | 3 | 8 | 9 | 7 |
| Production models | 2 | 8 | 10 | 7 |
| Kobe framework | 3 | 7 | 9 | 8 |
| CPUE GLM/GAM | 3 | 9 | 9 | 6 |
| Priors | 5 | 8 | 9 | 5 |
| PSA | 11 | 9 | 5 | 2 |
| Diagnostics | 5 | 8 | 11 | 3 |
| Uncertainty | 6 | 9 | 10 | 2 |

### Data they already hold

Catch (27), length / CPUE / species composition (24 each), effort (23), port sampling (20), sex/maturity (18), life history (13), trade (9), age (6).

Fishery type: bycatch 19, mixed 15, targeted 12.

### Species currently worked on

| Species | n |
|:---|---:|
| Hammerheads | 13 |
| Guitar / wedgefishes | 13 |
| Silky shark | 11 |
| Makos | 9 |
| Mobulids | 9 |
| Blue shark | 7 |
| Threshers | 6 |
| Oceanic whitetip | 5 |

National workloads skew coastal / CITES-listed more than oceanic blue shark (the course worked example).

## What they want

Coded from free-text goals (8a / 8d):

| Theme | Mentions |
|:---|---:|
| Advice → management / MCS / policy | 8 |
| Priors / life history | 6 |
| R / software pacing | 6 |
| Data prep / gaps / NA / QC | 6 |
| Length-based / LBSPR / FLicc | 4 |
| Model choice / sensitivity / diagnostics | 3 |
| CPUE / indices | 3 |
| JABBA / surplus production | 2 |
| Kobe / forecasts / advice | 2 |
| CITES / NDF | 2 |

**Named training problems:** multi-gear bycatch and data-limited cases (Bali Strait, Aceh, tuna associates); tuna / Auxis / RFMO data challenges; some demersal / export commodities.

**Bring own data:** Yes 9 · Possibly / Maybe 17 · No 2.

**Recurring delivery asks:** slow R walkthroughs; data-processing manual; how to choose among models when results conflict; what to do when length-based assumptions fail; link status → NDF / harvest advice.

## Course fit

Planned shape: Managers Days 1–2 (advice, CITES/IUCN, ERA/PSA, MCS) → Scientists Days 3–4 (SS3 OM, priors, JABBA, FLicc, diagnostics, Kobe forecasts) → shared Day 5 free-form cases.

| Attendee need | Fit | Implication |
|:---|:---|:---|
| Data-limited length + biomass methods | Strong | Days 3–4: FLicc + JABBA with SS3 truth check |
| Priors, sensitivity, diagnostics, uncertainty | Strong | Weakest self-rated skills; scientists Sessions 1–3 |
| Kobe status, forecasts, advice | Strong | Managers Day 1 + scientists Day 4 |
| CITES / NDF + management translation | Partial | Managers Day 1 CITES/IUCN; bridge explicitly on Day 5 |
| ERA/PSA for bycatch ranking | Strong gap-fill | 11/28 have no PSA experience; Managers Day 2 |
| National / multi-gear bycatch cases | Depends on Day 5 | Worked example is IOTC BSH; attendees want hammerhead, guitarfish, silky, local bycatch |
| Data prep, gaps, NA, QC | Gap | Not a dedicated block — add short starter + offline manual |
| R paced for beginners | Risk | 19/28 low R confidence; several asked not to rush |
| CPUE standardisation | Out of scope | Interest exists; keep as awareness unless Day 5 expands |
| Day 1 intros + Day 5 expectations check | aims-objectives-days-1-3-5.md | Use welcome/wrap slots; prompt from themes above |

## Recommended focus tweaks

1. **Day 1** — Open with self-introductions and hoped-for outcomes (`aims-objectives-days-1-3-5.md`); key prompts to data limits, NDF, bycatch, and R confidence. Capture expectations for a last-day check-back.
2. **Days 3–4** — Prefixed data-prep vignette (gaps/NA, length QC) before FLicc; keep knit-ready notebooks; pair advanced helpers with beginners.
3. **Day 5** — Cluster national cases (hammerhead/silky length, guitarfish, tuna-bycatch sharks, NDF advice). Use BSH notebooks as templates, not the only stock.
