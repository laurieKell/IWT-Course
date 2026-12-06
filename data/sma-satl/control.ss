#V3.30.22.1;_fast(opt);_compile_date:_Jan 30 2024;_Stock_Synthesis_by_Richard_Methot_(NOAA)_using_ADMB_13.1
#_Stock_Synthesis_is_a_work_of_the_U.S._Government_and_is_not_subject_to_copyright_protection_in_the_United_States.
#_Foreign_copyrights_may_apply._See_copyright.txt_for_more_information.
#_User_support_available_at:NMFS.Stock.Synthesis@noaa.gov
#_User_info_available_at:https://vlab.noaa.gov/group/stock-synthesis
#_Source_code_at:_https://github.com/nmfs-ost/ss3-source-code
#C file created using the SS_writectl function in the R package r4ss
#C file write time: 2020-03-30 14:33:05
#_data_and_control_files: data.dat // control.ss_new
0  # 0 means do not read wtatage.ss; 1 means read and use wtatage.ss and also read and use growth parameters
1  #_N_Growth_Patterns (Growth Patterns, Morphs, Bio Patterns, GP are terms used interchangeably in SS3)
1 #_N_platoons_Within_GrowthPattern 
#_Cond 1 #_Platoon_within/between_stdev_ratio (no read if N_platoons=1)
#_Cond sd_ratio_rd < 0: platoon_sd_ratio parameter required after movement params.
#_Cond  1 #vector_platoon_dist_(-1_in_first_val_gives_normal_approx)
#
4 # recr_dist_method for parameters:  2=main effects for GP, Area, Settle timing; 3=each Settle entity; 4=none (only when N_GP*Nsettle*pop==1)
1 # not yet implemented; Future usage: Spawner-Recruitment: 1=global; 2=by area
1 #  number of recruitment settlement assignments 
0 # unused option
#GPattern month  area  age (for each settlement assignment)
 1 1 1 0
#
#_Cond 0 # N_movement_definitions goes here if Nareas > 1
#_Cond 1.0 # first age that moves (real age at begin of season, not integer) also cond on do_migration>0
#_Cond 1 1 1 2 4 10 # example move definition for seas=1, morph=1, source=1 dest=2, age1=4, age2=10
#
1 #_Nblock_Patterns
 1 #_blocks_per_pattern 
# begin and end years of blocks
 1970 1970
#
# controls for all timevary parameters 
1 #_time-vary parm bound check (1=warn relative to base parm bounds; 3=no bound check); Also see env (3) and dev (5) options to constrain with base bounds
#
# AUTOGEN
 1 1 1 1 1 # autogen: 1st element for biology, 2nd for SR, 3rd for Q, 4th reserved, 5th for selex
# where: 0 = autogen time-varying parms of this category; 1 = read each time-varying parm line; 2 = read then autogen if parm min==-12345
#
#_Available timevary codes
#_Block types: 0: P_block=P_base*exp(TVP); 1: P_block=P_base+TVP; 2: P_block=TVP; 3: P_block=P_block(-1) + TVP
#_Block_trends: -1: trend bounded by base parm min-max and parms in transformed units (beware); -2: endtrend and infl_year direct values; -3: end and infl as fraction of base range
#_EnvLinks:  1: P(y)=P_base*exp(TVP*env(y));  2: P(y)=P_base+TVP*env(y);  3: P(y)=f(TVP,env_Zscore) w/ logit to stay in min-max;  4: P(y)=2.0/(1.0+exp(-TVP1*env(y) - TVP2))
#_DevLinks:  1: P(y)*=exp(dev(y)*dev_se;  2: P(y)+=dev(y)*dev_se;  3: random walk;  4: zero-reverting random walk with rho;  5: like 4 with logit transform to stay in base min-max
#_DevLinks(more):  21-25 keep last dev for rest of years
#
#_Prior_codes:  0=none; 6=normal; 1=symmetric beta; 2=CASAL's beta; 3=lognormal; 4=lognormal with biascorr; 5=gamma
#
# setup for M, growth, wt-len, maturity, fecundity, (hermaphro), recr_distr, cohort_grow, (movement), (age error), (catch_mult), sex ratio 
#_NATMORT
3 #_natM_type:_0=1Parm; 1=N_breakpoints;_2=Lorenzen;_3=agespecific;_4=agespec_withseasinterpolate;_5=BETA:_Maunder_link_to_maturity;_6=Lorenzen_range
 #_Age_natmort_by sex x growthpattern (nest GP in sex)
 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.098 0.095 0.092 0.09 0.088 0.086 0.085 0.084 0.083 0.082 0.081 0.08 0.08 0.079 0.078 0.078 0.078 0.077 0.077 0.077 0.076 0.076 0.076 0.076 0.076 0.076 0.075 0.075 0.075 0.075 0.075 0.075
 0.309 0.198 0.157 0.138 0.127 0.121 0.117 0.114 0.112 0.111 0.11 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109 0.109
