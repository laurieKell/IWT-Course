#V3.30.23.2;_safe;_compile_date:_Apr 17 2025;_Stock_Synthesis_by_Richard_Methot_(NOAA)_using_ADMB_13.2
#_Stock_Synthesis_is_a_work_of_the_U.S._Government_and_is_not_subject_to_copyright_protection_in_the_United_States.
#_Foreign_copyrights_may_apply._See_copyright.txt_for_more_information.
#_User_support_available_at:_https://groups.google.com/g/ss3-forum_and_NMFS.Stock.Synthesis@noaa.gov
#_User_info_available_at:_https://nmfs-ost.github.io/ss3-website/
#_Source_code_at:_https://github.com/nmfs-ost/ss3-source-code

#C Using Andrade 2019 growth and L_50 from JOlly. Changed the rec dist method to simplify fixed the last year of REU CPUE Upped the CV from males. 
#C file created using an r4ss function
#C file write time: 2025-09-05  14:51:50
#_data_and_control_files: BSH_IO_DAT.SS // BSH_IO_CTL.SS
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
 1949 1949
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
 0.553 0.288 0.222 0.187 0.165 0.15 0.139 0.131 0.124 0.119 0.115 0.112 0.109 0.107 0.105 0.103 0.102 0.101 0.1 0.099 0.098 0.098 0.097 0.097 0.096 0.096 0.095 0.095 0.295 0.295 0.295
 0.553 0.277 0.212 0.179 0.158 0.144 0.134 0.126 0.121 0.116 0.113 0.11 0.107 0.105 0.104 0.102 0.101 0.1 0.1 0.099 0.098 0.098 0.097 0.097 0.097 0.097 0.096 0.096 0.296 0.296 0.296
#
2 # GrowthModel: 1=vonBert with L1&L2; 2=Richards with L1&L2; 3=age_specific_K_incr; 4=age_specific_K_decr; 5=age_specific_K_each; 6=NA; 7=NA; 8=growth cessation
0.5 #_Age(post-settlement) for L1 (aka Amin); first growth parameter is size at this age; linear growth below this
999 #_Age(post-settlement) for L2 (aka Amax); 999 to treat as Linf
-999 #_exponential decay for growth above maxage (value should approx initial Z; -999 replicates 3.24; -998 to not allow growth above maxage)
0  #_placeholder for future growth feature
#
0 #_SD_add_to_LAA (set to 0.1 for SS2 V1.x compatibility)
0 #_CV_Growth_Pattern:  0 CV=f(LAA); 1 CV=F(A); 2 SD=F(LAA); 3 SD=F(A); 4 logSD=F(A)
#
1 #_maturity_option:  1=length logistic; 2=age logistic; 3=read age-maturity matrix by growth_pattern; 4=read age-fecundity; 5=disabled; 6=read length-maturity
5 #_First_Mature_Age
2 #_fecundity_at_length option:(1)eggs=Wt*(a+b*Wt);(2)eggs=a*L^b;(3)eggs=a*Wt^b; (4)eggs=a+b*L; (5)eggs=a+b*W
0 #_hermaphroditism option:  0=none; 1=female-to-male age-specific fxn; -1=male-to-female age-specific fxn
3 #_parameter_offset_approach for M, G, CV_G:  1- direct, no offset**; 2- male=fem_parm*exp(male_parm); 3: male=female*exp(parm) then old=young*exp(parm)
#_** in option 1, any male parameter with value = 0.0 and phase <0 is set equal to female parameter
#
#_growth_parms
#_ LO HI INIT PRIOR PR_SD PR_type PHASE env_var&link dev_link dev_minyr dev_maxyr dev_PH Block Block_Fxn
# Sex: 1  BioPattern: 1  NatMort
# Sex: 1  BioPattern: 1  Growth
 10 120 53.6 45 10 6 -4 0 0 0 0 0.5 0 0 # L_at_Amin_Fem_GP_1
 40 410 290.6 400 10 6 -2 0 0 0 0 0.5 0 0 # L_at_Amax_Fem_GP_1
 0.1 0.25 0.116 0.15 0.8 6 -4 0 0 0 0 0.5 0 0 # VonBert_K_Fem_GP_1
 -10 10 1 1 0.8 0 -4 0 0 0 0 0.5 0 0 # Richards_Fem_GP_1
 0.01 1 0.0691 0.22 0.8 6 -3 0 0 0 0 0.5 0 0 # CV_young_Fem_GP_1
 -3 3 0.0791 0 0.8 6 -3 0 0 0 0 0.5 0 0 # CV_old_Fem_GP_1
