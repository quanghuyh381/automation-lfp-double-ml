*==============================================================
* RUN 1 | Outcome: lfp_rate (Labor Force Participation Rate)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE (reghdfe), RESET test, then DDML with
*        OLS, lassocv, rf, gradboost, rf+gradboost, lassocv+rf+gradboost
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
global D auto_log
global X ln_pl_i ln_pl_c l_unemp_rate government_effectiveness dependency_ratio mys urban l_ln_trade fertility rel_service_emp
global Y lfp_rate

egen miss = rowmiss($Y $D $X highincome)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)

*==============================================================
* RUN 2 | Outcome: lfp_rate (Labor Force Participation Rate)
* Treatment: $D2 = auto_log + d_AutoHigh (country comparison effect)
* auto_log = effect for non-high-income countries;
* d_AutoHigh = extra effect for high-income countries;
* lincom = total effect for high-income countries
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen ln_fertility = ln(fertility)
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
gen d_AutoHigh = highincome * auto_log

global D2 auto_log d_AutoHigh
global X ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility
global Y lfp_rate

egen miss = rowmiss($Y $D2 $X highincome)
keep if miss==0
xtset cid year

reghdfe $Y $D2 $X, absorb(cid year) vce(cluster cid)
lincom auto_log + d_AutoHigh

foreach v in $Y $D2 $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}

global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(ols)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(ols)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(lassocv)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(lassocv)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(rf)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(rf)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(rf gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_rate $rX, type(reg) methods(lassocv rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(lassocv rf gradboost)
}
ddml crossfit
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
ddml estimate, robust cluster(cid)
lincom r_auto_log + r_d_AutoHigh

*==============================================================
* RUN 3 | Outcome: lfp_basic (LFP Rate, basic education)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE, RESET test, then DDML with all learners
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
global D auto_log
global X ln_pl_i ln_pl_c l_unemp_rate government_effectiveness dependency_ratio mys urban l_ln_trade fertility rel_service_emp
global Y lfp_basic

egen miss = rowmiss($Y $D $X highincome)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)

*==============================================================
* RUN 4 | Outcome: lfp_basic (LFP Rate, basic education)
* Treatment: $D2 = auto_log + d_AutoHigh (country comparison effect)
* lincom = total effect for high-income countries
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen ln_fertility = ln(fertility)
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
gen d_AutoHigh = highincome * auto_log

global D2 auto_log d_AutoHigh
global X ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility
global Y lfp_basic

egen miss = rowmiss($Y $D2 $X highincome)
keep if miss==0
xtset cid year

reghdfe $Y $D2 $X, absorb(cid year) vce(cluster cid)
lincom auto_log + d_AutoHigh

foreach v in $Y $D2 $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}

global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(ols)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(ols)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(lassocv)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(lassocv)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(rf)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(rf)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(rf gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_basic $rX, type(reg) methods(lassocv rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(lassocv rf gradboost)
}
ddml crossfit
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
ddml estimate, robust cluster(cid)
lincom r_auto_log + r_d_AutoHigh

*==============================================================
* RUN 5 | Outcome: lfp_inter (LFP Rate, intermediate education)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE, RESET test, then DDML with all learners
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
global D auto_log
global X ln_pl_i ln_pl_c l_unemp_rate government_effectiveness dependency_ratio mys urban l_ln_trade fertility rel_service_emp
global Y lfp_inter

egen miss = rowmiss($Y $D $X highincome)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)

*==============================================================
* RUN 6 | Outcome: lfp_inter (LFP Rate, intermediate education)
* Treatment: $D2 = auto_log + d_AutoHigh (country comparison effect)
* lincom = total effect for high-income countries
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen ln_fertility = ln(fertility)
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
gen d_AutoHigh = highincome * auto_log

global D2 auto_log d_AutoHigh
global X ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility
global Y lfp_inter

egen miss = rowmiss($Y $D2 $X highincome)
keep if miss==0
xtset cid year

reghdfe $Y $D2 $X, absorb(cid year) vce(cluster cid)
lincom auto_log + d_AutoHigh

foreach v in $Y $D2 $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}

global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(ols)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(ols)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(lassocv)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(lassocv)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(rf)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(rf)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(rf gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_inter $rX, type(reg) methods(lassocv rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(lassocv rf gradboost)
}
ddml crossfit
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
ddml estimate, robust cluster(cid)
lincom r_auto_log + r_d_AutoHigh

*==============================================================
* RUN 7 | Outcome: lfp_advanced (LFP Rate, advanced education)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE, RESET test, then DDML with all learners
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
global D auto_log
global X ln_pl_i ln_pl_c l_unemp_rate government_effectiveness dependency_ratio mys urban l_ln_trade fertility rel_service_emp
global Y lfp_advanced

egen miss = rowmiss($Y $D $X highincome)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)

*==============================================================
* RUN 8 | Outcome: lfp_advanced (LFP Rate, advanced education)
* Treatment: $D2 = auto_log + d_AutoHigh (country comparison effect)
* lincom = total effect for high-income countries
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen ln_fertility = ln(fertility)
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
gen d_AutoHigh = highincome * auto_log

