*==============================================================
* DDML regression tables (English)
* Table 3: DDML, pooled effect (no country comparison)
* Table 4: DDML, country comparison
* Columns = outcomes. Rows = learners (one block per learner).
* Method: partially linear DDML, 5 folds, 5 resamples (mean over
*         resamples), country-clustered folds, SEs clustered by
*         country. Country and year FE are partialled out first.
* Needs: ddml, pystacked (with Python), estout
*        ssc install estout, replace
* Output: Table3_ddml_pooled.rtf and Table4_ddml_country_comparison.rtf
* Note: 5 outcomes x 6 learners x 2 specifications = 60 DDML fits,
*       so this can take a long time.
*==============================================================
clear all
cd "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics"
import delimited "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics\data\processed\panel_final_pli"

encode country_code, gen(cid)
drop if country_code == "GEO"
xtset cid year

rename fertility_rate fertility

gen ln_pl_i = ln(pl_i)
gen ln_pl_c = ln(pl_c)
gen log_diff = ln_pl_i - ln_pl_c
gen auto_log = rti_i * log_diff

gen l_ln_trade   = L1.ln_trade
gen l_unemp_rate = L1.unemp_rate
gen d_AutoHigh   = highincome * auto_log

global D  auto_log
global D2 auto_log d_AutoHigh
global X  ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility

local outcomes lfp_rate lfp_basic lfp_inter lfp_advanced rtfpna

* Learners: short name, pystacked methods, and row label
local lnames ols lassocv rf gradboost rfgb allthree
local meth1 "ols"
local meth2 "lassocv"
local meth3 "rf"
local meth4 "gradboost"
local meth5 "rf gradboost"
local meth6 "lassocv rf gradboost"
local lab1 "OLS"
local lab2 "Lasso (CV)"
local lab3 "Random forest"
local lab4 "Gradient boosting"
local lab5 "Random forest + gradient boosting (stacked)"
local lab6 "Lasso + random forest + gradient boosting (stacked)"

eststo clear

*--------------------------------------------------------------
* Table 3 estimation: pooled effect, treatment $D
*--------------------------------------------------------------
foreach y of local outcomes {
    preserve
    egen miss = rowmiss(`y' $D $X highincome)
    keep if miss==0
    xtset cid year

    quietly levelsof cid, local(cl)
    local nc : word count `cl'

    foreach v in `y' $D $X {
        reghdfe `v', absorb(cid year) resid
        predict r_`v', resid
    }
    global rX
    foreach v in $X {
        global rX $rX r_`v'
    }

    capture matrix drop B
    capture matrix drop S
    local names ""

    forvalues k = 1/6 {
        local m "`meth`k''"
        local nm : word `k' of `lnames'

        set seed 59328
        ddml init partial, kfolds(5) reps(5) fcluster(cid)
        ddml E[Y|X]: pystacked r_`y' $rX, type(reg) methods(`m')
        ddml E[D|X]: pystacked r_auto_log $rX, type(reg) methods(`m')
        ddml crossfit
        ddml estimate, robust cluster(cid)

        local N = e(N)
        matrix B = (nullmat(B), _b[r_auto_log])
        matrix S = (nullmat(S), _se[r_auto_log])
        local names `names' `nm'_auto
    }

    matrix colnames B = `names'
    matrix V = diag(S) * diag(S)
    matrix colnames V = `names'
    matrix rownames V = `names'
    ereturn post B V, obs(`N') depname(`y')
    estadd scalar nclust = `nc'
    estadd local fe "Yes"
    estadd local ctrl "Yes"
    eststo ddml1_`y'
    capture matrix drop V
    restore
}