# Sex: 1  BioPattern: 1  WtLen
 -3 3 1.59e-05 3.293e-06 0.8 6 -3 0 0 0 0 0.5 0 0 # Wtlen_1_Fem_GP_1
 -3 3.5 2.84554 3.225 0.8 6 -3 0 0 0 0 0.5 0 0 # Wtlen_2_Fem_GP_1
# Sex: 1  BioPattern: 1  Maturity&Fecundity
 -3 300 163 55 0.8 6 -3 0 0 0 0 0.5 0 0 # Mat50%_Fem_GP_1
 -3 3 -0.138 -0.138 0.8 6 -3 0 0 0 0 0.5 0 0 # Mat_slope_Fem_GP_1
 -3 46 38 37 0.8 6 -3 0 0 0 0 0.5 0 0 # Eggs_scalar_Fem_GP_1
 -3 3 0 0 0.8 6 -3 0 0 0 0 0.5 0 0 # Eggs_exp_len_Fem_GP_1
# Sex: 2  BioPattern: 1  NatMort
# Sex: 2  BioPattern: 1  Growth
 -3 3 0.0267 0 0.8 0 -3 0 0 0 0 0.5 0 0 # L_at_Amin_Mal_GP_1
 -3 3 -0.0237 0 0.8 0 -2 0 0 0 0 0.5 0 0 # L_at_Amax_Mal_GP_1
 -3 3 0.1306 0 0.8 0 -3 0 0 0 0 0.5 0 0 # VonBert_K_Mal_GP_1
 -3 3 0 0 0.8 6 -3 0 0 0 0 0.5 0 0 # Richards_Mal_GP_1
 -3 3 -0.242 0 0.8 6 -3 0 0 0 0 0.5 0 0 # CV_young_Mal_GP_1
 -3 3 -0.242 0 0.8 6 -3 0 0 0 0 0.5 0 0 # CV_old_Mal_GP_1
# Sex: 2  BioPattern: 1  WtLen
 -3 3 1.59e-05 3.293e-06 0.8 6 -3 0 0 0 0 0.5 0 0 # Wtlen_1_Mal_GP_1
 -3 3.5 2.84554 3.225 0.8 6 -3 0 0 0 0 0.5 0 0 # Wtlen_2_Mal_GP_1
# Hermaphroditism
#  Recruitment Distribution 
#  Cohort growth dev base
 0.1 10 1 1 1 6 -1 0 0 0 0 0.5 0 0 # CohortGrowDev
#  Movement
#  Platoon StDev Ratio 
#  Age Error from parameters
#  catch multiplier
#  fraction female, by GP
 1e-06 0.999999 0.5 0.5 0.5 0 -99 0 0 0 0 0 0 0 # FracFemale_GP_1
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
             4            12       8.48605             7             1             0          1          0          0          0          0          0          0          0 # SR_LN(R0)
           0.1           0.9           0.8          0.35            10             6         -2          0          0          0          0          0          0          0 # SR_BH_steep
             0             2        0.3077           0.3           0.8             6         -3          0          0          0          0          0          0          0 # SR_sigmaR
            -5             5             0             0             1             6         -1          0          0          0          0          0          1          1 # SR_regime
             0             0             0             0            99             0         -1          0          0          0          0          0          0          0 # SR_autocorr
# timevary SR parameters
 -10 10 -9.77273e-05 0 5 6 1 # SR_regime_BLK1add_1949
2 #do_recdev:  0=none; 1=devvector (R=F(SSB)+dev); 2=deviations (R=F(SSB)+dev); 3=deviations (R=R0*dev; dev2=R-f(SSB)); 4=like 3 with sum(dev2) adding penalty
1992 # first year of main recr_devs; early devs can precede this era
2015 # last year of main recr_devs; forecast devs start in following year
2 #_recdev phase 
1 # (0/1) to read 13 advanced options
 -10 #_recdev_early_start (0=none; neg value makes relative to recdev_start)
 1 #_recdev_early_phase
 0 #_forecast_recruitment phase (incl. late recr) (0 value resets to maxphase+1)
 1 #_lambda for Fcast_recr_like occurring before endyr+1
 1980.7 #_last_yr_nobias_adj_in_MPD; begin of ramp
 1995.5 #_first_yr_fullbias_adj_in_MPD; begin of plateau
 2015.4 #_last_yr_fullbias_adj_in_MPD
 2023.1 #_end_yr_for_ramp_in_MPD (can be in forecast to shape ramp, but SS3 sets bias_adj to 0.0 for fcast yrs)
 0.5819 #_max_bias_adj_in_MPD (typical ~0.8; -3 sets all years to 0.0; -2 sets all non-forecast yrs w/ estimated recdevs to 1.0; -1 sets biasadj=1.0 for all yrs w/ recdevs)
 0 #_period of cycles in recruitment (N parms read below)
 -10 #min rec_dev
 10 #max rec_dev
 0 #_read_recdevs