#
1 # GrowthModel: 1=vonBert with L1&L2; 2=Richards with L1&L2; 3=age_specific_K_incr; 4=age_specific_K_decr; 5=age_specific_K_each; 6=NA; 7=NA; 8=growth cessation
0 #_Age(post-settlement) for L1 (aka Amin); first growth parameter is size at this age; linear growth below this
999 #_Age(post-settlement) for L2 (aka Amax); 999 to treat as Linf
-999 #_exponential decay for growth above maxage (value should approx initial Z; -999 replicates 3.24; -998 to not allow growth above maxage)
0  #_placeholder for future growth feature
#
0 #_SD_add_to_LAA (set to 0.1 for SS2 V1.x compatibility)
0 #_CV_Growth_Pattern:  0 CV=f(LAA); 1 CV=F(A); 2 SD=F(LAA); 3 SD=F(A); 4 logSD=F(A)
#
4 #_maturity_option:  1=length logistic; 2=age logistic; 3=read age-maturity matrix by growth_pattern; 4=read age-fecundity; 5=disabled; 6=read length-maturity
#_Age_Fecundity by growth pattern
 0 0 0 0 0 0 0 0 0.16 2.66 4.38 4.76 5 4.78 4.98 5.08 5.18 5.26 5.32 5.38 5.44 5.5 5.54 5.58 5.62 5.66 5.68 5.72 5.74 5.76 5.78 5.8 5.82 5.82 5.84 5.86 5.86 5.88 5.88 5.88 5.9 5.9
7 #_First_Mature_Age
# NOTE: maturity options 4 and 5 cause fecundity_at_length to be ignored, but parameters still needed 
4 #_fecundity_at_length option:(1)eggs=Wt*(a+b*Wt);(2)eggs=a*L^b;(3)eggs=a*Wt^b; (4)eggs=a+b*L; (5)eggs=a+b*W
0 #_hermaphroditism option:  0=none; 1=female-to-male age-specific fxn; -1=male-to-female age-specific fxn
1 #_parameter_offset_approach for M, G, CV_G:  1- direct, no offset**; 2- male=fem_parm*exp(male_parm); 3: male=female*exp(parm) then old=young*exp(parm)
#_** in option 1, any male parameter with value = 0.0 and phase <0 is set equal to female parameter
#
#_growth_parms
#_ LO HI INIT PRIOR PR_SD PR_type PHASE env_var&link dev_link dev_minyr dev_maxyr dev_PH Block Block_Fxn
# Sex: 1  BioPattern: 1  NatMort
# Sex: 1  BioPattern: 1  Growth
 -50 100 65.65 0 0 0 -3 0 0 0 0 0 0 0 # L_at_Amin_Fem_GP_1
 1 500 392.93 0 0 0 -2 0 0 0 0 0 0 0 # L_at_Amax_Fem_GP_1
 0.001 2 0.11 0 0 0 -3 0 0 0 0 0 0 0 # VonBert_K_Fem_GP_1
 0.001 5 0.2 0 0 0 -4 0 0 0 0 0 0 0 # CV_young_Fem_GP_1
 0.001 5 0.1 0 0 0 -4 0 0 0 0 0 0 0 # CV_old_Fem_GP_1
# Sex: 1  BioPattern: 1  WtLen
 0 3 3.114e-05 0 0 0 -99 0 0 0 0 0 0 0 # Wtlen_1_Fem_GP_1
 2 4 2.7243 0 0 0 -99 0 0 0 0 0 0 0 # Wtlen_2_Fem_GP_1
