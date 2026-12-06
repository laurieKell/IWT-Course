#V3.30.19.01;_fast(opt);_compile_date:_Apr 15 2022;_Stock_Synthesis_by_Richard_Methot_(NOAA)_using_ADMB_12.3
#_Stock_Synthesis_is_a_work_of_the_U.S._Government_and_is_not_subject_to_copyright_protection_in_the_United_States.
#_Foreign_copyrights_may_apply._See_copyright.txt_for_more_information.
#_User_support_available_at:NMFS.Stock.Synthesis@noaa.gov
#_User_info_available_at:https://vlab.noaa.gov/group/stock-synthesis
#_Source_code_at:_https://github.com/nmfs-stock-synthesis/stock-synthesis
#C file created using the SS_writectl function in the R package r4ss
#C file write time: 2020-03-30 14:33:05
#_data_and_control_files: data.ss // control.ss
0  # 0 means do not read wtatage.ss; 1 means read and use wtatage.ss and also read and use growth parameters
1  #_N_Growth_Patterns (Growth Patterns, Morphs, Bio Patterns, GP are terms used interchangeably in SS3)
1 #_N_platoons_Within_GrowthPattern 
#_Cond 1 #_Platoon_within/between_stdev_ratio (no read if N_platoons=1)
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
3 #_natM_type:_0=1Parm; 1=N_breakpoints;_2=Lorenzen;_3=agespecific;_4=agespec_withseasinterpolate;_5=BETA:_Maunder_link_to_maturity
 #_Age_natmort_by sex x growthpattern (nest GP in sex)
0.254 0.225 0.212 0.204	0.199 0.195 0.192 0.190	0.189 0.187 0.186 0.185	0.185 0.184 0.184 0.183	0.183 0.183 0.182 0.182 0.182 0.182 0.182
0.254 0.225 0.212 0.204	0.199 0.195 0.192 0.190	0.189 0.187 0.186 0.185	0.185 0.184 0.184 0.183	0.183 0.183 0.182 0.182 0.182 0.182 0.182
#
1 # GrowthModel: 1=vonBert with L1&L2; 2=Richards with L1&L2; 3=age_specific_K_incr; 4=age_specific_K_decr; 5=age_specific_K_each; 6=NA; 7=NA; 8=growth cessation
0 #_Age(post-settlement)_for_L1;linear growth below this
999 #_Growth_Age_for_L2 (999 to use as Linf)
-999 #_exponential decay for growth above maxage (value should approx initial Z; -999 replicates 3.24; -998 to not allow growth above maxage)
0  #_placeholder for future growth feature
#
0 #_SD_add_to_LAA (set to 0.1 for SS2 V1.x compatibility)
0 #_CV_Growth_Pattern:  0 CV=f(LAA); 1 CV=F(A); 2 SD=F(LAA); 3 SD=F(A); 4 logSD=F(A)
#
6 #_maturity_option:  1=length logistic; 2=age logistic; 3=read age-maturity matrix by growth_pattern; 4=read age-fecundity; 5=disabled; 6=read length-maturity
#_Length_Maturity by growth pattern
 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.01 0.02 0.03 0.06 0.12 0.21 0.34 0.51 0.67 0.8 0.89 0.94 0.97 0.98 0.99 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