#_end of advanced SR options
#
#_placeholder for full parameter lines for recruitment cycles
# read specified recr devs
#_year Input_value
#
# all recruitment deviations
#  1982E 1983E 1984E 1985E 1986E 1987E 1988E 1989E 1990E 1991E 1992R 1993R 1994R 1995R 1996R 1997R 1998R 1999R 2000R 2001R 2002R 2003R 2004R 2005R 2006R 2007R 2008R 2009R 2010R 2011R 2012R 2013R 2014R 2015R 2016F 2017F 2018F 2019F 2020F 2021F 2022F 2023F 2024F
#  -0.10737 -0.124881 -0.146828 -0.173715 -0.208253 -0.251426 -0.285147 -0.30319 -0.279374 -0.2286 -0.11276 -0.158032 -0.176403 -0.0618754 -0.103192 -0.0833413 -0.0873147 -0.0337223 -0.0315316 0.05977 0.12734 0.168538 0.258254 0.230102 0.269646 0.195645 0.312717 0.0856203 0.104368 0.0846427 0.0580856 0.19074 0.270904 0.410465 0.293919 0.176825 0.273119 0.082376 0.0435106 0.0590847 0.0277427 0.00593715 0
#
#Fishing Mortality info 
0.2 # F ballpark value in units of annual_F
-2010 # F ballpark year (neg value to disable)
3 # F_Method:  1=Pope midseason rate; 2=F as parameter; 3=F as hybrid; 4=fleet-specific parm/hybrid (#4 is superset of #2 and #3 and is recommended)
5 # max F (methods 2-4) or harvest fraction (method 1)
4  # N iterations for tuning in hybrid mode; recommend 3 (faster) to 5 (more precise if many fleets)
#
#_initial_F_parms; for each fleet x season that has init_catch; nest season in fleet; count = 1
#_for unconstrained init_F, use an arbitrary initial catch and set lambda=0 for its logL
#_ LO HI INIT PRIOR PR_SD  PR_type  PHASE
 1e-07 0.4 5.94198e-05 0.1 1 6 1 # InitF_seas_1_flt_1F1_MISC