global D2 auto_log d_AutoHigh
global X ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility
global Y lfp_advanced

egen miss = rowmiss($Y $D2 $X highincome)
keep if miss==0
xtset cid year

reghdfe $Y $D2 $X, absorb(cid year) vce(cluster cid)
lincom auto_log + d_AutoHigh

foreach v in $Y $D2 $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}

global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(ols)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(ols)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(lassocv)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(lassocv)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(rf)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(rf)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(rf gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_lfp_advanced $rX, type(reg) methods(lassocv rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(lassocv rf gradboost)
}
ddml crossfit
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
ddml estimate, robust cluster(cid)
lincom r_auto_log + r_d_AutoHigh

*==============================================================
* RUN 9 | Outcome: rtfpna (TFP at constant national prices, 2017=1)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE, RESET test, then DDML with all learners
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
global D auto_log
global X ln_pl_i ln_pl_c l_unemp_rate government_effectiveness dependency_ratio mys urban l_ln_trade fertility rel_service_emp
global Y rtfpna

egen miss = rowmiss($Y $D $X highincome)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) method(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)

*==============================================================
* RUN 10 | Outcome: rtfpna (TFP at constant national prices, 2017=1)
* Treatment: $D2 = auto_log + d_AutoHigh (country comparison effect)
* lincom = total effect for high-income countries
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen ln_fertility = ln(fertility)
gen l_trade_unemp = l_ln_trade*l_unemp_rate
   
gen d_AutoHigh = highincome * auto_log

global D2 auto_log d_AutoHigh
global X ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility
global Y rtfpna

egen miss = rowmiss($Y $D2 $X highincome)
keep if miss==0
xtset cid year

reghdfe $Y $D2 $X, absorb(cid year) vce(cluster cid)
lincom auto_log + d_AutoHigh

foreach v in $Y $D2 $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}

global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(ols)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(ols)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(lassocv)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(lassocv)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(rf)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(rf)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(rf gradboost)
}
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
lincom r_auto_log + r_d_AutoHigh

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_rtfpna $rX, type(reg) methods(lassocv rf gradboost)
foreach d of global D2 {
    ddml E[D|X]: pystacked r_`d' $rX, type(reg) method(lassocv rf gradboost)
}
ddml crossfit
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)
*==============================================================
* RUN 11 | Outcome: unemp_rate (unemployment rate)
*         (l_unemp_rate removed from the controls)
* Treatment: $D = auto_log (pooled effect, all countries)
* Steps: TWFE, RESET test, then DDML with
*        OLS, lassocv, rf, gradboost, rf+gradboost, lassocv+rf+gradboost
*==============================================================
clear all
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff


gen l_ln_trade    = L1.ln_trade
gen l_unemp_rate  = L1.unemp_rate
gen ln_fertility  = ln(fertility)
gen d_AutoHigh    = highincome * auto_log
gen l_trade_unemp = l_ln_trade*l_unemp_rate
gen ln_ctfp = ln(ctfp)
gen ln_rtfpna = ln(rtfpna)
gen f_ln_rtfpna = F.ln_rtfpna
gen f_ln_ctfp = F.ln_ctfp
   
global D auto_log
global X government_effectiveness dependency_ratio mys urban fertility rel_service_emp l_ln_trade l_unemp_rate
global Y ln_ctfp

egen miss = rowmiss($Y $D $X)
keep if miss==0
xtset cid year

corr $Y $D $X
graph matrix $Y $D $X

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid)
test ln_pl_i + ln_pl_c = 0

reghdfe $Y $D $X, absorb(cid year) vce(cluster cid) resid
predict double res, resid
gen double yhat = $Y - res                 
summ yhat
replace yhat = (yhat - r(mean)) / r(sd)
gen yhat2 = yhat^2
gen yhat3 = yhat^3
gen yhat4 = yhat^4
reghdfe $Y $D $X yhat2 yhat3 yhat4, absorb(cid year) vce(cluster cid)
test yhat2 yhat3 yhat4

foreach v in $Y $D $X {
    reghdfe `v', absorb(cid year) resid
    predict r_`v', resid
}


global rX
foreach v in $X {
    global rX $rX r_`v'
}

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_ln_ctfp $rX, type(reg) methods(ols)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(ols)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_ln_ctfp $rX, type(reg) methods(lassocv)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(lassocv)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(n)    

scatter r_ln_rtfpna r_auto_log
corr ln_rtfpna auto_log

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_ln_rtfpna $rX, type(reg) methods(rf)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(rf)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)   

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_ln_ctf $rX, type(reg) methods(gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)   
ddml extract, show(n)      

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_unemp_rate $rX, type(reg) methods(rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights) 

set seed 59328
ddml init partial, kfolds(5) reps(5) fcluster(cid)
ddml E[Y|X]: pystacked r_unemp_rate $rX, type(reg) methods(lassocv rf gradboost)
ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(lassocv rf gradboost)
ddml crossfit
ddml estimate, robust cluster(cid)
ddml desc, all
ddml extract, show(mse)
ddml extract, show(stweights)