*--------------------------------------------------------------
* Table 4 estimation: country comparison, treatments $D2
*--------------------------------------------------------------
foreach y of local outcomes {
    preserve
    egen miss = rowmiss(`y' $D2 $X highincome)
    keep if miss==0
    xtset cid year

    quietly levelsof cid, local(cl)
    local nc : word count `cl'

    foreach v in `y' $D2 $X {
        reghdfe `v', absorb(cid year) resid
        predict r_`v', resid
    }
    global rX
    foreach v in $X {
        global rX $rX r_`v'
    }

    capture matrix drop B
    capture matrix drop S
    local names ""

    forvalues k = 1/6 {
        local m "`meth`k''"
        local nm : word `k' of `lnames'

        set seed 59328
        ddml init partial, kfolds(5) reps(5) fcluster(cid)
        ddml E[Y|X]: pystacked r_`y' $rX, type(reg) methods(`m')
        foreach d of global D2 {
            ddml E[D|X]: pystacked r_`d' $rX, type(reg) methods(`m')
        }
        ddml crossfit
        ddml estimate, robust cluster(cid)

        local N = e(N)
        local b1 = _b[r_auto_log]
        local s1 = _se[r_auto_log]
        local b2 = _b[r_d_AutoHigh]
        local s2 = _se[r_d_AutoHigh]
        quietly lincom r_auto_log + r_d_AutoHigh
        local b3 = r(estimate)
        local s3 = r(se)

        matrix B = (nullmat(B), `b1', `b2', `b3')
        matrix S = (nullmat(S), `s1', `s2', `s3')
        local names `names' `nm'_auto `nm'_high `nm'_tot
    }

    matrix colnames B = `names'
    matrix V = diag(S) * diag(S)
    matrix colnames V = `names'
    matrix rownames V = `names'
    ereturn post B V, obs(`N') depname(`y')
    estadd scalar nclust = `nc'
    estadd local fe "Yes"
    estadd local ctrl "Yes"
    eststo ddml2_`y'
    capture matrix drop V
    restore
}

*--------------------------------------------------------------
* Labels
*--------------------------------------------------------------
local mt `""Labor force participation rate" "LFP rate, basic education" "LFP rate, intermediate education" "LFP rate, advanced education" "TFP at constant national prices (2017=1)""'

local clab1 ""
local clab2 ""
forvalues k = 1/6 {
    local nm : word `k' of `lnames'
    local lb "`lab`k''"
    local clab1 `"`clab1' `nm'_auto "`lb'""'
    local clab2 `"`clab2' `nm'_auto "`lb': Automation exposure" `nm'_high "`lb': Automation exposure x High income" `nm'_tot "`lb': Total effect, high-income countries""'
}

*--------------------------------------------------------------
* Table 3: DDML, no country comparison
*--------------------------------------------------------------
esttab ddml1_lfp_rate ddml1_lfp_basic ddml1_lfp_inter ddml1_lfp_advanced ddml1_rtfpna ///
    using "outputs\Table3_ddml_pooled.rtf", replace ///
    title("Table 3. Automation exposure and labor market outcomes: double machine learning estimates") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    coeflabels(`clab1') ///
    mtitles(`mt') nodepvars ///
    scalars("fe Country and year fixed effects" "ctrl Controls" ///
            "N Observations" "nclust Countries") ///
    sfmt(%9.0g %9.0g %9.0fc %9.0fc) noobs ///
    varwidth(46) modelwidth(18) nonotes ///
    addnotes("Notes: ***: p < 0.01; **: p < 0.05; *: p < 0.10. Each row reports the coefficient on automation exposure from a partially linear DDML model estimated with the learner shown, with the standard error in parentheses. Five-fold cross-fitting with country-clustered folds, averaged over five resamples. Standard errors clustered by country. Country and year fixed effects and all controls are partialled out before estimation.")

*--------------------------------------------------------------
* Table 4: DDML, country comparison
*--------------------------------------------------------------
esttab ddml2_lfp_rate ddml2_lfp_basic ddml2_lfp_inter ddml2_lfp_advanced ddml2_rtfpna ///
    using "outputs\Table4_ddml_country_comparison.rtf", replace ///
    title("Table 4. Automation exposure and labor market outcomes: country comparison, double machine learning estimates") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    coeflabels(`clab2') ///
    mtitles(`mt') nodepvars ///
    scalars("fe Country and year fixed effects" "ctrl Controls" ///
            "N Observations" "nclust Countries") ///
    sfmt(%9.0g %9.0g %9.0fc %9.0fc) noobs ///
    varwidth(60) modelwidth(18) nonotes ///
    addnotes("Notes: ***: p < 0.01; **: p < 0.05; *: p < 0.10. For each learner, the first row is the effect of automation exposure in non-high-income countries, the second is the additional effect in high-income countries, and the third is the total effect for high-income countries (linear combination of the two). Standard errors are in parentheses. Five-fold cross-fitting with country-clustered folds, averaged over five resamples. Standard errors clustered by country. Country and year fixed effects and all controls are partialled out before estimation.")