#
# F rates by fleet x season
#_year:  1950 1951 1952 1953 1954 1955 1956 1957 1958 1959 1960 1961 1962 1963 1964 1965 1966 1967 1968 1969 1970 1971 1972 1973 1974 1975 1976 1977 1978 1979 1980 1981 1982 1983 1984 1985 1986 1987 1988 1989 1990 1991 1992 1993 1994 1995 1996 1997 1998 1999 2000 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024
# seas:  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
# F1_MISC 2.93182e-05 0.000163458 0.000175957 0.000176924 0.00022428 0.000226189 0.000240541 0.00024078 0.000243122 0.000246144 0.000250861 0.000271918 0.000311992 0.000346003 0.000618912 0.000436282 0.000531445 0.000448543 0.000562758 0.000284385 0.000304244 0.000205753 0.000224842 0.000168067 0.000235501 0.000333091 0.000269162 0.000244994 0.00275283 0.00341135 0.00350987 0.00753404 0.00832159 0.00871468 0.0116123 0.00297889 0.00315129 0.00321591 0.00399907 0.00444451 0.00344556 0.00417351 0.00386279 0.00578688 0.00654145 0.0068342 0.00791411 0.00837681 0.00810355 0.00866937 0.00941423 0.00986824 0.00940351 0.0104114 0.0131985 0.0175295 0.0172866 0.018759 0.0224282 0.0269971 0.0277258 0.0285379 0.0286495 0.0337577 0.0303293 0.030155 0.0295757 0.0366488 0.0227835 0.0257856 0.0369988 0.0294818 0.0300593 0.0301413 0.0529054
# F2_GL 0.000153176 0.000826279 0.00089061 0.00090376 0.00111741 0.00112764 0.00120625 0.00116184 0.00117132 0.00118358 0.00117857 0.00126862 0.00157517 0.00162796 0.00170151 0.00175781 0.00245407 0.00248042 0.00269885 0.00247367 0.00219611 0.00194048 0.00252207 0.00277373 0.00320397 0.00441508 0.00484864 0.00570847 0.00619897 0.00527477 0.00582681 0.00670887 0.00888827 0.00876824 0.00920858 0.000730453 0.00121091 0.00146872 0.00162663 0.00176952 0.00210479 0.00221973 0.00228111 0.00339964 0.00495671 0.00531842 0.00531285 0.00719791 0.00641612 0.00872331 0.00794819 0.00581988 0.00449289 0.00565112 0.00474286 0.00458499 0.00449241 0.00450449 0.00508329 0.00606802 0.00648396 0.00651197 0.00609465 0.00652073 0.00576859 0.00555688 0.0061315 0.00802959 0.00709343 0.00694248 0.0067321 0.00590474 0.00541901 0.00557151 0.00977936
# F3_OTHER_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 9.63597e-06 2.55919e-05 4.90684e-05 7.90294e-05 9.60891e-05 9.53906e-05 0.000169049 0.000602857 0.00122308 0.00100068 0.00124124 0.000611626 0.000249879 0.00115733 0.00142626 0.00234882 0.00341952 0.00328898 0.00444146 0.00526723 0.00693445 0.0110301 0.0101033 0.00878831 0.0125416 0.00852059 0.0113773 0.0156521 0.015448 0.0171202 0.0239607 0.0458866 0.0446324 0.0354306 0.0329474 0.0220124 0.0233025 0.0246846 0.0163088 0.0174504 0.0224959 0.0166604 0.012537 0.0166443 0.0161086 0.0113966 0.0137965 0.0129349 0.00879681 0.00752542 0.00998983 0.0175346
# F4_JPN_LL 0 0 0.00702569 0.0159423 0.0243977 0.0169809 0.0136379 0.0158523 0.0263588 0.0163743 0.00862592 0.00872838 0.00645312 0.0139999 0.0211233 0.0129691 0.0138201 0.0224043 0.0157054 0.0179246 0.00901467 0.00953823 0.00830817 0.00366411 0.00615062 0.00541115 0.00199455 0.00168954 0.0023798 0.0036007 0.00321183 0.00499356 0.0028353 0.00400417 0.00440204 0.00690494 0.00595615 0.00455206 0.00369031 0.00392994 0.00223383 0.00438191 0.00307461 0.00290121 0.0038065 0.00668405 0.00675298 0.0073024 0.00576539 0.00490688 0.00461427 0.00410117 0.00366671 0.00295514 0.00270029 0.00461821 0.00308249 0.00588562 0.0161166 0.0186697 0.0106112 0.00972301 0.0108373 0.00782081 0.00605163 0.00720712 0.0036757 0.00432621 0.00320733 0.00328453 0.00251293 0.00261083 0.00198951 0.0016636 0.00292003
# F5_KOR_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.000155065 0.000277172 0.00491242 0.0109203 0.00343998 0.00330497 0.00531697 0.0028737 0.00396631 0.00299112 0.00685298 0.00414454 0.00356785 0.00303671 0.00454993 0.00387706 0.0078398 0.00192959 0.00372796 0.00270352 0.00142512 0.00275343 0.00272039 0.00412301 0.00176812 0.00173178 0.00114293 0.00104976 0.0010603 0.0031695 0.0018946 0.00221187 0.00185367 0.000649048 0.000353575 0.00162354 0.000892545 0.000132571 0.000968324 0.0027287 0.00109829 0.00163692 0.00126498 0.000312203 0.000300509 0.000144948 0.000561966 0.00202756 0.000453365 0.000741176 0.00137035 0.00143105 0.00061813 0.000143875 0.000489709 5.18779e-05 6.91994e-05 5.82128e-05 8.25144e-05 0.000144833
# F6_PRT_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.000182732 0.000739418 0.00181071 0.00359378 0.0037493 0.00473022 0.00361038 0.00616633 0.00815681 0.00534032 0.0016246 0.00133273 0.00234542 0.00299703 0.00198749 0.0025961 0.00501989 0.0048031 0.00495959 0.00513289 0.00284132 0.00267762 0.00175571 0.00248471 0.00246369 0.00262058 0.00459976
# F7_TWN_LL 0 0 0 0 0.000109728 0.000202197 0.000414308 0.000650231 0.00160604 0.00236799 0.00200345 0.00353674 0.00262321 0.00305552 0.00489846 0.00197802 0.00421346 0.00393237 0.00752657 0.00650606 0.00647471 0.00365815 0.00334769 0.00296218 0.00331924 0.00299155 0.00132387 0.00212537 0.0023614 0.00241111 0.00302489 0.00480618 0.00349842 0.00325575 0.00402766 0.00195382 0.00236339 0.00150906 0.00224183 0.00167021 0.00108702 0.00111981 0.000619307 0.000719537 0.0021614 0.000985251 0.00134533 0.00101187 0.000829767 0.000641507 0.000853537 0.00225681 0.00380195 0.00280047 0.0137719 0.0118947 0.0146143 0.0160764 0.0146125 0.012068 0.0154716 0.0180416 0.0147373 0.0141299 0.0159236 0.0185989 0.0236449 0.0180547 0.017832 0.0176389 0.0120023 0.0111264 0.0103236 0.012965 0.0227568
# F8_ESP_LL 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 5.86928e-05 0.000292284 5.09665e-05 6.15681e-05 0.000559481 0.00159711 0.005148 0.00552661 0.00223454 0.00480585 0.00863348 0.00777626 0.00769197 0.00743814 0.00755343 0.00834915 0.00672811 0.00528694 0.00721284 0.00810444 0.00916379 0.0104111 0.00834995 0.00818382 0.00704963 0.00497862 0.006006 0.00541096 0.00467971 0.00437613 0.00739984 0.0129885
#
#_Q_setup for fleets with cpue or survey or deviation data
#_1:  fleet number
#_2:  link type: 1=simple q; 2=mirror; 3=power (+1 parm); 4=mirror with scale (+1p); 5=offset (+1p); 6=offset & power (+2p)
#_     where power is applied as y = q * x ^ (1 + power); so a power value of 0 has null effect
#_     and with the offset included it is y = q * (x + offset) ^ (1 + power)
#_3:  extra input for link, i.e. mirror fleet# or dev index number
#_4:  0/1 to select extra sd parameter
#_5:  0/1 for biasadj or not
#_6:  0/1 to float
#_   fleet      link link_info  extra_se   biasadj     float  #  fleetname
         9         1         0         0         0         1  #  S1_JPN
        10         1         0         0         0         1  #  S2_EU_POR
        11         1         0         0         0         1  #  S3_EU_ESP
        12         1         0         0         0         1  #  S4_TWN
        13         1         0         0         0         1  #  S5_ZAF
        14         1         0         0         0         1  #  S6_REUNION
        15         1         0         0         0         1  #  S7_ZAF_Alt
