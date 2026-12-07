*==============================================================
* Table 0: Descriptive statistics for the variables used in the
* TWFE and DDML regressions (dml_auto_rf_grad_ver1_annotated.do,
* make_regression_tables.do, make_ddml_tables.do)
*
* Variables: outcomes  lfp_rate lfp_basic lfp_inter lfp_advanced rtfpna
*            treatment auto_log, d_AutoHigh (country comparison)
*            controls  $X (same 10 controls as the regressions)
*            highincome (used for the interaction)
*
* Statistics: N, countries, mean, SD, variance, min, max
*
* Sample (built exactly like the regressions: GEO dropped, lags
* created before any rows are dropped): rows with treatment, all
* controls and highincome non-missing and at least one outcome
* non-missing (union of the estimation samples)
*
* Needs: estout   (ssc install estout, replace)
* Output: outputs\Table0_descriptive_stats.rtf
*==============================================================
clear all
cd "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics"
import delimited "data\processed\panel_final_pli.csv", clear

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

global Y  lfp_rate lfp_basic lfp_inter lfp_advanced rtfpna
global D2 auto_log d_AutoHigh
global X  ln_pl_i ln_pl_c l_unemp_rate rel_service_emp government_effectiveness dependency_ratio mys urban l_ln_trade fertility

*--------------------------------------------------------------
* Labels (used as row names in the table)
*--------------------------------------------------------------
label variable lfp_rate                 "Labor force participation rate"
label variable lfp_basic                "LFP rate, basic education"
label variable lfp_inter                "LFP rate, intermediate education"
label variable lfp_advanced             "LFP rate, advanced education"
label variable rtfpna                  "TFP at constant national prices (2017=1)"
label variable auto_log                 "Automation exposure"
label variable d_AutoHigh               "Automation exposure x High income"
label variable ln_pl_i                  "Log price level of capital (investment)"
label variable ln_pl_c                  "Log price level of consumption"
label variable l_unemp_rate             "Unemployment rate (t-1)"
label variable rel_service_emp          "Relative service employment"
label variable government_effectiveness "Government effectiveness"
label variable dependency_ratio         "Dependency ratio"
label variable mys                      "Mean years of schooling"
label variable urban                    "Urbanization"
label variable l_ln_trade               "Log trade (t-1)"
label variable fertility                "Fertility rate"
label variable highincome               "High income (dummy)"

*--------------------------------------------------------------
* Sample: treatment, all controls and highincome non-missing and
* at least one outcome non-missing (union of estimation samples)
*--------------------------------------------------------------
egen miss_dx = rowmiss($D2 $X highincome)
egen n_y     = rownonmiss($Y)
keep if miss_dx == 0 & n_y > 0

local vars $Y $D2 $X highincome

*--------------------------------------------------------------
* Statistics (tabstat uses all non-missing values of each variable)
*--------------------------------------------------------------
eststo clear
eststo desc: estpost tabstat `vars', ///
    statistics(count mean sd variance min max) ///
    columns(statistics)

* Number of countries behind each variable
capture matrix drop C
foreach v of local vars {
    quietly levelsof cid if !missing(`v'), local(cl)
    local nc : word count `cl'
    matrix C = (nullmat(C), `nc')
}
matrix colnames C = `vars'
estadd matrix countries = C : desc

*--------------------------------------------------------------
* Table 0 (written to a temporary file first, then the page is
* switched to landscape)
*--------------------------------------------------------------
tempfile tab
esttab desc using "`tab'.rtf", replace ///
    title("Table 0. Descriptive statistics") ///
    cells("count(fmt(%9.0fc)) countries(fmt(%9.0fc)) mean(fmt(3)) sd(fmt(3)) variance(fmt(3)) min(fmt(3)) max(fmt(3))") ///
    collabels("N" "Countries" "Mean" "SD" "Variance" "Min" "Max") ///
    label noobs nonumbers nomtitles varwidth(40) modelwidth(10) nonotes ///
    addnotes("Notes: Sample covers all country-years used in the regressions. Statistics use all non-missing values of each variable. Lagged variables (t-1) are built before the sample restriction.")

* Landscape page: US Letter turned sideways (11 x 8.5 in), 1-inch margins
* (for A4 use \paperw16838\paperh11906)
filefilter "`tab'.rtf" "outputs\Table0_descriptive_stats.rtf", ///
    from("{\BSrtf1") ///
    to("{\BSrtf1\BSlandscape\BSpaperw15840\BSpaperh12240\BSmargl1440\BSmargr1440\BSmargt1440\BSmargb1440") ///
    replace

di as result "Saved outputs\Table0_descriptive_stats.rtf (landscape)"