# Sex: 1  BioPattern: 1  Maturity&Fecundity
 0 400 246.04 0 0 0 -99 0 0 0 0 0 0 0 # Mat50%_Fem_GP_1
 -2 4 -0.2243 3 0 0 -99 0 0 0 0 0 0 0 # Mat_slope_Fem_GP_1
 0 3 1.9198 0 0 0 -3 0 0 0 0 0 0 0 # Eggs_intercept_Fem_GP_1
 0 10 0.033 0 0 0 -3 0 0 0 0 0 0 0 # Eggs_slope_len_Fem_GP_1
# Sex: 2  BioPattern: 1  NatMort
# Sex: 2  BioPattern: 1  Growth
 -100 100 66.49 0 0 0 -3 0 0 0 0 0 0 0 # L_at_Amin_Mal_GP_1
 1 500 251.155 0 0 0 -2 0 0 0 0 0 0 0 # L_at_Amax_Mal_GP_1
 0.001 2 0.35 0 0 0 -3 0 0 0 0 0 0 0 # VonBert_K_Mal_GP_1
 0.001 5 0.2 0 0 0 -4 0 0 0 0 0 0 0 # CV_young_Mal_GP_1
 0.001 5 0.1 0 0 0 -4 0 0 0 0 0 0 0 # CV_old_Mal_GP_1
# Sex: 2  BioPattern: 1  WtLen
 0 3 3.1142e-05 0 0 0 -99 0 0 0 0 0 0 0 # Wtlen_1_Mal_GP_1
 2 4 2.7243 0 0 0 -99 0 0 0 0 0 0 0 # Wtlen_2_Mal_GP_1
# Hermaphroditism
#  Recruitment Distribution 
#  Cohort growth dev base
 0.1 10 1 0 0 0 -1 0 0 0 0 0 0 0 # CohortGrowDev
#  Movement
#  Platoon StDev Ratio 
#  Age Error from parameters
#  catch multiplier
#  fraction female, by GP
 0.01 0.99 0.5 0 0 0 -99 0 0 0 0 0 0 0 # FracFemale_GP_1
#  M2 parameter for each predator fleet
#
#_no timevary MG parameters
#
#_seasonal_effects_on_biology_parms
 0 0 0 0 0 0 0 0 0 0 #_femwtlen1,femwtlen2,mat1,mat2,fec1,fec2,Malewtlen1,malewtlen2,L1,K
#_ LO HI INIT PRIOR PR_SD PR_type PHASE
#_Cond -2 2 0 0 -1 99 -2 #_placeholder when no seasonal MG parameters
#
3 #_Spawner-Recruitment; Options: 1=NA; 2=Ricker; 3=std_B-H; 4=SCAA; 5=Hockey; 6=B-H_flattop; 7=survival_3Parm; 8=Shepherd_3Parm; 9=RickerPower_3parm
0  # 0/1 to use steepness in initial equ recruitment calculation
0  #  future feature:  0/1 to make realized sigmaR a function of SR curvature
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn #  parm_name
        0.0001            20       5.15216             7            99             0          1          0          0          0          0          0          0          0 # SR_LN(R0)
          0.01             1          0.62             0          1000             0         -2          0          0          0          0          0          0          0 # SR_BH_steep
             0             2      0.384377             0             0             0         -6          0          0          0          0          0          0          0 # SR_sigmaR
            -5             5             0             0             0             0        -99          0          0          0          0          0          0          0 # SR_regime
             0             2             0             0             0             0        -99          0          0          0          0          0          0          0 # SR_autocorr
#_no timevary SR parameters
1 #do_recdev:  0=none; 1=devvector (R=F(SSB)+dev); 2=deviations (R=F(SSB)+dev); 3=deviations (R=R0*dev; dev2=R-f(SSB)); 4=like 3 with sum(dev2) adding penalty
1993 # first year of main recr_devs; early devs can precede this era
2020 # last year of main recr_devs; forecast devs start in following year
2 #_recdev phase 
1 # (0/1) to read 13 advanced options
 -10 #_recdev_early_start (0=none; neg value makes relative to recdev_start)
 4 #_recdev_early_phase
 1 #_forecast_recruitment phase (incl. late recr) (0 value resets to maxphase+1)
 1 #_lambda for Fcast_recr_like occurring before endyr+1
 1969.8 #_last_yr_nobias_adj_in_MPD; begin of ramp
 2009.4 #_first_yr_fullbias_adj_in_MPD; begin of plateau
 2022.6 #_last_yr_fullbias_adj_in_MPD
 2022.7 #_end_yr_for_ramp_in_MPD (can be in forecast to shape ramp, but SS3 sets bias_adj to 0.0 for fcast yrs)
 0.7741 #_max_bias_adj_in_MPD (typical ~0.8; -3 sets all years to 0.0; -2 sets all non-forecast yrs w/ estimated recdevs to 1.0; -1 sets biasadj=1.0 for all yrs w/ recdevs)
 0 #_period of cycles in recruitment (N parms read below)
 -5 #min rec_dev
 5 #max rec_dev
 0 #_read_recdevs