-9999 0 0 0 0 0
#
#_Q_parameters
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
           -25            25      -8.79895             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S1_JPN(9)
           -25            25      -8.43259             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S2_EU_POR(10)
           -25            25      -8.77857             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S3_EU_ESP(11)
           -25            25      -8.32672             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S4_TWN(12)
           -25            25      -7.97398             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S5_ZAF(13)
           -25            25      -7.99739             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S6_REUNION(14)
           -25            25      -7.99248             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_S7_ZAF_Alt(15)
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
#Pattern:_21; parm=2*special; non-parm len selex, read as N break points, then N selex parameters
#Pattern:_22; parm=4; double_normal as in CASAL
#Pattern:_23; parm=6; double_normal where final value is directly equal to sp(6) so can be >1.0
#Pattern:_24; parm=6; double_normal with sel(minL) and sel(maxL), using joiners
#Pattern:_2;  parm=6; double_normal with sel(minL) and sel(maxL), using joiners, back compatibile version of 24 with 3.30.18 and older
#Pattern:_25; parm=3; exponential-logistic in length
#Pattern:_27; parm=special+3; cubic spline in length; parm1==1 resets knots; parm1==2 resets all 
#Pattern:_42; parm=special+3+2; cubic spline; like 27, with 2 additional param for scaling (mean over bin range)
#_discard_options:_0=none;_1=define_retention;_2=retention&mortality;_3=all_discarded_dead;_4=define_dome-shaped_retention
#_Pattern Discard Male Special
 1 0 0 0 # 1 F1_MISC
 24 0 0 0 # 2 F2_GL
 24 0 4 0 # 3 F3_OTHER_LL
 24 0 3 0 # 4 F4_JPN_LL
 24 0 0 0 # 5 F5_KOR_LL
 24 0 4 0 # 6 F6_PRT_LL
 24 0 4 0 # 7 F7_TWN_LL
 24 0 4 0 # 8 F8_ESP_LL
 5 0 0 4 # 9 S1_JPN
 5 0 0 6 # 10 S2_EU_POR
 5 0 0 8 # 11 S3_EU_ESP
 5 0 0 7 # 12 S4_TWN
 5 0 0 3 # 13 S5_ZAF
 5 0 0 3 # 14 S6_REUNION
 5 0 0 3 # 15 S7_ZAF_Alt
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
 0 0 0 0 # 1 F1_MISC
 0 0 0 0 # 2 F2_GL
 0 0 0 0 # 3 F3_OTHER_LL
 0 0 0 0 # 4 F4_JPN_LL
 0 0 0 0 # 5 F5_KOR_LL
 0 0 0 0 # 6 F6_PRT_LL
 0 0 0 0 # 7 F7_TWN_LL
 0 0 0 0 # 8 F8_ESP_LL
 0 0 0 0 # 9 S1_JPN
 0 0 0 0 # 10 S2_EU_POR
 0 0 0 0 # 11 S3_EU_ESP
 0 0 0 0 # 12 S4_TWN
 0 0 0 0 # 13 S5_ZAF
 0 0 0 0 # 14 S6_REUNION
 0 0 0 0 # 15 S7_ZAF_Alt
