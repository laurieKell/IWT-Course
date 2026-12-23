This is the reference list for the IWT/IOTC course.

The notebooks cite the same works from the shared BibTeX file [`references.bib`](../references.bib). Use the keys in that file, for example `@winker2018jabba` or `[@taylor2021r4ss]`. Knit a notebook to print the works it cites. Keep this page for the longer notes on software, package citation files, and assessment documents.

## Software

**diags.** Kell, L.T. *Diagnostics for stock assessment methods.* R package. https://github.com/flr/diags. Stock Synthesis readers are the files `diags-SS` and `readU-SS` named in the package `DESCRIPTION`. No `CITATION` file, and no journal paper is named in the `DESCRIPTION` or `README`.

**FLBRP.** Mosqueira, I., Kell, L.T. and Scott, F. *Reference points for fisheries management.* R package. http://flr-project.org/FLBRP. No `CITATION` file. The FLR framework paper is Kell et al. (2007), under FLCore.

**FLCore (FLR).** Kell, L.T., Mosqueira, I., Grosjean, P., Fromentin, J-M., Garcia, D., Hillary, R., Jardim, E., Mardle, S., Pastoors, M.A., Poos, J.J., Scott, F. and Scott, R.D. (2007). FLR: an open-source framework for the evaluation and development of management strategies. *ICES Journal of Marine Science* 64: 640–646. https://doi.org/10.1093/icesjms/fsm012. This is the citation requested in `FLCore/inst/CITATION`. Package URL: http://flrproject.org/FLCore. Package authors in the `DESCRIPTION`: Mosqueira, I., Kell, L.T. and Grosjean, P.

**FLasher.** Mosqueira, I. and Scott, F. *Projection and forecasting of fish populations, stocks and fleets.* R package. https://github.com/flr/FLasher. No `CITATION` file and no journal paper in the `DESCRIPTION`.

**FLicc.** Winker, H. *Length-interval catch-curve models in TMB.* R package. Copyright: Food and Agriculture Organization of the United Nations. https://github.com/Henning-Winker/FLicc. User guide: https://henning-winker.github.io/FLicc/FLicc_user_guide.html. No `CITATION` file. The `DESCRIPTION` says the models are inspired by fishblicc; that paper is Medley (2025), under Stock assessment methods.

**FLife.** Kell, L. *Methods for modelling life history traits.* R package. https://github.com/flr/FLife. No `CITATION` file and no journal paper in the `DESCRIPTION`.

**FishLife.** Thorson, J.T., Maureaud, A.A., Frelat, R., Mérigot, B., Bigman, J.S., Friedman, S.T., Palomares, M.L.D., Pinsky, M.L., Price, S.A. and Wainwright, P. (2023). Identifying direct and indirect associations among traits by merging phylogenetic comparative methods and structural equation models. *Methods Ecol. Evol.* https://doi.org/10.1111/2041-210X.14076. The package `README` says to cite this paper when using the software, and prints the volume and pages as “n/a”. Software archive: https://doi.org/10.5281/zenodo.7590994. Package URL: https://github.com/James-Thorson-NOAA/FishLife. Earlier analyses shipped in the same package are Thorson (2020) and Thorson et al. (2017), under Life history and priors.

**ggplotFL.** Mosqueira, I. and Kell, L.T. *Using ggplot2 in FLR.* R package. http://flr-project.org/ggplotFL. No separate paper. Cite FLR as Kell et al. (2007), under FLCore.

**JABBA.** Winker, H., Carvalho, F. and Kapur, M. (2018). JABBA: Just Another Bayesian Biomass Assessment. *Fisheries Research* 204: 275–288. https://www.sciencedirect.com/science/article/pii/S0165783618300845. This is the reference given in the package `README`. Package authors: Winker, H., Carvalho, F. and Kapur, M. https://github.com/jabbamodel/JABBA.

**JABBA3.** Winker, H. *Bayesian state-space surplus production models in RTMB.* R package. https://github.com/Henning-Winker/JABBA3. No journal paper is named in the `DESCRIPTION` or `README`. The `README` traces JABBA 1.x to Winker et al. (2018), above.

**kobe.** Kell, L.T. *Tools for scientific fisheries management advice.* R package for the Kobe II framework (fishing mortality below \(F_{MSY}\), biomass above \(B_{MSY}\)). No URL and no journal paper in the `DESCRIPTION`.