5 #_First_Mature_Age
4 #_fecundity option:(1)eggs=Wt*(a+b*Wt);(2)eggs=a*L^b;(3)eggs=a*Wt^b; (4)eggs=a+b*L; (5)eggs=a+b*W
0 #_hermaphroditism option:  0=none; 1=female-to-male age-specific fxn; -1=male-to-female age-specific fxn
1 #_parameter_offset_approach for M, G, CV_G:  1- direct, no offset**; 2- male=fem_parm*exp(male_parm); 3: male=female*exp(parm) then old=young*exp(parm)
#_** in option 1, any male parameter with value = 0.0 and phase <0 is set equal to female parameter
#
#_growth_parms
#_ LO HI INIT PRIOR PR_SD PR_type PHASE env_var&link dev_link dev_minyr dev_maxyr dev_PH Block Block_Fxn
# Sex: 1  BioPattern: 1  NatMort
# Sex: 1  BioPattern: 1  Growth
 -50 100 47 0 10 0 -3 0 0 0 0 0 0 0 # L_at_Amin_Fem_GP_1
 1 500 291.8 291.8 10 0 -2 0 0 0 0 0 0 0 # L_at_Amax_Fem_GP_1
 0.001 2 0.13 0.13 0.05 0 -3 0 0 0 0 0 0 0 # VonBert_K_Fem_GP_1
 0.001 5 0.2 0.1 0.5 0 -4 0 0 0 0 0 0 0 # CV_young_Fem_GP_1
 0.001 5 0.2 0.1 0.5 0 -4 0 0 0 0 0 0 0 # CV_old_Fem_GP_1
# Sex: 1  BioPattern: 1  WtLen
 0 3 1.1e-06 1.1e-06 99 0 -99 0 0 0 0 0 0 0 # Wtlen_1_Fem_GP_1
 2 4 3.35 3.35 99 0 -99 0 0 0 0 0 0 0 # Wtlen_2_Fem_GP_1
# Sex: 1  BioPattern: 1  Maturity&Fecundity
 0.0001 1000 183.8 183.8 99 0 -99 0 0 0 0 0 0 0 # Mat50%_Fem_GP_1
 -2 4 -0.132632 -0.132632 99 0 -99 0 0 0 0 0 0 0 # Mat_slope_Fem_GP_1
 -50 10 -23.655 -23.655 5 6 -3 0 0 0 0 0.5 0 0 # Eggs_intercept_Fem_GP_1
 -3 3 0.27966 0.27966 0.8 6 -3 0 0 0 0 0.5 0 0 # Eggs_slope_len_Fem_GP_1
# Sex: 2  BioPattern: 1  NatMort
# Sex: 2  BioPattern: 1  Growth
 -50 100 47 0 10 0 -3 0 0 0 0 0 0 0 # L_at_Amin_Mal_GP_1
 1 500 291.8 291.8 10 0 -2 0 0 0 0 0 0 0 # L_at_Amax_Mal_GP_1
 0.001 2 0.13 0.13 0.05 0 -3 0 0 0 0 0 0 0 # VonBert_K_Mal_GP_1
 0.001 5 0.2 0.1 0.5 0 -4 0 0 0 0 0 0 0 # CV_young_Mal_GP_1
 0.001 5 0.2 0.1 0.5 0 -4 0 0 0 0 0 0 0 # CV_old_Mal_GP_1
# Sex: 2  BioPattern: 1  WtLen
 0 3 2.2e-06 2.2e-06 99 0 -99 0 0 0 0 0 0 0 # Wtlen_1_Mal_GP_1
 2 4 3.189 3.189 99 0 -99 0 0 0 0 0 0 0 # Wtlen_2_Mal_GP_1
# Hermaphroditism
#  Recruitment Distribution  
#  Cohort growth dev base
 0.1 10 1 1 1 0 -1 0 0 0 0 0 0 0 # CohortGrowDev
#  Movement
#  Age Error from parameters
#  catch multiplier
#  fraction female, by GP
 0.01 0.99 0.5 0.5 0.5 0 -99 0 0 0 0 0 0 0 # FracFemale_GP_1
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
        0.0001            20             9             7            99             0          1          0          0          0          0          0          0          0 # SR_LN(R0)
           0.2             1           0.8           0.8          0.24             3         -1          0          0          0          0          0          0          0 # SR_BH_steep
             0             2           0.5           0.5            99             0         -6          0          0          0          0          0          0          0 # SR_sigmaR
            -5             5             0             0            99             0        -99          0          0          0          0          0          1          1 # SR_regime
             0             2             0             1            99             0        -99          0          0          0          0          0          0          0 # SR_autocorr