#
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
# 1   F1_MISC LenSelex
             1           300           120           100           0.1             6         -2          0          0          0          0        0.5          0          0  #  Size_inflection_F1_MISC(1)
             1           339            20           100           0.1             6         -3          0          0          0          0        0.5          0          0  #  Size_95%width_F1_MISC(1)
# 2   F2_GL LenSelex
            90           215       192.498           180             0             0          1          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F2_GL(2)
           -15            15            -3             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F2_GL(2)
           -15            15             8             0             0             0         -4          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F2_GL(2)
           -15            15             7             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F2_GL(2)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F2_GL(2)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F2_GL(2)
# 3   F3_OTHER_LL LenSelex
           170           200       188.721           190             1             6          2          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F3_OTHER_LL(3)
           -10            -9      -9.59218          -9.5             0             0          2          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F3_OTHER_LL(3)
           -15            15       6.90381             0             0             0         -4          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F3_OTHER_LL(3)
           -15            15             8             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F3_OTHER_LL(3)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F3_OTHER_LL(3)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F3_OTHER_LL(3)
           -20           200            10           125            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Peak_F3_OTHER_LL(3)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Ascend_F3_OTHER_LL(3)
           -15            15             1             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Descend_F3_OTHER_LL(3)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Final_F3_OTHER_LL(3)
           -15            15      0.364991             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_F3_OTHER_LL(3)
# 4   F4_JPN_LL LenSelex
           145           165       164.992           150             0             0          1          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F4_JPN_LL(4)
           -10             9      -3.64702          -9.5             0             0          2          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F4_JPN_LL(4)
           -15            15       8.42507             0             0             0         -4          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F4_JPN_LL(4)
           -15            15             7             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F4_JPN_LL(4)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F4_JPN_LL(4)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F4_JPN_LL(4)
           -20           200           -15           125            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Male_Peak_F4_JPN_LL(4)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Male_Ascend_F4_JPN_LL(4)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Male_Descend_F4_JPN_LL(4)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Male_Final_F4_JPN_LL(4)
           -15            15           0.5             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Male_Scale_F4_JPN_LL(4)
# 5   F5_KOR_LL LenSelex
           140           165       150.013           150           0.5             6          1          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F5_KOR_LL(5)
           -15            15            -3             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F5_KOR_LL(5)
           -15            15             8             0             0             0         -4          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F5_KOR_LL(5)
           -15            15             7             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F5_KOR_LL(5)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F5_KOR_LL(5)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F5_KOR_LL(5)
# 6   F6_PRT_LL LenSelex
           155           175        162.69           165             0             0          1          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F6_PRT_LL(6)
            -1             1     -0.459782          -0.4             0             0          3          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F6_PRT_LL(6)
           -15            15           6.5             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F6_PRT_LL(6)
           -15            15           6.5             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F6_PRT_LL(6)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F6_PRT_LL(6)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F6_PRT_LL(6)
           -20           200            10           125            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Peak_F6_PRT_LL(6)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Ascend_F6_PRT_LL(6)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Descend_F6_PRT_LL(6)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Final_F6_PRT_LL(6)
           -15            15        0.2658             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_F6_PRT_LL(6)
