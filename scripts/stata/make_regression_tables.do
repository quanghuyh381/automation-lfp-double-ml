*==============================================================
* Regression tables (English), styled after the reference table
* Table 1: pooled effect, no country comparison  (treatment $D)
* Table 2: country comparison (auto_log and auto_log x High income)
* Estimator: two-way FE (reghdfe), country and year FE,
*            standard errors clustered by country
* Needs: ssc install estout, replace   and   ssc install reghdfe, replace
* Output: Table1_pooled.rtf and Table2_country_comparison.rtf (open in Word)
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

*--------------------------------------------------------------
* Estimation: one model per outcome, own estimation sample
*--------------------------------------------------------------
eststo clear

foreach y of local outcomes {

    * ---- Table 1: no country comparison ----
    preserve
    egen miss = rowmiss(`y' $D $X highincome)
    keep if miss==0
    reghdfe `y' $D $X, absorb(cid year) vce(cluster cid)
    estadd local cfe "Yes"
    estadd local yfe "Yes"
    estadd local sety "Clustered by country"
    eststo t1_`y'
    restore

    * ---- Table 2: country comparison ----
    preserve
    egen miss = rowmiss(`y' $D2 $X highincome)
    keep if miss==0
    reghdfe `y' $D2 $X, absorb(cid year) vce(cluster cid)
    estadd local cfe "Yes"
    estadd local yfe "Yes"
    estadd local sety "Clustered by country"
    quietly lincom auto_log + d_AutoHigh
    local b  = r(estimate)
    local se = r(se)
    local p  = r(p)
    local st = cond(`p'<0.01,"***",cond(`p'<0.05,"**",cond(`p'<0.10,"*","")))
    estadd local tot "`: display %5.3f `b''`st' (`: display %5.3f `se'')"
    eststo t2_`y'
    restore
}

*--------------------------------------------------------------
* Labels
*--------------------------------------------------------------
local mt `""Labor force participation rate" "LFP rate, basic education" "LFP rate, intermediate education" "LFP rate, advanced education" "TFP at constant national prices (2017=1)""'

local clab1 auto_log "Automation exposure" ///
    ln_pl_i "Log price level of capital (investment)" ///
    ln_pl_c "Log price level of consumption" ///
    l_unemp_rate "Unemployment rate (t-1)" ///
    rel_service_emp "Relative service employment" ///
    government_effectiveness "Government effectiveness" ///
    dependency_ratio "Dependency ratio" ///
    mys "Mean years of schooling" ///
    urban "Urbanization" ///
    l_ln_trade "Log trade (t-1)" ///
    fertility "Fertility rate"

local clab2 auto_log "Automation exposure" ///
    d_AutoHigh "Automation exposure x High income" ///
    ln_pl_i "Log price level of capital (investment)" ///
    ln_pl_c "Log price level of consumption" ///
    l_unemp_rate "Unemployment rate (t-1)" ///
    rel_service_emp "Relative service employment" ///
    government_effectiveness "Government effectiveness" ///
    dependency_ratio "Dependency ratio" ///
    mys "Mean years of schooling" ///
    urban "Urbanization" ///
    l_ln_trade "Log trade (t-1)" ///
    fertility "Fertility rate"

*--------------------------------------------------------------
* Table 1: no country comparison
*--------------------------------------------------------------
esttab t1_lfp_rate t1_lfp_basic t1_lfp_inter t1_lfp_advanced t1_rtfpna ///
    using "outputs\Table1_pooled.rtf", replace ///
    title("Table 1. Automation exposure and labor market outcomes") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    order(auto_log $X) keep(auto_log $X) ///
    coeflabels(`clab1') ///
    mtitles(`mt') nodepvars ///
    scalars("cfe Country fixed effects" "yfe Year fixed effects" ///
            "N Observations" "r2_a Adjusted R-squared" "sety Standard errors") ///
    sfmt(%9.0g %9.0g %9.0fc %9.3f %9.0g) noobs ///
    varwidth(34) modelwidth(18) nonotes ///
    addnotes("Notes: ***: p < 0.01; **: p < 0.05; *: p < 0.10. Standard errors clustered by country are in parentheses. Controls are as listed in the table.")

*--------------------------------------------------------------
* Table 2: country comparison
*--------------------------------------------------------------
esttab t2_lfp_rate t2_lfp_basic t2_lfp_inter t2_lfp_advanced t2_rtfpna ///
    using "outputs\Table2_country_comparison.rtf", replace ///
    title("Table 2. Automation exposure and labor market outcomes: country comparison") ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    order(auto_log d_AutoHigh $X) keep(auto_log d_AutoHigh $X) ///
    coeflabels(`clab2') ///
    mtitles(`mt') nodepvars ///
    scalars("tot Total effect, high-income countries" ///
            "cfe Country fixed effects" "yfe Year fixed effects" ///
            "N Observations" "r2_a Adjusted R-squared" "sety Standard errors") ///
    sfmt(%9.0g %9.0g %9.0g %9.0fc %9.3f %9.0g) noobs ///
    varwidth(34) modelwidth(18) nonotes ///
    addnotes("Notes: ***: p < 0.01; **: p < 0.05; *: p < 0.10. Standard errors clustered by country are in parentheses. Total effect = automation exposure + automation exposure x High income (linear combination, standard error in parentheses). Controls are as listed in the table.")