# timevary SR parameters
 -5 5 -0.11677 0 2.5 6 1 # SR_regime_BLK1add_1970
1 #do_recdev:  0=none; 1=devvector (R=F(SSB)+dev); 2=deviations (R=F(SSB)+dev); 3=deviations (R=R0*dev; dev2=R-f(SSB)); 4=like 3 with sum(dev2) adding penalty
1995 # first year of main recr_devs; early devs can preceed this era
2018 # last year of main recr_devs; forecast devs start in following year
2 #_recdev phase 
1 # (0/1) to read 13 advanced options
 -5 #_recdev_early_start (0=none; neg value makes relative to recdev_start)
 5 #_recdev_early_phase
 1 #_forecast_recruitment phase (incl. late recr) (0 value resets to maxphase+1)
 1 #_lambda for Fcast_recr_like occurring before endyr+1
1958.1   #_last_early_yr_nobias_adj_in_MPD 
1990.0   #_first_yr_fullbias_adj_in_MPD 
2017.0   #_last_yr_fullbias_adj_in_MPD 
2020.1   #_first_recent_yr_nobias_adj_in_MPD 
0.4313 #_max_bias_adj_in_MPD (typical ~0.8; -3 sets all years to 0.0; -2 sets all non-forecast yrs w/ estimated recdevs to 1.0; -1 sets biasadj=1.0 for all yrs w/ recdevs)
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
#  1990E 1991E 1992E 1993E 1994E 1995R 1996R 1997R 1998R 1999R 2000R 2001R 2002R 2003R 2004R 2005R 2006R 2007R 2008R 2009R 2010R 2011R 2012R 2013R 2014R 2015R 2016R 2017R 2018R 2019F 2020F 2021F 2022F
#  -0.861332 -0.786955 -0.626552 -0.331787 0.405244 -0.120014 -0.593239 -0.644048 0.808399 -0.181858 0.143407 -0.322696 -0.342115 0.808268 -0.411241 0.873911 -0.111731 -0.596419 1.62308 -0.530767 -0.23684 -0.495591 1.31219 -0.49422 -0.544223 -0.384028 0.557127 0.419496 -0.536854 0.731553 -0.00843392 0 0
#
#Fishing Mortality info 
0.03 # F ballpark value in units of annual_F
-1999 # F ballpark year (neg value to disable)
3 # F_Method:  1=Pope midseason rate; 2=F as parameter; 3=F as hybrid; 4=fleet-specific parm/hybrid (#4 is superset of #2 and #3 and is recommended)
4 # max F (methods 2-4) or harvest fraction (method 1)
4  # N iterations for tuning in hybrid mode; recommend 3 (faster) to 5 (more precise if many fleets)
#
#_initial_F_parms; for each fleet x season that has init_catch; nest season in fleet; count = 3
#_for unconstrained init_F, use an arbitrary initial catch and set lambda=0 for its logL
#_ LO HI INIT PRIOR PR_SD  PR_type  PHASE
 0 0.2 0.00104116 0.03 1000 6 1 # InitF_seas_1_flt_2FS2_BRA
 0 0.2 0.0116152 0.03 1000 6 1 # InitF_seas_1_flt_3FS3_CHI_TAI
 0 0.2 0.00987771 0.03 1000 6 1 # InitF_seas_1_flt_4FS4_JPN