#_end of advanced SR options
#
#_placeholder for full parameter lines for recruitment cycles
# read specified recr devs
#_Yr Input_value
#
# all recruitment deviations
#  1983E 1984E 1985E 1986E 1987E 1988E 1989E 1990E 1991E 1992E 1993R 1994R 1995R 1996R 1997R 1998R 1999R 2000R 2001R 2002R 2003R 2004R 2005R 2006R 2007R 2008R 2009R 2010R 2011R 2012R 2013R 2014R 2015R 2016R 2017R 2018R 2019R 2020R 2021F 2022F 2023F 2024F
#  -0.370051 -0.386176 -0.44249 -0.478811 -0.519652 -0.610429 -0.661201 -0.544208 -0.284346 -0.121125 -0.537365 -0.388832 -0.219744 -0.594358 -0.635285 -0.426629 0.0785819 -0.383109 -0.308941 0.0509984 -0.0100988 -0.0190066 0.347178 0.247114 0.153448 0.185587 0.291553 0.729597 0.308747 -0.0438705 0.768113 0.678808 -0.467765 0.155167 0.226885 -0.093533 -0.0640681 -0.0291726 -0.163905 0.341563 0 0
#
#Fishing Mortality info 
0.03 # F ballpark value in units of annual_F
-1999 # F ballpark year (neg value to disable)
3 # F_Method:  1=Pope midseason rate; 2=F as parameter; 3=F as hybrid; 4=fleet-specific parm/hybrid (#4 is superset of #2 and #3 and is recommended)
4 # max F (methods 2-4) or harvest fraction (method 1)
4  # N iterations for tuning in hybrid mode; recommend 3 (faster) to 5 (more precise if many fleets)
#
#_initial_F_parms; for each fleet x season that has init_catch; nest season in fleet; count = 2
#_for unconstrained init_F, use an arbitrary initial catch and set lambda=0 for its logL
#_ LO HI INIT PRIOR PR_SD  PR_type  PHASE
 0.0001 0.2 0.00770815 -4.86 0.1 3 1 # InitF_seas_1_flt_2JPN_LL
 0.0001 0.2 0.00276568 -5.2983 0.1 3 1 # InitF_seas_1_flt_3BRA-URY_LL
