*==============================================================
* Table A1: Variable definitions, sources and roles
* Columns: Variable | Symbol | Definition | Source | Role
* Roles:   Outcome (main), Outcome (secondary), Treatment,
*          Moderator, Control
* Symbol:  Stata variable name used in the regression do-files
*
* Covers the variables used in the TWFE and DDML regressions
* (dml_auto_rf_grad_ver1_annotated.do, make_regression_tables.do,
* make_ddml_tables.do). Needs no data and no extra packages: the
* RTF file is written directly with -file write-.
*
* Output: outputs\TableA1_variable_definitions.rtf (landscape)
*==============================================================
clear all
cd "C:\Users\LAPTOP\Documents\Research Scripts on Labor Economics"

* Source citations (fill in the WDI access date)
local wdi  "World Bank, World Development Indicators (accessed [access date])"
local pwt  "Penn World Table 10.01 (Feenstra, Inklaar, and Timmer, 2015)"

*--------------------------------------------------------------
* Helper: write one table row
*   addrow "variable" "symbol" "definition" "source" "role" [head|last]
*   head = bold header row with top and bottom rules, repeated
*          at the top of each page
*   last = bottom rule under the row
*   All cells are left-aligned (\ql).
*--------------------------------------------------------------
capture program drop addrow
program define addrow
    args v y d s r b
    local brd ""
    local hdr ""
    if "`b'" == "head" local hdr "\trhdr"
    if "`b'" == "head" local brd "\clbrdrt\brdrs\brdrw15\clbrdrb\brdrs\brdrw10"
    if "`b'" == "last" local brd "\clbrdrb\brdrs\brdrw15"
    * Column widths in twips (landscape Letter, 1-inch margins = 12960)
    file write fh "\trowd\trgaph108\trleft0\trkeep`hdr'" ///
        "`brd'\cellx2200" "`brd'\cellx4550" "`brd'\cellx8950" "`brd'\cellx11650" "`brd'\cellx12960" _n
    file write fh "\pard\intbl\ql\sb40\sa40\fs20 " `"`v'"' "\cell" ///
                  "\pard\intbl\ql\sb40\sa40\fs20 " `"`y'"' "\cell" ///
                  "\pard\intbl\ql\sb40\sa40\fs20 " `"`d'"' "\cell" ///
                  "\pard\intbl\ql\sb40\sa40\fs20 " `"`s'"' "\cell" ///
                  "\pard\intbl\ql\sb40\sa40\fs20 " `"`r'"' "\cell\row" _n
end

*--------------------------------------------------------------
* Document start (landscape Letter; for A4 use \paperw16838\paperh11906)
*--------------------------------------------------------------
capture file close fh
file open fh using "outputs\TableA1_variable_definitions.rtf", write replace text
file write fh "{\rtf1\ansi\deff0{\fonttbl{\f0\froman Times New Roman;}}" _n
file write fh "\landscape\paperw15840\paperh12240\margl1440\margr1440\margt1440\margb1440\f0\fs24" _n
file write fh "{\pard\ql\sa120\b Table A1. Variable definitions, sources and roles\b0\par}" _n

*--------------------------------------------------------------
* Rows
*--------------------------------------------------------------
addrow "\b Variable\b0" "\b Symbol\b0" "\b Definition\b0" "\b Source\b0" "\b Role\b0" head

* Outcomes
addrow "Labor force participation rate" "lfp_rate" ///
    "Labor force as a share of the population aged 15 and over (%), modeled ILO estimate (SL.TLF.CACT.ZS)." ///
    "`wdi'" "Outcome (main)"
addrow "LFP rate, basic education" "lfp_basic" ///
    "Labor force with basic education as a share of the working-age population with basic education (%) (SL.TLF.BASC.ZS)." ///
    "`wdi'" "Outcome (secondary)"
addrow "LFP rate, intermediate education" "lfp_inter" ///
    "Labor force with intermediate education as a share of the working-age population with intermediate education (%) (SL.TLF.INTM.ZS)." ///
    "`wdi'" "Outcome (secondary)"