#
# F rates by fleet x season
# Yr:  1971 1972 1973 1974 1975 1976 1977 1978 1979 1980 1981 1982 1983 1984 1985 1986 1987 1988 1989 1990 1991 1992 1993 1994 1995 1996 1997 1998 1999 2000 2001 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022
# seas:  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
# FS1_EU_SPN 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.0297699 0.0536075 0.0441724 0.0424323 0.0426451 0.0543746 0.0654746 0.101854 0.0969355 0.0488946 0.0533173 0.069217 0.0682265 0.0768413 0.0522737 0.0628144 0.0686549 0.0601093 0.0831393 0.0849302 0.0890506 0.116224 0.120341 0.142482 0.110852 0.0730051 0.0757691 0.0658616 0.0641264 0.0722241 0.0879628 0.129693 0.11031 0.131103 0.0753302
# FS2_BRA 0.000345245 0.00026977 0.000357729 0.00102769 0.001125 0.000790582 0.000827746 0.000792442 0.00112662 0.00344021 0.00142712 0.00222638 0.00170799 0.00101695 0.00122239 0.00163744 0.00206593 0.00255613 0.00263157 0.00394994 0.00315165 0.00646757 0.00521596 0.00433612 0.00590829 0.00619959 0.0142995 0.0138829 0.0176815 0.0115417 0.0150458 0.0135352 0.0149074 0.0116142 0.0177974 0.0183581 0.0185147 0.0137626 0.008503 0.00971064 0.0122076 0.00936422 0.00557327 0.0135446 0.01235 0.00658919 0.0107539 0.0153368 0.0201162 0.0190258 0.0263719 0.00959814
# FS3_CHI_TAI 0.0112423 0.0141253 0.0136096 0.0111338 0.0098218 0.0118144 0.0109071 0.0108143 0.0103759 0.00965289 0.00953996 0.00999994 0.00701364 0.00449256 0.00519838 0.011661 0.0133335 0.0126026 0.0172797 0.029502 0.0244906 0.0365005 0.0214783 0.0338051 0.0329559 0.0541867 0.0482866 0.0464787 0.0461809 0.0519812 0.0357496 0.0500742 0.04297 0.0358574 0.0304942 0.0149578 0.0134095 0.0112141 0.0080466 0.00944312 0.0122089 0.0115436 0.0113146 0.0104292 0.00830014 0.00855341 0.00864112 0.00586762 0.00384693 0.00627627 0.00509896 0.00820363
# FS4_JPN 0.00318435 0.00212433 0.00690526 0.00184454 0.00176353 0.00132679 0.0155732 0.0184054 0.0207168 0.0236394 0.0121502 0.0262624 0.0077126 0.0207528 0.0167879 0.0210696 0.012874 0.0193453 0.0192086 0.0234857 0.0197416 0.0147971 0.0255983 0.0266631 0.0208908 0.0197516 0.0189784 0.0166872 0.014539 0.0140602 0.00798933 0.00690957 0.0263566 0.0130563 0.00814379 0.0160654 0.017616 0.0261741 0.0173261 0.0234883 0.0179067 0.0180857 0.0136102 0.0119735 0.00813456 0.00742775 0.0109055 0.0125539 0.00936126 0.00818008 0.0064871 0.014041
# FS5_URY 0 0 0 0 0 0 0 0 0 0 0.000166516 0.000605602 0.00119097 0.00169019 0.000931286 0.000330182 0.000218597 0.000177283 0.000151386 0.000215899 0.000114681 0.000314144 0.000260113 0.000276985 0.000202455 0.000994631 0.000729419 0.001039 0.000512764 0.000356806 0.000293442 0.000372422 0.00213297 0.0020853 0.00170038 0.00104194 0.00148585 0.00154921 0.00396172 0.000828274 0.00274416 0.00158971 0.000461073 0 0 0 0 0 0 0 0 0.00137491
# FS6_NAMB 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.00754402 0.00640235 0.0083297 0.00411364 0.0101362 0.00788645 0.0134732 0.0107647 0
# FS11_EU_POR 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.00672012 0.00769032 0.013015 0.00888715 0.0113838 0.0222617 0.0272519 0.0244684 0.0189009 0.0187379 0.0321165 0.0283503 0.0464555 0.0493586 0.0520928 0.0597521 0.0711015 0.0208933 0.0126243 0.0116516 0.017077 0.038665 0.0451365 0.0557055 0.0505007 0.059076 0.0463965 0.0363658
# FS10_ELSE 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.000109337 0.000243392 0.00038863 0.000433882 0.000199494 0.000638741 0.00192622 0.00109784 0.00262218 0.0123286 0.0143128 0.0117204 0.037027 0.0221773 0.0213332 0.0127377 0.00294318 0.0136052 0.0172458 0.00971462 0.00692879 0.0101913 0.00459048 0.00524659 0.00609423 0.00663667 0.0095826 0.00314266 0.0036408 0.0106622
#
#_Q_setup for fleets with cpue or survey data
#_1:  fleet number
#_2:  link type: (1=simple q, 1 parm; 2=mirror simple q, 1 mirrored parm; 3=q and power, 2 parm; 4=mirror with offset, 2 parm)
#_3:  extra input for link, i.e. mirror fleet# or dev index number
#_4:  0/1 to select extra sd parameter
#_5:  0/1 for biasadj or not
#_6:  0/1 to float
#_fleet	link link_info extra_se biasadj	float	#	fleetname
 1	 1	0	0	0	1	#	FS1_EU_SPN
 3	 1	0	0	0	1	#	CHI_TAI_index
 9	 1	0	0	0	1	#	BRA_index_TB1
 10	 1	0	0	0	1	#	BRA_index_TB2
 11	 1	0	0	0	1	#	JPN_index_TB1
 12	 1	0	0	0	1	#	JPN_index_TB2