#
# F rates by fleet x season
# Yr:  1971 1972 1973 1974 1975 1976 1977 1978 1979 1980 1981 1982 1983 1984 1985 1986 1987 1988 1989 1990 1991 1992 1993 1994 1995 1996 1997 1998 1999 2000 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024
# seas:  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
# SPN_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.000358846 0 0.0278043 0.0646881 0.0481814 0.0303113 0.0394254 0.0707239 0.052341 0.111778 0.16286 0.157857 0.122983 0.111761 0.133975 0.152211 0.100818 0.143475 0.0872791 0.0729997 0.0787033 0.0722775 0.0654079 0.0905451 0.112319 0.131953 0.101038 0.094377 0.0902025 0.0683094 0.0750456 0.0981892 0.105923 0.121052 0.0957793 0.0822761 0.0877374 0.0275591 0.0235724
# JPN_LL 0.00518749 0.00311938 0.0119014 0.0023014 0.00265271 0.000470791 0.0134945 0.00863549 0.0159097 0.0136086 0.0123584 0.0427674 0.0155497 0.0301242 0.0380491 0.0326324 0.0190106 0.0453804 0.0580448 0.0549607 0.0541988 0.048716 0.0712392 0.1459 0.188174 0.0627084 0.0316652 0.0373742 0.0216805 0.0346054 0.00744998 0.0179842 0.0156498 0.0526861 0 0 0.00838347 0.0127471 0.0114119 0.010475 0.0119517 0.0261702 0.0110468 0.0164221 0.00925133 0.0074165 0.0102322 0.0105524 0.00686925 0.00104388 0.00198854 0.000674614 0.000594748 0.000508712
# BRA-URY_LL 0.000912179 0.000715267 0.000953077 0.00275885 0.00304571 0.00215842 0.00227455 0.00218429 0.00310846 0.00950053 0.00610522 0.0141825 0.0207289 0.0270786 0.0187598 0.0118461 0.0124268 0.0145668 0.0155445 0.024809 0.0189147 0.0353637 0.0277088 0.0205148 0.0292276 0.0247753 0.0503508 0.0669013 0.012824 0.0598645 0.10407 0.0619297 0.107823 0.0956122 0.12824 0.0514607 0.0356901 0.0281552 0.0324422 0.0236671 0.035534 0.031077 0.0407583 0.0358498 0.0221667 0.0178932 0.0458458 0.0715033 0.147137 0.117258 0.108615 0.133264 0.0256368 0.0219282
# POR_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.00702806 0.00770809 0.014262 0.0106583 0.01142 0.0372846 0.0135582 0.00547912 0.0622294 0.00129518 0.024807 0.0498213 0.0359861 0.0291714 0.0431944 0.0278904 0.0320437 0.0132541 0.010032 0.00949643 0.0113652 0.0288637 0.0398762 0.0258014 0.0225488 0.0446806 0.0376728 0.0396604 0.0417411 0.0357028
# ZAF_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.0172204 0.010614 0.00617345 0.0137372 0.0107435 0.00947793 0.0602734 0.0233841 0.0298134 0.0207495 0.00368224 0.0340764 0.029407 0.0327318 0.0221253 0.0540253 0.0322117 0.0332142 0.033082 0.0397187 0.0205232 0.0555371 0.0900657 0.106743 0.0765734 0.0765962 0.0631718 0.031779 0.0141945 0.0220915 0.0223525 0.0262814 0.0224795
# CTP_LL 0 0 0 0 0 0 0 0 0 0 0.00736665 0.00906679 0.00415216 0.00264128 0.00721216 0.00750701 0.00611775 0.00347502 0.00314833 0.00429062 0.0101428 0.00561437 0.00382727 0.00822905 0.0120907 0.0174402 0.0217904 0.0219278 0.0347778 0.0267382 0.0194853 0.023861 0.0135478 0.0292419 0.0367711 0.0255464 0.0207851 0.0163785 0.0145866 0.0171499 0.0222012 0.0165435 0.0171982 0.0171446 0.0154145 0.0101282 0.0105554 0.00867327 0.0063338 0.00838503 0.00612498 0.00497561 0.00212637 0.00181877
# NAM_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.000148971 0 0 0.0576155 0.0468665 0.0648272 0.185942 0.155789 0.123097 0.0359276 0.00278768 0.0358534 0.0346698 0.0600193 0.000999833 0.101932 0.067414 0.0942909 0.0243143 0.126769 0 0.13583 0.0960299 0.124511 0.077948 0.0666721
# OTH_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.00349977 0.00483111 0.00263293 0.00329402 0.00249169 0.0104144 0.0218617 0.0401563 0.00292678 0.0281257 0.0344826 0.0159206 0.0128371 0.0108643 0.0109962 0.00197898 0.00418485 0.0102309 0.010357 0.0114773 0.0123136 0.00134978 0.0028779 0.00401687 0.0120774 0.00312324 0.00242625 0.000330891 0.00123001 0.00397848 0.00227655 0.00194723
# OTH 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 5.14447e-05 4.4381e-05 6.18809e-06 9.05797e-06 0.00701526 0.00192267 0.00135547 0.00264861 0.00210767 0.00242583 0.00384404 0.00207774 0.00180915 0.0036935 0.0028468 0.0025175 0.00509626 0.012279 0.00232016 0.00667191 0.00419686 0.0108596 0.000839525 0.0001311 0.00674664 0.00575439 0.00372307 0.00329872 0.00124515 0.00151017 0.0196551 0.00103317 0.00121967 0.00457412 0.00147143 0.000531808 3.91186e-05 3.34597e-05
#
#_Q_setup for fleets with cpue or survey data
#_1:  fleet number
#_2:  link type: (1=simple q, 1 parm; 2=mirror simple q, 1 mirrored parm; 3=q and power, 2 parm; 4=mirror with offset, 2 parm)
#_3:  extra input for link, i.e. mirror fleet# or dev index number
#_4:  0/1 to select extra sd parameter
#_5:  0/1 for biasadj or not
#_6:  0/1 to float
#_   fleet      link link_info  extra_se   biasadj     float  #  fleetname
         1         1         0         0         0         1  #  SPN_LL
         3         1         0         0         0         1  #  BRA-URY_LL
         5         1         0         0         0         1  #  ZAF_LL
         6         1         0         0         0         1  #  CTP_LL
        10         1         0         0         0         1  #  JPN_index_TB1
        11         1         0         0         0         1  #  JPN_index_TB2