# 7   F7_TWN_LL LenSelex
           175           215       191.488           209             0             0          1          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F7_TWN_LL(7)
           -10            -9      -9.31142          -9.5             0             0          2          0          0          0          0        0.5          0          0  #  Size_DblN_top_logit_F7_TWN_LL(7)
           -15            15           7.5             0             0             0         -4          0          0          0          0        0.5          0          0  #  Size_DblN_ascend_se_F7_TWN_LL(7)
           -15            15          7.75             0             0             0         -5          0          0          0          0        0.5          0          0  #  Size_DblN_descend_se_F7_TWN_LL(7)
          -999          -999          -999             0             0             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_start_logit_F7_TWN_LL(7)
          -999          -999          -999             0             5             0         -2          0          0          0          0        0.5          0          0  #  Size_DblN_end_logit_F7_TWN_LL(7)
           -20           200             0           125            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Peak_F7_TWN_LL(7)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Ascend_F7_TWN_LL(7)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Descend_F7_TWN_LL(7)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Final_F7_TWN_LL(7)
           -15            15          0.75             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_F7_TWN_LL(7)
# 8   F8_ESP_LL LenSelex
           200           225       200.026           215             0             0          3          0          0          0          0        0.5          0          0  #  Size_DblN_peak_F8_ESP_LL(8)
           -12             4            -4          -2.2            99             0         -3          0          0          0          0          0          0          0  #  Size_DblN_top_logit_F8_ESP_LL(8)
            -1             9       8.07806             5             1             0          3          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_F8_ESP_LL(8)
            -1             9             1           4.3            99             0         -4          0          0          0          0          0          0          0  #  Size_DblN_descend_se_F8_ESP_LL(8)
          -999          -600          -999            -5            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_F8_ESP_LL(8)
           -15             9             9             5            99             0         -5          0          0          0          0          0          0          0  #  Size_DblN_end_logit_F8_ESP_LL(8)
           -20           200             0           125            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Peak_F8_ESP_LL(8)
           -15            15            -1             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Ascend_F8_ESP_LL(8)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Descend_F8_ESP_LL(8)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Final_F8_ESP_LL(8)
           -15            15             1             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_F8_ESP_LL(8)
# 9   S1_JPN LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S1_JPN(9)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S1_JPN(9)
# 10   S2_EU_POR LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S2_EU_POR(10)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S2_EU_POR(10)
# 11   S3_EU_ESP LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S3_EU_ESP(11)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S3_EU_ESP(11)
# 12   S4_TWN LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S4_TWN(12)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S4_TWN(12)
# 13   S5_ZAF LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S5_ZAF(13)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S5_ZAF(13)
# 14   S6_REUNION LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S6_REUNION(14)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S6_REUNION(14)
# 15   S7_ZAF_Alt LenSelex
             1           200             1            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P1_S7_ZAF_Alt(15)
             1           239            76            50            99             0        -99          0          0          0          0        0.5          0          0  #  SizeSel_P2_S7_ZAF_Alt(15)
# 1   F1_MISC AgeSelex
# 2   F2_GL AgeSelex
# 3   F3_OTHER_LL AgeSelex
# 4   F4_JPN_LL AgeSelex
# 5   F5_KOR_LL AgeSelex
# 6   F6_PRT_LL AgeSelex
# 7   F7_TWN_LL AgeSelex
# 8   F8_ESP_LL AgeSelex
# 9   S1_JPN AgeSelex
# 10   S2_EU_POR AgeSelex
# 11   S3_EU_ESP AgeSelex
# 12   S4_TWN AgeSelex
# 13   S5_ZAF AgeSelex
# 14   S6_REUNION AgeSelex
# 15   S7_ZAF_Alt AgeSelex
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
# deviation vectors for timevary parameters
#  base   base first block   block  env  env   dev   dev   dev   dev   dev
#  type  index  parm trend pattern link  var  vectr link _mnyr  mxyr phase  dev_vector
#      2     4     1     1     1     0     0     0     0     0     0     0
     #
# Input variance adjustments factors: 
 #_1=add_to_survey_CV
 #_2=add_to_discard_stddev
 #_3=add_to_bodywt_CV
 #_4=mult_by_lencomp_N
 #_5=mult_by_agecomp_N
 #_6=mult_by_size-at-age_N
 #_7=mult_by_generalized_sizecomp