**r4ss.** Taylor, I.G., Doering, K.L., Johnson, K.F., Wetzel, C.R. and Stewart, I.J. (2021). Beyond visualizing catch-at-age models: lessons learned from the r4ss package about software to support stock assessments. *Fisheries Research* 239: 105924. https://doi.org/10.1016/j.fishres.2021.105924. This is the citation requested in the package `CITATION` file. https://github.com/r4ss/r4ss. https://r4ss.github.io/r4ss/.

**RTMB.** Kristensen, K. *R bindings for TMB.* R package. https://github.com/kaskr/RTMB. The `DESCRIPTION` points to Kristensen et al. (2016), below, and to Thygesen et al. (2017), *Environmental and Ecological Statistics* (https://doi.org/10.1007/s10651-017-0372-4). Volume and pages for Thygesen et al. are not in the `DESCRIPTION`.

**ss3diags2.** Winker, H., Cardinale, M., Kell, L.T. and Mosqueira, I. *Stock Synthesis diagnostics and data extraction in FLR.* R package. https://github.com/Henning-Winker/ss3diags2. User guide: https://henning-winker.github.io/ss3diags2/. No `CITATION` file. The diagnostics paper named in the package is Carvalho et al. (2021), under Diagnostics.

**ss3om.** Mosqueira, I. *Tools for conditioning fisheries operating models using Stock Synthesis 3.* R package. https://github.com/flr/ss3om. No journal paper in the `DESCRIPTION`.

**sstruth.** *sstruth: tools and helpers for SS3-related workflows and analysis.* https://github.com/laurieKell/sstruth (course `README`). The installed `DESCRIPTION` leaves the author as the placeholder “Your Name” and does not request a paper.

**Stock Synthesis (SS3).** Methot, R.D. and Wetzel, C.R. (2013). Stock synthesis: a biological and statistical framework for fish stock assessment and fishery management. *Fisheries Research* 142: 86–99. https://doi.org/10.1016/j.fishres.2012.10.012. The paper is the citation in the `ss3diags2` reference list; the DOI is the one printed in the literature cited of IOTC–2025–SC28–ES17. Software, as named by the `r4ss` `README` and by Rice (2025): https://github.com/nmfs-ost/ss3-source-code and https://nmfs-ost.github.io/ss3-website/. The `r4ss` `DESCRIPTION` names the author as Richard D. Methot.

**TMB.** Kristensen, K., Nielsen, A., Berg, C.W., Skaug, H. and Bell, B.M. (2016). TMB: automatic differentiation and Laplace approximation. *Journal of Statistical Software* 70(5): 1–21. https://doi.org/10.18637/jss.v070.i05. Cited by the FLicc reference list and by the RTMB `DESCRIPTION`. FLicc and JABBA3 are built on TMB and RTMB.

## Stock assessment methods

**Hordyk, A., Ono, K., Valencia, S., Loneragan, N. and Prince, J. (2015).** A novel length-based empirical estimation method of spawning potential ratio (SPR), and tests of its performance, for small-scale, data-poor fisheries. *ICES Journal of Marine Science* 72(1): 217–231. https://doi.org/10.1093/icesjms/fsu004. Cited in the FLicc reference list. The FLicc `README` describes LBSPR as one of the models FLicc generalises.

**Hordyk, A.R., Ono, K., Prince, J.D. and Walters, C.J. (2016).** A simple length-structured model based on life history ratios and incorporating size-dependent selectivity: application to spawning potential ratios for data-poor stocks. *Canadian Journal of Fisheries and Aquatic Sciences* 73(12): 1787–1799. https://doi.org/10.1139/cjfas-2015-0422. Cited in the FLicc reference list.

**Medley, P.A.H. (2025).** A new Bayesian catch curve stock assessment model for the analysis of length data from multi-gear fisheries. *ICES Journal of Marine Science* 82(12): fsaf224. https://doi.org/10.1093/icesjms/fsaf224. R package fishblicc: https://github.com/PaulAHMedley/fishblicc. This is the citation in the FLicc reference list. The FLicc `README` prints the author as Medley, P.A.

**Methot, R.D. and Wetzel, C.R. (2013).** Stock synthesis: a biological and statistical framework for fish stock assessment and fishery management. *Fisheries Research* 142: 86–99. https://doi.org/10.1016/j.fishres.2012.10.012. See also Stock Synthesis under Software.