-9999 0 0 0 0 0
#
#_Q_parms(if_any);Qunits_are_ln(q)
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
           -15            15      -5.46451             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_SPN_LL(1)
           -15            15      -5.18301             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_BRA-URY_LL(3)
           -15            15      -5.09563             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_ZAF_LL(5)
           -15            15      -5.44334             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_CTP_LL(6)
           -15            15      -5.55734             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_JPN_index_TB1(10)
           -15            15      -5.75872             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_JPN_index_TB2(11)
#_no timevary Q parameters
#
#_size_selex_patterns
#Pattern:_0;  parm=0; selex=1.0 for all sizes
#Pattern:_1;  parm=2; logistic; with 95% width specification
#Pattern:_5;  parm=2; mirror another size selex; PARMS pick the min-max bin to mirror
#Pattern:_11; parm=2; selex=1.0  for specified min-max population length bin range
#Pattern:_15; parm=0; mirror another age or length selex
#Pattern:_6;  parm=2+special; non-parm len selex
#Pattern:_43; parm=2+special+2;  like 6, with 2 additional param for scaling (mean over bin range)
#Pattern:_8;  parm=8; double_logistic with smooth transitions and constant above Linf option
#Pattern:_9;  parm=6; simple 4-parm double logistic with starting length; parm 5 is first length; parm 6=1 does desc as offset
#Pattern:_21; parm=2+special; non-parm len selex, read as pairs of size, then selex
#Pattern:_22; parm=4; double_normal as in CASAL
#Pattern:_23; parm=6; double_normal where final value is directly equal to sp(6) so can be >1.0
#Pattern:_24; parm=6; double_normal with sel(minL) and sel(maxL), using joiners
#Pattern:_2;  parm=6; double_normal with sel(minL) and sel(maxL), using joiners, back compatibile version of 24 with 3.30.18 and older
#Pattern:_25; parm=3; exponential-logistic in length
#Pattern:_27; parm=special+3; cubic spline in length; parm1==1 resets knots; parm1==2 resets all 
#Pattern:_42; parm=special+3+2; cubic spline; like 27, with 2 additional param for scaling (mean over bin range)
#_discard_options:_0=none;_1=define_retention;_2=retention&mortality;_3=all_discarded_dead;_4=define_dome-shaped_retention
#_Pattern Discard Male Special
 24 0 0 0 # 1 SPN_LL
 24 0 0 0 # 2 JPN_LL
 24 0 0 0 # 3 BRA-URY_LL
 24 0 0 0 # 4 POR_LL
 24 0 0 0 # 5 ZAF_LL
 24 0 0 0 # 6 CTP_LL
 24 0 0 0 # 7 NAM_LL
 15 0 0 2 # 8 OTH_LL
 15 0 0 6 # 9 OTH
 15 0 0 2 # 10 JPN_index_TB1
 15 0 0 2 # 11 JPN_index_TB2