-9999 0 0 0 0 0
#
#_Q_parms(if_any);Qunits_are_ln(q)
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
           -15            15      -5.66129             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_FS1_EU_SPN(1)
           -15            15      -8.62443             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_CHI_TAI_index
           -15            15      -8.32363             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_BRA_index_TB1
           -15            15      -7.94108             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_BRA_index_TB2
           -15            15      -7.94108             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_JPN_index_TB1
           -15            15      -8.62443             0             1             0         -1          0          0          0          0          0          0          0  #  LnQ_base_JPN_index_TB2
#_no timevary Q parameters
#
#_size_selex_patterns
#Pattern:_0;  parm=0; selex=1.0 for all sizes
#Pattern:_1;  parm=2; logistic; with 95% width specification
#Pattern:_5;  parm=2; mirror another size selex; PARMS pick the min-max bin to mirror
#Pattern:_11; parm=2; selex=1.0  for specified min-max population length bin range
#Pattern:_15; parm=0; mirror another age or length selex
#Pattern:_6;  parm=2+special; non-parm len selex
#Pattern:_43; parm=2+special+2;  like 6, with 2 additional param for scaling (average over bin range)
#Pattern:_8;  parm=8; double_logistic with smooth transitions and constant above Linf option
#Pattern:_9;  parm=6; simple 4-parm double logistic with starting length; parm 5 is first length; parm 6=1 does desc as offset
#Pattern:_21; parm=2+special; non-parm len selex, read as pairs of size, then selex
#Pattern:_22; parm=4; double_normal as in CASAL
#Pattern:_23; parm=6; double_normal where final value is directly equal to sp(6) so can be >1.0
#Pattern:_24; parm=6; double_normal with sel(minL) and sel(maxL), using joiners
#Pattern:_2;  parm=6; double_normal with sel(minL) and sel(maxL), using joiners, back compatibile version of 24 with 3.30.18 and older
#Pattern:_25; parm=3; exponential-logistic in length
#Pattern:_27; parm=special+3; cubic spline in length; parm1==1 resets knots; parm1==2 resets all 
#Pattern:_42; parm=special+3+2; cubic spline; like 27, with 2 additional param for scaling (average over bin range)
#_discard_options:_0=none;_1=define_retention;_2=retention&mortality;_3=all_discarded_dead;_4=define_dome-shaped_retention
#_Pattern Discard Male Special
 24 0 0 0 # 1 FS1_EU_SPN
 24 0 4 0 # 2 FS2_BRA
 24 0 0 0 # 3 FS3_CHI_TAI
 1 0 4 0 # 4 FS4_JPN
 1 0 0 0 # 5 FS5_URY
 1 0 0 0 # 6 FS6_NAMB
 24 0 0 0 # 7 FS11_EU_POR
 1 0 0 0 # 8 FS10_ELSE
 15 0 0 2 # 9 BRA_index_TB1
 15 0 0 2 # 10 BRA_index_TB2
 15 0 0 4 # 13 JPN_index_TB1
 15 0 0 4 # 15 JPN_index_TB2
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
#Pattern:_41; parm=2+nages+1; // like 17, with 2 additional param for scaling (average over bin range)
#Pattern:_18; parm=8; double logistic - smooth transition
#Pattern:_19; parm=6; simple 4-parm double logistic with starting age
#Pattern:_20; parm=6; double_normal,using joiners
#Pattern:_26; parm=3; exponential-logistic in age
#Pattern:_27; parm=3+special; cubic spline in age; parm1==1 resets knots; parm1==2 resets all 
#Pattern:_42; parm=2+special+3; // cubic spline; with 2 additional param for scaling (average over bin range)
#Age patterns entered with value >100 create Min_selage from first digit and pattern from remainder
#_Pattern Discard Male Special
 10 0 0 0 # 1 FS1_EU_SPN
 10 0 0 0 # 2 FS2_BRA
 10 0 0 0 # 3 FS3_CHI_TAI
 10 0 0 0 # 4 FS4_JPN
 10 0 0 0 # 5 FS5_URY
 10 0 0 0 # 6 FS6_NAMB
 10 0 0 0 # 7 FS11_EU_POR
 10 0 0 0 # 8 FS10_ELSE
 10 0 0 0 # 9 BRA_index_TB1
 10 0 0 0 # 10 BRA_index_TB2
 10 0 0 0 # 13 JPN_index_TB1
 10 0 0 0 # 15 JPN_index_TB2