**Winker, H., Carvalho, F. and Kapur, M. (2018).** JABBA: Just Another Bayesian Biomass Assessment. *Fisheries Research* 204: 275–288. https://www.sciencedirect.com/science/article/pii/S0165783618300845. The JABBA `README` names Fox, Schaefer, and Pella–Tomlinson as the production functions. A separate bibliographic entry for Pella and Tomlinson was not in the local sources.

**Winker, H., Carvalho, F., Thorson, J.T., Kell, L.T., Parker, D., Kapur, M., Sharma, R., Booth, A.J. and Kerwath, S.E. (2020).** JABBA-Select: incorporating life history and fisheries’ selectivity into surplus production models. *Fisheries Research* 222: 105355. Cited in the JABBA3 reference list. No DOI is given there. This is the selectivity form used when lengths enter JABBA3 through an exploitable-biomass curve.

## Diagnostics

**Carvalho, F., Winker, H., Courtney, D., Kapur, M., Kell, L., Cardinale, M., Schirripa, M., Kitakado, T., Yemane, D., Piner, K.R., Maunder, M.N., Taylor, I., Wetzel, C.R., Doering, K., Johnson, K.F. and Methot, R.D. (2021).** A cookbook for using model diagnostics in integrated stock assessments. *Fisheries Research* 240: 105959. Cited in the `ss3diags2` reference list and in `man/sma.Rd`. No DOI is given there.

**Hurtado-Ferro, F., Szuwalski, C.S., Valero, J.L., Anderson, S.C., Cunningham, C.J., Johnson, K.F., Licandeo, R., McGilliard, C.R., Monnahan, C.C., Muradian, M.L., Ono, K., Vert-Pre, K.A., Whitten, A.R. and Punt, A.E. (2015).** Looking in the rear-view mirror: bias and retrospective patterns in integrated, age-structured stock assessment models. *ICES Journal of Marine Science* 72: 99–110. Cited in the `ss3diags2` reference list. No DOI is given there.

**Kell, L.T. and Winker, H. (2023).** Model validation for selection and weighting of scenarios. ICCAT SCRS/2023/122. Listed in Appendix 3 of the 2023 ICCAT blue shark stock assessment meeting report. Volume and pages were not in that document list.

**Kell, L.T., Kimoto, A. and Kitakado, T. (2016).** Evaluation of the prediction skill of stock assessment using hindcasting. *Fisheries Research* 183: 119–127. Cited in the `ss3diags2` reference list. No DOI is given there.

**Kell, L.T., Sharma, R., Kitakado, T., Winker, H., Mosqueira, I., Cardinale, M. and Fu, D. (2021).** Validation of stock assessment methods: is it me or my model talking? *ICES Journal of Marine Science* 78(6): 2244–2255. Cited in the JABBA3 reference list. No DOI is given there.

**Trijoulet, V., Albertsen, C.M., Kristensen, K., Legault, C.M., Miller, T.J. and Nielsen, A. (2023).** Model validation for compositional data in stock assessment models: calculating residuals with correct properties. *Fisheries Research* 257: 106487. https://doi.org/10.1016/j.fishres.2022.106487. Cited in the `ss3diags2` and FLicc reference lists for one-step-ahead residuals.

## Life history and priors

**Gislason, H., Pope, J.G., Rice, J.C. and Daan, N. (2008).** Coexistence in North Sea fish communities: implications for growth and natural mortality. *ICES Journal of Marine Science* 65(4): 514–530. The comment in the FLife source (`R/backup/lhPar.R`) gives the pages as “514–30”. No DOI is given there. The priors notebook names this as the Gislason natural-mortality formula. FLife’s default \(M\) option is Gislason.

**Murua et al. (2018).** IOTC–2018–SC21–14. The course outline identifies this document as the 2018 ecological risk assessment (a productivity–susceptibility analysis) cited in the IOTC executive summaries. The full author list, document title, and URL were not in the local course text.

**SPMpriors.** Winker, H. *SPM prior generation with FishLife.* R package. https://github.com/Henning-Winker/SPMpriors. The `README` (Joint Research Centre, 2020) says the \(r\) and shape priors for a Pella–Tomlinson model come from an age-structured equilibrium (Winker et al. 2020, under Stock assessment methods) applied to FishLife draws (Thorson 2020). No journal paper of its own is named.