#_factor  fleet  value
      1      9         0
      1     10         0
      1     11         0
      1     12         0
      1     13         0
      1     14         0
      1     15         0
      4      2  0.194448
      4      3  0.166438
      4      4  0.243305
      4      5  0.058551
      4      6  0.192226
      4      7  0.059066
      4      8  0.535525
 -9999   1    0  # terminator
#
1 #_maxlambdaphase
1 #_sd_offset; must be 1 if any growthCV, sigmaR, or survey extraSD is an estimated parameter
# read 26 changes to default Lambdas (default value is 1.0)
# Like_comp codes:  1=surv; 2=disc; 3=mnwt; 4=length; 5=age; 6=SizeFreq; 7=sizeage; 8=catch; 9=init_equ_catch; 
# 10=recrdev; 11=parm_prior; 12=parm_dev; 13=CrashPen; 14=Morphcomp; 15=Tag-comp; 16=Tag-negbin; 17=F_ballpark; 18=initEQregime
#like_comp fleet  phase  value  sizefreq_method
 1 1 1 0 1
 1 2 1 0 1
 1 3 1 0 1
 1 4 1 0 1
 1 5 1 0 1
 1 6 1 0 1
 1 7 1 0 1
 1 8 1 0 1
 1 9 1 1 1
 1 10 1 0 1
 1 11 1 1 1
 1 12 1 1 1
 1 13 1 0 1
 1 14 1 0 1
 1 15 1 0 1
 4 1 1 0 0
 4 2 1 1 0
 4 3 1 1 0
 4 4 1 1 0
 4 5 1 1 0
 4 6 1 1 0
 4 7 1 1 0
 4 8 1 1 0
 4 9 1 0 0
 4 10 1 0 0
 9 1 1 1 0
-9999  1  1  1  1  #  terminator
#
# lambdas (for info only; columns are phases)
#  0 #_CPUE/survey:_1
#  0 #_CPUE/survey:_2
#  0 #_CPUE/survey:_3
#  0 #_CPUE/survey:_4
#  0 #_CPUE/survey:_5
#  0 #_CPUE/survey:_6
#  0 #_CPUE/survey:_7
#  0 #_CPUE/survey:_8
#  1 #_CPUE/survey:_9
#  0 #_CPUE/survey:_10
#  1 #_CPUE/survey:_11
#  1 #_CPUE/survey:_12
#  0 #_CPUE/survey:_13
#  0 #_CPUE/survey:_14
#  0 #_CPUE/survey:_15
#  0 #_lencomp:_1
#  1 #_lencomp:_2
#  1 #_lencomp:_3
#  1 #_lencomp:_4
#  1 #_lencomp:_5
#  1 #_lencomp:_6
#  1 #_lencomp:_7
#  1 #_lencomp:_8
#  0 #_lencomp:_9
#  0 #_lencomp:_10
#  0 #_lencomp:_11
#  0 #_lencomp:_12
#  0 #_lencomp:_13
#  0 #_lencomp:_14
#  0 #_lencomp:_15
#  1 #_init_equ_catch1
#  1 #_init_equ_catch2
#  1 #_init_equ_catch3
#  1 #_init_equ_catch4
#  1 #_init_equ_catch5
#  1 #_init_equ_catch6
#  1 #_init_equ_catch7
#  1 #_init_equ_catch8
#  1 #_init_equ_catch9
#  1 #_init_equ_catch10
#  1 #_init_equ_catch11
#  1 #_init_equ_catch12
#  1 #_init_equ_catch13
#  1 #_init_equ_catch14
#  1 #_init_equ_catch15
#  1 #_recruitments
#  1 #_parameter-priors
#  1 #_parameter-dev-vectors
#  1 #_crashPenLambda
#  0 # F_ballpark_lambda
0 # (0/1/2) read specs for more stddev reporting: 0 = skip, 1 = read specs for reporting stdev for selectivity, size, and numbers, 2 = add options for M,Dyn. Bzero, SmryBio
 # 0 2 0 0 # Selectivity: (1) fleet, (2) 1=len/2=age/3=both, (3) year, (4) N selex bins
 # 0 0 # Growth: (1) growth pattern, (2) growth ages
 # 0 0 0 # Numbers-at-age: (1) area(-1 for all), (2) year, (3) N ages
 # -1 # list of bin #'s for selex std (-1 in first bin to self-generate)
 # -1 # list of ages for growth std (-1 in first bin to self-generate)
 # -1 # list of ages for NatAge std (-1 in first bin to self-generate)
999