addrow "LFP rate, advanced education" "lfp_advanced" ///
    "Labor force with advanced education as a share of the working-age population with advanced education (%) (SL.TLF.ADVN.ZS)." ///
    "`wdi'" "Outcome (secondary)"
addrow "TFP at constant national prices (2017=1)" "rtfpna" ///
    "Total factor productivity at constant national prices, index with 2017 = 1 (rtfpna)." ///
    "`pwt'" "Outcome (secondary)"

* Treatment
addrow "Automation exposure" "auto_log" ///
    "Country routine-task intensity (RTI) multiplied by the log relative price of investment: rti_i x (ln pl_i - ln pl_c). The routine component rti_i is fixed at the reference year 2012: it is the average of ISCO-08 2-digit occupation RTI scores, weighted by each country's 2012 employment shares. Occupation RTI = ln(routine) - ln(abstract) - ln(manual) task score. rti_i is positive for all countries, so higher values mean higher routine intensity combined with a higher relative price of investment." ///
    "RTI scores: Autor and Dorn (2013). Employment by occupation: ILOSTAT (accessed [access date]). Price levels: `pwt'." "Treatment"

* Moderator
addrow "High income (dummy)" "highincome" ///
    "1 if the World Bank classifies the country as high income, 0 otherwise (current classification)." ///
    "World Bank country classification" "Moderator"
addrow "Automation exposure x high income" "d_AutoHigh" ///
    "Interaction of automation exposure with the high-income dummy." ///
    "Own calculation" "Moderator"

* Controls
addrow "Log price level of capital (investment)" "ln_pl_i" ///
    "Log of the price level of capital formation (PPP / exchange rate, USA 2017 = 1) (pl_i)." ///
    "`pwt'" "Control"
addrow "Log price level of consumption" "ln_pl_c" ///
    "Log of the price level of household consumption (PPP / exchange rate, USA 2017 = 1) (pl_c)." ///
    "`pwt'" "Control"
addrow "Unemployment rate (t-1)" "l_unemp_rate" ///
    "Unemployment as a share of the labor force (%), modeled ILO estimate, lagged one year (SL.UEM.TOTL.ZS)." ///
    "`wdi'" "Control"
addrow "Relative service employment" "rel_service_emp" ///
    "Employment in services divided by employment in industry, both as a share of total employment (SL.SRV.EMPL.ZS / SL.IND.EMPL.ZS)." ///
    "`wdi'" "Control"
addrow "Government effectiveness" "government_effectiveness" ///
    "Perceptions of the quality of public services, the civil service and policy implementation; estimate from about -2.5 to 2.5 (GOV_WGI_GE.EST)." ///
    "World Bank, Worldwide Governance Indicators" "Control"
addrow "Dependency ratio" "dependency_ratio" ///
    "Population aged under 15 and over 64 as a share of the population aged 15-64 (%) (SP.POP.DPND)." ///
    "`wdi'" "Control"
addrow "Mean years of schooling" "mys" ///
    "Average years of education received by people aged 25 and over." ///
    "UNDP, Human Development Report 2025" "Control"
addrow "Urbanization" "urban" ///
    "Urban population as a share of the total population (%) (SP.URB.TOTL.IN.ZS)." ///
    "`wdi'" "Control"
addrow "Log trade (t-1)" "l_ln_trade" ///
    "Log of trade (exports plus imports) as a share of GDP (%), lagged one year (NE.TRD.GNFS.ZS). Missing values are filled with (exports + imports of goods and services) / GDP from balance-of-payments data." ///
    "`wdi'" "Control"
addrow "Fertility rate" "fertility" ///
    "Total fertility rate, births per woman (SP.DYN.TFRT.IN)." ///
    "`wdi'" "Control" last

*--------------------------------------------------------------
* Notes and document end
*--------------------------------------------------------------
file write fh "{\pard\ql\sb120\fs20 Notes: LFP = labor force participation. WDI labor force series are modeled ILO estimates. Education-level LFP rates are shares of the working-age population within each education group. Symbols are the variable names used in the estimation code. Source indicator codes are given in parentheses. All variables are measured at the country-year level. Country and year fixed effects are included in all regressions.\par}" _n
file write fh "}" _n
file close fh

di as result "Saved outputs\TableA1_variable_definitions.rtf"