#
#_          LO            HI          INIT         PRIOR         PR_SD       PR_type      PHASE    env-var    use_dev   dev_mnyr   dev_mxyr     dev_PH      Block    Blk_Fxn  #  parm_name
# 1   FS1_EU_SPN LenSelex
            15           365       201.151           190            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_FS1_EU_SPN(1)
           -15            15      -2.23718            15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_top_logit_FS1_EU_SPN(1)
            -4            12       6.89571       7.47721            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_FS1_EU_SPN(1)
           -15            15       5.99926           -15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_descend_se_FS1_EU_SPN(1)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_FS1_EU_SPN(1)
            -5            20      -2.66146            15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_end_logit_FS1_EU_SPN(1)
# 2   FS2_BRA LenSelex
            15           365       176.993           190            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_FS2_BRA(2)
           -15            15            15            15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_top_logit_FS2_BRA(2)
            -4            12       7.14342       7.47721            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_FS2_BRA(2)
           -15             6           -15           -15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_descend_se_FS2_BRA(2)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_FS2_BRA(2)
            -5            20            15            15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_end_logit_FS2_BRA(2)
           -20            20       19.8789             5            50             0         -3          0          0          0          0          0          0          0  #  SzSel_Fem_Peak_FS2_BRA(2)
            -4            12      0.451624             0            99             0         -2          0          0          0          0          0          0          0  #  SzSel_Fem_Ascend_FS2_BRA(2)
           -15            15             0             4            50             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Descend_FS2_BRA(2)
          -999            15      -493.048           -10            99             0         -3          0          0          0          0          0          0          0  #  SzSel_Fem_Final_FS2_BRA(2)
           -15            15       0.51823             4            50             0         -5          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_FS2_BRA(2)
# 3   FS3_CHI_TAI LenSelex
            15           365       203.799           190            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_FS3_CHI_TAI(3)
           -15            15            15            15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_top_logit_FS3_CHI_TAI(3)
            -4            12       7.23576       7.47721            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_FS3_CHI_TAI(3)
           -15             6           -15           -15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_descend_se_FS3_CHI_TAI(3)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_FS3_CHI_TAI(3)
            -5            20            15            15            99             0         -1          0          0          0          0          0          0          0  #  Size_DblN_end_logit_FS3_CHI_TAI(3)