**Thorson, J.T. (2020).** Predicting recruitment density dependence and intrinsic growth rate for all fishes worldwide using a data-integrated life-history model. *Fish and Fisheries* 21(2): 237–251. https://doi.org/10.1111/faf.12427. Cited in the FishLife `README` and in the JABBA3 reference list. This is the FishLife analysis that supplies the life-cycle parameters, including steepness and intrinsic growth rate.

**Thorson, J.T., Munch, S.B., Cope, J.M. and Gao, J. (2017).** Predicting life history parameters for all fishes worldwide. *Ecological Applications* 27(8): 2262–2276. https://doi.org/10.1002/eap.1606. Cited in the FishLife `README` as the original phylogenetic factor analysis of FishBase size, growth, maturity, and mortality.

**Thorson, J.T., Maureaud, A.A., Frelat, R., Mérigot, B., Bigman, J.S., Friedman, S.T., Palomares, M.L.D., Pinsky, M.L., Price, S.A. and Wainwright, P. (2023).** Identifying direct and indirect associations among traits by merging phylogenetic comparative methods and structural equation models. *Methods Ecol. Evol.* https://doi.org/10.1111/2041-210X.14076. Volume and pages are “n/a” in the FishLife `README`. See also FishLife under Software.

## Kobe advice

**ICCAT.** Stock assessments and the Kobe advice framework used by the tuna RFMOs. https://www.iccat.int/en/assess.html. Named in the course outline. The `kobe` package describes the same framework and does not name a journal paper.

**Indian Ocean Tuna Commission.** Status summaries for tuna and species impacted by IOTC fisheries, including the shark executive summaries used in the course. https://iotc.org/science/status-summary-species-tuna-and-tuna-species-under-iotc-mandate-well-other-species-impacted-iotc. Supporting-information PDFs (biology, measures, catch) sit on the same page; species links are in [casestudies-iotc](notes/casestudies-iotc.md).

**Indian Ocean Tuna Commission. Resolution 15/10.** Named in the course outline as the resolution that sets a target and a limit for tunas. Sharks in the same outline have no adopted reference points, so \(B_{MSY}\) and \(F_{MSY}\) are a benchmark. The resolution title and URL were not in the local course text.

**Kell, L., Rice, J., Courtney, D. and Winker, H. (2023).** Approximation of Kobe posteriors from Stock Synthesis for North Atlantic blue shark. *Collective Volume of Scientific Papers ICCAT* 80(4): 837–858 (SCRS/2023/143). Cited in the `ss3diags2` reference list. The `ss3diags2` `README` uses this, with `ss3om::ssmvln()`, for the joint multivariate lognormal approximation of SS3 uncertainty.

**Walter, J. and Winker, H. (2020).** Projections to create Kobe 2 Strategy Matrix using the multivariate log-normal approximation for Atlantic yellowfin tuna. *Collective Volume of Scientific Papers ICCAT* 76(6): 725–739 (SCRS/2019/145). Cited in the `ss3diags2` reference list.

**Winker, H., Kell, L.T., Fu, D., Sharma, R., Courtney, D., Carvalho, F., Schirripa, M. and Walter, J. (2019).** A rapid approach to approximate Kobe posteriors from age-structured assessment models with applications to North Atlantic shortfin mako. ICCAT SCRS/2019/093. Cited in the `ss3diags2` reference list. Volume and pages were not given there.

## Blue shark assessments

*Prionace glauca.* The course operating models are the Indian Ocean, North Atlantic, and South Atlantic assessments.

### Indian Ocean (IOTC)

**Indian Ocean Tuna Commission (2025).** Executive summary: blue shark (*Prionace glauca*). IOTC–2025–SC28–ES17. Appendix 23 of the Scientific Committee report. https://iotc.org/sites/default/files/content/Stock_status/2025/English/IOTC-2025-SC28-ES17_BSHE.pdf. SS3 base case, with JABBA as a sensitivity, catch and CPUE 1950–2023. \(F/F_{MSY}\) 0.39 (0.21–0.57), \(SB/SB_{MSY}\) 2.22 (1.76–2.68). The literature cited in this summary does not name the 2025 JABBA working paper.