#
#_age_selex_patterns
#Pattern:_0; parm=0; selex=1.0 for ages 0 to maxage
#Pattern:_10; parm=0; selex=1.0 for ages 1 to maxage
#Pattern:_11; parm=2; selex=1.0  for specified min-max age
#Pattern:_12; parm=2; age logistic
#Pattern:_13; parm=8; age double logistic. Recommend using pattern 18 instead.
#Pattern:_14; parm=nages+1; age empirical
#Pattern:_15; parm=0; mirror another age or length selex
#Pattern:_16; parm=2; Coleraine - Gaussian
#Pattern:_17; parm=nages+1; empirical as random walk  N parameters to read can be overridden by setting special to non-zero
#Pattern:_41; parm=2+nages+1; // like 17, with 2 additional param for scaling (mean over bin range)
#Pattern:_18; parm=8; double logistic - smooth transition
#Pattern:_19; parm=6; simple 4-parm double logistic with starting age
#Pattern:_20; parm=6; double_normal,using joiners
#Pattern:_26; parm=3; exponential-logistic in age
#Pattern:_27; parm=3+special; cubic spline in age; parm1==1 resets knots; parm1==2 resets all 
#Pattern:_42; parm=2+special+3; // cubic spline; with 2 additional param for scaling (mean over bin range)
#Age patterns entered with value >100 create Min_selage from first digit and pattern from remainder
#_Pattern Discard Male Special
 10 0 0 0 # 1 SPN_LL
 10 0 0 0 # 2 JPN_LL
 10 0 0 0 # 3 BRA-URY_LL
 10 0 0 0 # 4 POR_LL
 10 0 0 0 # 5 ZAF_LL
 10 0 0 0 # 6 CTP_LL
 10 0 0 0 # 7 NAM_LL
 10 0 0 0 # 8 OTH_LL
 10 0 0 0 # 9 OTH
 10 0 0 0 # 10 JPN_index_TB1
 10 0 0 0 # 11 JPN_index_TB2
#
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
# 1   SPN_LL LenSelex
            40           405       176.701           130            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_SPN_LL(1)
           -15            15      -11.3942      -3.29584            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_SPN_LL(1)
            -4            12       8.89206       7.16891            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_SPN_LL(1)
           -15            15       7.09909       6.80239            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_SPN_LL(1)
          -999            15      -491.998           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_SPN_LL(1)
           -15            20       -3.9739      -6.90675            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_SPN_LL(1)
# 2   JPN_LL LenSelex
            40           405       72.5412           130            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_JPN_LL(2)
           -15            15      -1.15698      -3.29584            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_JPN_LL(2)
            -4            12       4.95121       7.16891            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_JPN_LL(2)
           -15            15       7.02695       6.80239            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_JPN_LL(2)
          -999            15      -491.998           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_JPN_LL(2)
           -15            20        -3.919      -6.90675            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_JPN_LL(2)
# 3   BRA-URY_LL LenSelex
            40           405       151.676           150            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_BRA-URY_LL(3)
           -15            15      -13.0482      -26.2447            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_BRA-URY_LL(3)
            -4            12       6.76701       6.35798            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_BRA-URY_LL(3)
           -15            15       7.42936       6.68461            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_BRA-URY_LL(3)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_BRA-URY_LL(3)
           -15            20      -12.7627      -6.90675            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_BRA-URY_LL(3)
# 4   POR_LL LenSelex
            40           405       186.369           120            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_POR_LL(4)
           -15            15      -11.1679      -1.72277            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_POR_LL(4)
            -4            12        7.9753       7.74427            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_POR_LL(4)
           -15            12       6.90737       5.29832            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_POR_LL(4)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_POR_LL(4)
           -15            20      -3.06821      -4.59512            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_POR_LL(4)
# 5   ZAF_LL LenSelex
            40           405        118.24           130            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_ZAF_LL(5)
           -15            15      -11.4267      -3.29584            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_ZAF_LL(5)
            -4            12         7.203       7.16891            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_ZAF_LL(5)
           -15           8.5       7.84537       6.80239            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_ZAF_LL(5)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_ZAF_LL(5)
           -15            20       -5.4892      -6.90675            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_ZAF_LL(5)
# 6   CTP_LL LenSelex
            40           405       169.067           150            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_CTP_LL(6)
           -15            15      -12.1231      -3.21888            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_CTP_LL(6)
            -4            12       7.56821       6.35798            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_CTP_LL(6)
           -15            15       7.14277       6.68461            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_CTP_LL(6)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_CTP_LL(6)
           -15            20      -4.60289      -6.90675            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_CTP_LL(6)
# 7   NAM_LL LenSelex
            30           405       72.1059           120            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_NAM_LL(7)
           -15            15      -2.19335      -1.72277            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_NAM_LL(7)
            -4            12       2.66701       7.74427            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_NAM_LL(7)
           -15            12       8.24208       5.29832            99             0          3          0          0          0          0          0          0          0  #  Size_DblN_descend_se_NAM_LL(7)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_NAM_LL(7)
           -15            20      -2.83105      -4.59512            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_end_logit_NAM_LL(7)