# 4   FS4_JPN LenSelex
            50           190       143.691         144.4             0             0          2          0          0          0          0          0          0          0  #  Size_inflection_FS4_JPN(4)
          0.01           100          55.8             0             0             0         -3          0          0          0          0          0          0          0  #  Size_95%width_FS4_JPN(4)
           -50            50            -5             0             0             0         -2          0          0          0          0          0          0          0  #  SzSel_Fem_Infl_FS4_JPN(4)
           -50            50            -5             0             0             0         -3          0          0          0          0          0          0          0  #  SzSel_Fem_Slope_FS4_JPN(4)
            -1             5             1           0.8             0             0         -4          0          0          0          0          0          0          0  #  SzSel_Fem_Scale_FS4_JPN(4)
# 5   FS5_URY LenSelex
            50           180       128.982             0             0             0          2          0          0          0          0          0          0          0  #  Size_inflection_FS5_URY(5)
          0.01           100       38.1397             0             0             0          3          0          0          0          0          0          0          0  #  Size_95%width_FS5_URY(5)
# 6   FS6_NAMB LenSelex
            50           180       103.042             0             0             0          2          0          0          0          0          0          0          0  #  Size_inflection_FS6_NAMB(6)
          0.01           100       51.7507             0             0             0          3          0          0          0          0          0          0          0  #  Size_95%width_FS6_NAMB(6)
# 7   FS11_EU_POR LenSelex
            15           365       198.572           190            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_peak_FS11_EU_POR(7)
           -15            15      -2.22028            15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_top_logit_FS11_EU_POR(7)
            -4            12       6.18602       7.47721            99             0          2          0          0          0          0          0          0          0  #  Size_DblN_ascend_se_FS11_EU_POR(7)
           -15            15       5.99989           -15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_descend_se_FS11_EU_POR(7)
          -999            15           -15           -10            99             0         -2          0          0          0          0          0          0          0  #  Size_DblN_start_logit_FS11_EU_POR(7)
            -5            20      -2.00956            15            99             0          1          0          0          0          0          0          0          0  #  Size_DblN_end_logit_FS11_EU_POR(7)
# 8   FS10_ELSE LenSelex
            50           180       144.198             0             0             0          2          0          0          0          0          0          0          0  #  Size_inflection_FS10_ELSE(8)
          0.01           100       55.0371             0             0             0          3          0          0          0          0          0          0          0  #  Size_95%width_FS10_ELSE(8)
# 1   FS1_EU_SPN AgeSelex
# 2   FS2_BRA AgeSelex
# 3   FS3_CHI_TAI AgeSelex
# 4   FS4_JPN AgeSelex
# 5   FS5_URY AgeSelex
# 6   FS6_NAMB AgeSelex
# 7   FS11_EU_POR AgeSelex
# 8   FS10_ELSE AgeSelex
#_No_Dirichlet parameters
#_no timevary selex parameters
#
0   #  use 2D_AR1 selectivity(0/1)
#_no 2D_AR1 selex offset used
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
#_Factor  Fleet  Value
  #    1      1    0.0379
  #    1      2    0.1502
  #    1      3    0.2583
  #    1      4    0.0016
4 1 3.3011
4 2 1.3223
4 3 1.9133
4 4 2.0352
4 5 2.0744
4 6 2.1638
4 7 10.0395
4 8 1.4323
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
 9 2 1 1 1
 9 3 1 1 1
 9 4 1 1 1
-9999  1  1  1  1  #  terminator
#
# lambdas (for info only; columns are phases)
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_1
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_3
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_CPUE/survey:_4
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_5
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_6
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_7
#  0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 #_CPUE/survey:_8
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_1
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_3
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_4
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_5
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_6
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_7
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_lencomp:_8
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch1
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch2
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch3
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch4
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch5
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch6
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch7
#  1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 #_init_equ_catch8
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