**Rice, J. (2025).** Stock assessment of blue shark (*Prionace glauca*) in the Indian Ocean using Stock Synthesis. IOTC–2025–WPEB21(AS)–30. 21st Working Party on Ecosystems and Bycatch, 9–13 September 2025, Sète. Joel Rice Consulting. The executive summary cites this document as the base-case model (IOTC–2025–WPEB21(AS)–30). A URL was not printed on the title page of the local copy.

**Rice, J. (2025).** Catch estimates of blue shark (*Prionace glauca*) in the IOTC area. IOTC–2025–WPEB21(AS)–28. Named in the literature cited of IOTC–2025–SC28–ES17. Venue, volume, and URL were not given in that list.

**Rigby, C.L., Barreto, R., Carlson, J., Fernando, D., Fordham, S., Francis, M.P., Herman, K., Jabado, R.W., Liu, K.M., Marshall, A., Pacoureau, N., Romanov, E., Sherley, R.B. and Winker, H. (2019).** *Prionace glauca*. *The IUCN Red List of Threatened Species* 2019: e.T39381A2915850. https://dx.doi.org/10.2305/IUCN.UK.2019-3.RLTS.T39381A2915850.en. Cited in IOTC–2025–SC28–ES17 for the global Red List category (Near Threatened).

### North Atlantic (ICCAT)

**ICCAT (2024–2025).** BSH — blue shark (*Prionace glauca*). *ICCAT Report 2024–2025 (II)*, section 13.14. https://www.iccat.int/Documents/SCRS/ExecSum/BSH_ENG.pdf. North and South Atlantic status from the 2023 assessment (data through 2021), SS3 and JABBA combined. North: \(B_{2021}/B_{MSY}\) 1.00 (0.75–1.31), \(F_{2021}/F_{MSY}\) 0.70 (0.50–0.93), MSY 32,689 t. The summary cites the data-preparatory meeting as Anon. (2023c) and the assessment meeting as Anon. (2023d). The full Anon. (2023c) reference was not in the pages of the local executive summary.

**Anonymous (2023).** Report of the 2023 ICCAT Blue Shark Stock Assessment Meeting (17–21 July, hybrid, Madrid). Cited as Anon. (2023d) in the executive summary above. Collective Volume volume and pages were not printed on the local copy (`ss3/docs/BSH_SA_ENG.pdf`).

**Courtney, D., Fernandez, C., Rice, J., Cardoso, L.G. and Kikuchi, E. (2023).** Preliminary Stock Synthesis (SS3) model runs conducted for North Atlantic blue shark (1971–2021). ICCAT SCRS/2023/128. Authors and title as listed in Appendix 3 of the 2023 assessment meeting report. Volume and pages were not in that list.

**Fernandez, C. (2023).** JABBA runs for the North Atlantic blue shark. ICCAT SCRS/2023/124. Authors and title as listed in Appendix 3 of the 2023 assessment meeting report. Volume and pages were not in that list.

**Kell, L., Rice, J., Courtney, D. and Winker, H. (2023).** Approximation of Kobe posteriors from Stock Synthesis for North Atlantic blue shark. *Collective Volume of Scientific Papers ICCAT* 80(4): 837–858 (SCRS/2023/143). See Kobe advice.

### South Atlantic (ICCAT)

**ICCAT (2024–2025).** Same executive summary as the North Atlantic entry. South: \(B_{2021}/B_{MSY}\) 1.29 (0.89–1.81), \(F_{2021}/F_{MSY}\) 1.03 (0.45–1.55), MSY 27,711 t. https://www.iccat.int/Documents/SCRS/ExecSum/BSH_ENG.pdf.

**Gustavo-Cardoso, L., Kikuchi, E., Rice, J., Courtney, D., Sant’Ana, R., Leite Mourato, B. and Fernandez, C. (2023).** South Atlantic blue shark stock assessment 1971–2021 using Stock Synthesis. ICCAT SCRS/2023/120. Authors and title as listed in Appendix 3 of the 2023 assessment meeting report. Volume and pages were not in that list.

**Sant’Ana, R., Mourato, B., Cardoso, L.G., Kimoto, A. and Ortiz, M. (2023).** South Atlantic blue shark stock: Just Another Bayesian Biomass Assessment. ICCAT SCRS/2023/127. Authors and title as listed in Appendix 3 of the 2023 assessment meeting report. Volume and pages were not in that list.