# 8   OTH_LL LenSelex
# 9   OTH LenSelex
# 10   JPN_index_TB1 LenSelex
# 11   JPN_index_TB2 LenSelex
# 1   SPN_LL AgeSelex
# 2   JPN_LL AgeSelex
# 3   BRA-URY_LL AgeSelex
# 4   POR_LL AgeSelex
# 5   ZAF_LL AgeSelex
# 6   CTP_LL AgeSelex
# 7   NAM_LL AgeSelex
# 8   OTH_LL AgeSelex
# 9   OTH AgeSelex
# 10   JPN_index_TB1 AgeSelex
# 11   JPN_index_TB2 AgeSelex
#_No_Dirichlet parameters
#_no timevary selex parameters
#
0   #  use 2D_AR1 selectivity? (0/1)
#_no 2D_AR1 selex offset used
#_specs:  fleet, ymin, ymax, amin, amax, sigma_amax, use_rho, len1/age2, devphase, before_range, after_range
#_sigma_amax>amin means create sigma parm for each bin from min to sigma_amax; sigma_amax<0 means just one sigma parm is read and used for all bins
#_needed parameters follow each fleet's specifications
# -9999  0 0 0 0 0 0 0 0 0 0 # terminator
#
# Tag loss and Tag reporting parameters go next
0  # TG_custom:  0=no read and autogen if tag data exist; 1=read
#_Cond -6 6 1 1 2 0.01 -4 0 0 0 0 0 0 0  #_placeholder if no parameters
#
# no timevary parameters
#
#
# Input variance adjustments factors: 
 #_1=add_to_survey_CV
 #_2=add_to_discard_stddev
 #_3=add_to_bodywt_CV
 #_4=mult_by_lencomp_N
 #_5=mult_by_agecomp_N
 #_6=mult_by_size-at-age_N
 #_7=mult_by_generalized_sizecomp
#_Factor  Fleet  Value
      4      1    3.0031
      4      2    8.4062
      4      3    9.0858
      4      4    6.5364
      4      5   44.7164
      4      6   16.4137
      4      7   12.7837
 -9999   1    0  # terminator
#
15 #_maxlambdaphase
1 #_sd_offset; must be 1 if any growthCV, sigmaR, or survey extraSD is an estimated parameter
# read 11 changes to default Lambdas (default value is 1.0)
# Like_comp codes:  1=surv; 2=disc; 3=mnwt; 4=length; 5=age; 6=SizeFreq; 7=sizeage; 8=catch; 9=init_equ_catch; 
# 10=recrdev; 11=parm_prior; 12=parm_dev; 13=CrashPen; 14=Morphcomp; 15=Tag-comp; 16=Tag-negbin; 17=F_ballpark; 18=initEQregime
#like_comp fleet  phase  value  sizefreq_method
 8 1 1 1 1
 8 2 1 1 1
 8 3 1 1 1
 8 4 1 1 1
 8 5 1 1 1
 8 6 1 1 1
 8 7 1 1 1
 8 8 1 1 1
 8 9 1 1 1
 9 2 1 1 1
 9 3 1 1 1
-9999  1  1  1  1  #  terminator
#
# lambdas (for info only; columns are phases)
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_1
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_3
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_4
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_5
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_6
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_7
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_8
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_9
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_10
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_11
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_1
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_3
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_4
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_5
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_6
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_7
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_lencomp:_8
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_lencomp:_9
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_lencomp:_10
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_lencomp:_11
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch1
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch3
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch4
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch5
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch6
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch7
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch8
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch9
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch10
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch11
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_recruitments
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_parameter-priors
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_parameter-dev-vectors
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_crashPenLambda
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 # F_ballpark_lambda
0 # (0/1/2) read specs for more stddev reporting: 0 = skip, 1 = read specs for reporting stdev for selectivity, size, and numbers, 2 = add options for M,Dyn. Bzero, SmryBio
 # 0 2 0 0 # Selectivity: (1) fleet, (2) 1=len/2=age/3=both, (3) year, (4) N selex bins
 # 0 0 # Growth: (1) growth pattern, (2) growth ages
 # 0 0 0 # Numbers-at-age: (1) area(-1 for all), (2) year, (3) N ages
 # -1 # list of bin #'s for selex std (-1 in first bin to self-generate)
 # -1 # list of ages for growth std (-1 in first bin to self-generate)
 # -1 # list of ages for NatAge std (-1 in first bin to self-generate)
999

