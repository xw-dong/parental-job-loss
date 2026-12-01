clear all
set more off

global ctrls_father i.a04_1 i.te_father i.a03 i.g06_job98_father ib(20).agelayoff_father i.entry_job98_father c.lg08_job98_father_adj i.province#c.age18yr ib(1).a13_1_father ib(1).a13_1_mother i.province i.g05_job98_mother
global ctrls_itt i.cohort i.province ib(1).a13_1_father ib(1).a13_1_mother i.cohort_f i.province#c.age18yr i.female i.entry_job98_father c.lg08_job98_father_adj i.g06_job98_father i.g05_job98_mother i.g05_job98_father##i.cohort
global ctrls_mother i.a04_1 i.te_mother i.a03 i.g06_job98_mother i.agelayoff_mother i.entry_job98_mother c.lg08_job98_mother_adj i.province#c.age18yr i.a13_1_father i.a13_1_mother i.province i.g05_job98_father

do "$RELEASE/00_programs.do"

************************************************************************
* Table 1: Descriptive statistics
************************************************************************

clear
cd "$WORK"

* Summary statistics: retain one record per child from the main estimation sample.
use samp_ate, clear
quietly regress univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr)
keep if e(sample)
bysort hhcode person: keep if _n==1

generate female = a03 - 1
generate age = 2013 - a04_1
generate age_father = 2013 - a04_1_father
generate age_mother = 2013 - a04_1_mother
tabulate educ_father, generate(sum_educ_father)
tabulate educ_mother, generate(sum_educ_mother)

label variable female "Female"
label variable age "Age in 2013"
label variable high "High school completion or current enrollment"
label variable univ "College completion or current enrollment"
label variable age_father "Father's age in 2013"
label variable age_mother "Mother's age in 2013"
label variable sum_educ_father1 "Father: middle school or below"
label variable sum_educ_father2 "Father: high school"
label variable sum_educ_father3 "Father: college or above"
label variable sum_educ_mother1 "Mother: middle school or below"
label variable sum_educ_mother2 "Mother: high school"
label variable sum_educ_mother3 "Mother: college or above"
label variable work_mother "Mother: working"
label variable g08_job98_father_adj "Father's starting wage (1951=100)"

file open sumtab using "$OUTPUT/tabsumstat.tex", write text replace
file write sumtab "\begin{tabular}{lcc} \midrule\midrule" _n
file write sumtab " & (1) & (2) \\" _n
file write sumtab " & Control group & Treatment group \\" _n
file write sumtab " & (Fathers not laid off) & (Fathers laid off) \\ \midrule" _n

local summary_vars female age high univ age_father age_mother sum_educ_father1 sum_educ_father2 sum_educ_father3 sum_educ_mother1 sum_educ_mother2 sum_educ_mother3 work_mother g08_job98_father_adj
foreach v of local summary_vars {
    local rowlabel : variable label `v'
    quietly summarize `v' if layoff_father==0
    local m0 : display %9.3f r(mean)
    local s0 : display %9.3f r(sd)
    quietly summarize `v' if layoff_father==1
    local m1 : display %9.3f r(mean)
    local s1 : display %9.3f r(sd)
    file write sumtab "`rowlabel' & `m0' & `m1' \\" _n
    file write sumtab " & (`s0') & (`s1') \\" _n
}

quietly summarize g08_job98_mother_adj if inlist(g05_job98_mother,3,4) & layoff_father==0
local m0 : display %9.3f r(mean)
local s0 : display %9.3f r(sd)
quietly summarize g08_job98_mother_adj if inlist(g05_job98_mother,3,4) & layoff_father==1
local m1 : display %9.3f r(mean)
local s1 : display %9.3f r(sd)
file write sumtab "Mother's starting wage (1951=100) & `m0' & `m1' \\" _n
file write sumtab " & (`s0') & (`s1') \\" _n

quietly count if layoff_father==0
local n0 = r(N)
quietly count if layoff_father==1
local n1 = r(N)
file write sumtab "Number of children & `n0' & `n1' \\ \bottomrule" _n
file write sumtab "\end{tabular}" _n
file close sumtab

clear




********************************************************
*************** Fig 2: Stylized Facts ******************
********************************************************

use samp_ate, clear

preserve
collapse (mean) univ, by(age18yr layoff_father)
twoway (scatter univ age18yr if layoff_father==1 & age18yr>=1991, connect(line) legend(label(1 "Laid-offs")) scheme(s1mono) xline(1997) xlabel(1990(4)2012) xtitle("Cohort as of year at age 18") ytitle("College completion or" "current enrollment (proportion)")) (scatter univ age18yr if layoff_father==0 & age18yr>=1991, connect(line) legend(label(2 "Non-laid-offs")))
graph export "$OUTPUT/figunivdes.pdf", replace
restore


preserve
collapse (mean) high, by(age15yr layoff_father)
twoway (scatter high age15yr if layoff_father==1 & age15yr>=1990, connect(line) legend(label(1 "Laid-offs")) scheme(s1mono) xline(1997) xlabel(1990(4)2012) xtitle("Cohort as of year at age 15") ytitle("High school completion or" "current enrollment (proportion)")) (scatter high age15yr if layoff_father==0 & age15yr>=1990, connect(line)  legend(label(2 "Non-laid-offs")))
graph export "$OUTPUT/fighighdes.pdf", replace
restore
*********************************************************************************
*************** Fig 3: Paternal layoff and educational outcomes ******************
*********************************************************************************

use samp_ate, clear


preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr) 
gen samp = e(sample)
su univ if periodreggroup>4 & samp & layoff_father==0
eststo univ
esmats_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.5) xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figunivcoef.pdf", replace
restore


preserve
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high, cluster(provyr)
su high if periodreggroup>85 & e(sample) & layoff_father==0
eststo high
esmatshigh_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.5) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/fighighcoef.pdf", replace
restore

*****************************************************************
*************** Fig 4: Paternal on school type ******************
*****************************************************************

use samp_ate, clear

preserve
reg univtype2 ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr) 
eststo univ
esmats_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in 4-year university share (conditional on college level)"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.6) xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("4-year university (conditional on college level)")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figunivtype.pdf", replace
restore

preserve
reg hightype2 ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high, cluster(provyr)
eststo high
esmatshigh_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in academic high school share (conditional on high school level)"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("Academic high school (conditional on high school level)")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/fighightype.pdf", replace
restore
**************************************************************
* Figure 5: Heterogeneous effects by father's education
**************************************************************
clear

use samp_ate, clear
g educ_father_h = cond(educ_father==1,0,1)
g group = educ_father_h
keep if sample_college
esmats_hetero
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"

gen stars = ""
replace stars = "+"   if univreg8 < 0.15
replace stars = "*"   if univreg8 < 0.10
replace stars = "**"  if univreg8 < 0.05
replace stars = "***" if univreg8 < 0.01
gen p_label = "p=" + string(univreg8, "%4.2f") + stars if univreg1 > 0
gen p_y = - 0.9
g univreg0 = univreg1 + 0.2

twoway ///
	(scatter univreg5 univreg1 if univreg1>0, ///
		scheme(s1mono) ylabel(-0.9(0.3)0.9) xline(4) yline(0) ///
		xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ///
		ytitle("College completion or" "current enrollment")) ///
	(rcap univreg6 univreg7 univreg1 if univreg1>0) ///
	(scatter univreg2 univreg0 if univreg1>0) ///
	(scatter p_y univreg1 if univreg1>0, ///
        msymbol(none) mlabel(p_label) mlabpos(12) mlabsize(small) mlabcolor(black)) ///
	(rcap univreg3 univreg4 univreg0 if univreg1>0, ///
		legend(order(1 "Highly educated fathers" 2 "95%CI" 3 "Less-educated fathers" 5 "95%CI")))
graph export "$OUTPUT/figunivheteroeducf2.pdf", replace


use samp_ate, clear
g educ_father_h = cond(educ_father==1,0,1)
g group = educ_father_h
keep if sample_high
esmatshigh_hetero
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"

gen stars = ""
replace stars = "+"   if univreg8 < 0.15
replace stars = "*"   if univreg8 < 0.10
replace stars = "**"  if univreg8 < 0.05
replace stars = "***" if univreg8 < 0.01
gen p_label = "p=" + string(univreg8, "%4.2f") + stars if univreg1 > 1
gen p_y = -0.9
g univreg0 = univreg1 + 0.2

twoway ///
	(scatter univreg5 univreg1 if univreg1>1, ///
		scheme(s1mono) ylabel(-0.9(0.3)0.9) xline(5) yline(0) ///
		xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ///
		ytitle("High school completion or" "current enrollment")) ///
	(rcap univreg6 univreg7 univreg1 if univreg1>1) ///
	(scatter univreg2 univreg0 if univreg1>1) ///
	(scatter p_y univreg1 if univreg1>1, ///
		msymbol(none) mlabel(p_label) mlabpos(12) mlabsize(small) mlabcolor(black)) ///
	(rcap univreg3 univreg4 univreg0 if univreg1>1, ///
		legend(order(1 "Highly educated fathers" 2 "95%CI" 3 "Less-educated fathers" 5 "95%CI")))
graph export "$OUTPUT/fighighheteroeducf2.pdf", replace


**************************************************************
* Table 2: Provincial layoff rate and educational attainment
**************************************************************

use samp_itt, clear

keep if agepeak<=26

gen post = cond(agepeak>18,0,1)

reg educuniv i.treated_f##c.eloss_aroundpeak##i.post $ctrls_itt, cluster(province)
reg high i.treated_f##c.eloss_aroundpeak##i.post $ctrls_itt, cluster(province)

est clear

gen agepeakgroup = agepeak
recode agepeakgroup ///
    (3/6 = 1) ///
    (7/12 = 2) ///
    (13/15 = 3) ///
    (16/18 = 4) ///
    (19/22 = 5) ///
    (23/26 = 6)

*---- lrate, educuniv, full sample
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt, cluster(province)
test 1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak 1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age1)
eststo educuniv1

*---- lrate, educuniv, no layoff father
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test 1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak 1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age1)
eststo educuniv2

*---- lrate, high, full sample
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age2)
eststo high1

*---- lrate, high, no layoff father
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age2)
eststo high2

*---- eloss, educuniv, full sample
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt, cluster(province)
test 1.treated_f#5.agepeakgroup#c.eloss_aroundpeak 1.treated_f#6.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age1)
eststo educuniv3

*---- eloss, educuniv, no layoff father
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test 1.treated_f#5.agepeakgroup#c.eloss_aroundpeak 1.treated_f#6.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age1)
eststo educuniv4

*---- eloss, high, full sample
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age2)
eststo high3

*---- eloss, high, no layoff father
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age2)
eststo high4

esttab educuniv1 educuniv2 high1 high2 educuniv3 educuniv4 high3 high4 ///
	using "$OUTPUT/tabittori.tex", replace ///
    b(3) se(3) star(+ 0.15 * 0.10 ** 0.05 *** 0.01) ///
    keep(g1 g2 g3 g4 g5 g6) ///
    order(g6 g5 g4 g3 g2 g1) ///
    coeflabels( ///
        g1 "3--6 $\times$ Treatment $\times$ SOE" ///
        g2 "7--12 $\times$ Treatment $\times$ SOE" ///
        g3 "13--15 $\times$ Treatment $\times$ SOE" ///
        g4 "16--18 $\times$ Treatment $\times$ SOE" ///
        g5 "19--22 $\times$ Treatment $\times$ SOE" ///
        g6 "23--26 $\times$ Treatment $\times$ SOE" ///
    ) ///
    stats(p_old N, fmt(3 0) ///
          labels("F-test p-value: older groups jointly zero" "Observations")) ///
    noomitted nomtitles ///
	prehead("\begin{table}[H]\centering" "\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi}" "\caption{Effects of provincial layoff rates on educational outcomes}" "\label{tab:itt}" "\begin{tabular}{l*{8}{c}}" "\hline\hline") ///
	posthead(" & \multicolumn{4}{c}{Treatment = \$Lrate\$}& \multicolumn{4}{c}{Treatment = \$E(loss)\$}\\" "\cmidrule(r){2-5} \cmidrule(r){6-9}" "& \multicolumn{2}{c}{College}& \multicolumn{2}{c}{High school}& \multicolumn{2}{c}{College}& \multicolumn{2}{c}{High school}\\" " \cmidrule(r){2-3}\cmidrule(r){4-5} \cmidrule(r){6-7}\cmidrule(r){8-9}" " & (1) & (2) & (3) & (4) & (5) & (6) & (7) & (8)\\" "& Full & Non-laid-offs & Full & Non-laid-offs& Full & Non-laid-offs & Full & Non-laid-offs\\" "\hline") ///
	postfoot("\hline" "\end{tabular}" "\caption*{\footnotesize \textit{Notes:} This table reports age-window-specific triple-differences estimates from Equation \eqref{equ:itt}. The college and high school outcomes indicate having completed or being currently enrolled at the respective education level. The treatment variable is either the provincial SOE layoff-intensity rate, \$Lrate\$, or the expected monetary loss from SOE layoffs, \$E(loss)\$, both measured in percentage points. \`\`Full'' columns use the full sample of SOE-unit and government-sector households, while \`\`Non-laid-offs'' columns use only children whose fathers were not laid off during the reform period. Each coefficient is the interaction between the indicated age-at-peak window, the treatment variable, and SOE-household status. \`\`Older groups'' refer to children who had already passed the relevant schooling transition before their province reached peak layoff intensity, used as placebo pre-exposure checks. The F-test reports the p-value for the joint test that the older-group coefficients are equal to zero. Standard errors, clustered at the province level, are reported in parentheses. \sym{+} \$p<0.15\$, \sym{*} \$p<0.10\$, \sym{**} \$p<0.05\$, \sym{***} \$p<0.01\$.}" "\end{table}")

************************************************************************
* Table A1: Propensity-score-matching balance test
************************************************************************


* Use the same seed, covariates, and four-neighbor match as Figure A3.
use samp_ate, clear
quietly regress univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr)
keep if e(sample)
set seed 1000
generate ranorder = runiform()
sort ranorder
replace job98soe_mother = 77 if missing(job98soe_mother)
psmatch2 layoff_father i.a03 i.g06_job98_father i.a04_1_father i.tenure_job98_father c.lg08_job98_father_adj i.a13_1_father i.a13_1_mother i.province#c.age18yr i.a04_1 i.te_father i.g05_job98_mother, out(univ) neighbor(4)

generate female = a03 - 1
generate age = 2013 - a04_1
generate age_father = 2013 - a04_1_father
generate age_mother = 2013 - a04_1_mother
tabulate educ_father, generate(psm_educ_father)
tabulate educ_mother, generate(psm_educ_mother)

label variable female "Female"
label variable age "Age in 2013"
label variable high "High school completion or current enrollment"
label variable univ "College completion or current enrollment"
label variable age_father "Father's age in 2013"
label variable age_mother "Mother's age in 2013"
label variable psm_educ_father1 "Father: middle school or below"
label variable psm_educ_father2 "Father: high school"
label variable psm_educ_father3 "Father: university or above"
label variable psm_educ_mother1 "Mother: middle school or below"
label variable psm_educ_mother2 "Mother: high school"
label variable psm_educ_mother3 "Mother: university or above"
label variable g08_job98_father_adj "Father's starting wage (1951=100)"

generate double match_weight = _weight
replace match_weight = _support if _treated==1

file open psmtab using "$OUTPUT/tabpsmbalance.tex", write text replace
file write psmtab "\begin{table}[htbp]" _n "\centering" _n
file write psmtab "\caption{Propensity score matching balance test}" _n
file write psmtab "\begin{tabular}{lccccc}" _n "\midrule\midrule" _n
file write psmtab " & \multicolumn{2}{c}{Mean} & & \multicolumn{2}{c}{t-test} \\" _n
file write psmtab "\cmidrule{2-3}\cmidrule{5-6} Variable & Treatment & Control & & \%bias & p-value \\" _n "\midrule" _n

local balance_vars female age high univ age_father age_mother psm_educ_father1 psm_educ_father2 psm_educ_father3 psm_educ_mother1 psm_educ_mother2 psm_educ_mother3 g08_job98_father_adj
foreach v of local balance_vars {
    local rowlabel : variable label `v'
    quietly summarize `v' if _treated==1
    scalar v1u = r(Var)
    quietly summarize `v' if _treated==0
    scalar v0u = r(Var)
    quietly summarize `v' [iw=match_weight] if _treated==1 & _support==1
    scalar m1m = r(mean)
    quietly summarize `v' [iw=match_weight] if _treated==0 & _support==1
    scalar m0m = r(mean)
    scalar biasm = 100*(m1m-m0m)/sqrt((v1u+v0u)/2)
    quietly regress `v' _treated [iw=match_weight] if _support==1
    scalar pvalue = 2*ttail(e(df_r),abs(_b[_treated]/_se[_treated]))
    local mt : display %9.3f m1m
    local mc : display %9.3f m0m
    local bb : display %9.1f biasm
    local pp : display %9.2f pvalue
    file write psmtab "`rowlabel' & `mt' & `mc' & & `bb' & `pp' \\" _n
}

quietly count if _weight<. & _treated==1
local obs_t = r(N)
quietly count if _weight<. & _treated==0
local obs_c = r(N)
egen indid = group(hhcode person)
bysort _treated indid (_weight): generate byte child_tag = (_n==1 & _weight<.)
quietly count if child_tag & _treated==1
local child_t = r(N)
quietly count if child_tag & _treated==0
local child_c = r(N)

file write psmtab "\midrule" _n
file write psmtab "Number of children & `child_t' & `child_c' & & & \\" _n
file write psmtab "Number of observations & `obs_t' & `obs_c' & & & \\" _n
file write psmtab "\bottomrule" _n "\end{tabular}" _n
file write psmtab "\label{tab:psmbalance}" _n
file write psmtab "\caption*{\footnotesize \textit{Notes:} This table presents characteristics and outcomes for the laid-off group and a comparable non-laid-off group constructed using four-nearest-neighbor matching on predetermined covariates. The college and high school outcomes indicate having completed or being currently enrolled at the respective education level. Twelve treated observations are excluded because comparable controls are unavailable.}" _n
file write psmtab "\end{table}" _n
file close psmtab

************************************************************************
* Table A2: Provincial layoff rate, alternative age windows
************************************************************************

use samp_itt, clear

keep if agepeak<=26

gen post = cond(agepeak>18,0,1)

reg educuniv i.treated_f##c.eloss_aroundpeak##i.post $ctrls_itt, cluster(province)
reg high     i.treated_f##c.eloss_aroundpeak##i.post $ctrls_itt, cluster(province)

est clear

gen agepeakgroup = agepeak
recode agepeakgroup ///
    (3/6 = 1) ///
    (7/12 = 2) ///
    (13/15 = 3) ///
    (16/18 = 4) ///
    (19/20 = 5) ///
    (21/22 = 6) ///
    (23/24 = 7) ///
    (25/26 = 8)


*---- lrate, educuniv, full sample
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt, cluster(province)
test ///
	1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
	1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#8.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age1)
eststo educuniv1

*---- lrate, educuniv, no layoff father
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
	1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
	1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#8.agepeakgroup#c.lrate_soe_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age1)
eststo educuniv2

*---- lrate, high, full sample
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.lrate_soe_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.lrate_soe_aroundpeak 
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age2)
eststo high1

*---- lrate, high, no layoff father
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.lrate_soe_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.lrate_soe_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.lrate_soe_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.lrate_soe_aroundpeak 
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(lrate_age2)
eststo high2

*---- eloss, educuniv, full sample
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt, cluster(province)
test ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.eloss_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age1)
eststo educuniv3

*---- eloss, educuniv, no layoff father
reg educuniv (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.eloss_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.eloss_aroundpeak
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age1)
eststo educuniv4

*---- eloss, high, full sample
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.eloss_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.eloss_aroundpeak 
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age2)
eststo high3

*---- eloss, high, no layoff father
reg high (i.agepeakgroup i.treated_f#i.agepeakgroup)##c.eloss_aroundpeak $ctrls_itt if layoff_father==0, cluster(province)
test ///
	1.treated_f#4.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#5.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#6.agepeakgroup#c.eloss_aroundpeak ///
    1.treated_f#7.agepeakgroup#c.eloss_aroundpeak ///
	1.treated_f#8.agepeakgroup#c.eloss_aroundpeak 
estadd scalar F_old = r(F)
estadd scalar p_old = r(p)
rename_coefs_for_table, type(eloss_age2)
eststo high4


esttab educuniv1 educuniv2 high1 high2 educuniv3 educuniv4 high3 high4 ///
	using "$OUTPUT/tabittage.tex", ///
    replace b(3) se(3) star(+ 0.15 * 0.10 ** 0.05 *** 0.01) ///
    keep(g1 g2 g3 g4 g5 g6 g7 g8) ///
    order(g8 g7 g6 g5 g4 g3 g2 g1) ///
    coeflabels( ///
        g1 "3--6 $\times$ Treatment $\times$ SOE" ///
        g2 "7--12 $\times$ Treatment $\times$ SOE" ///
        g3 "13--15 $\times$ Treatment $\times$ SOE" ///
        g4 "16--18 $\times$ Treatment $\times$ SOE" ///
        g5 "19--20 $\times$ Treatment $\times$ SOE" ///
        g6 "21--22 $\times$ Treatment $\times$ SOE" ///
        g7 "23--24 $\times$ Treatment $\times$ SOE" ///
        g8 "25--26 $\times$ Treatment $\times$ SOE" ///
    ) ///
    stats(p_old N, fmt(3 0) ///
          labels("F-test p-value: older groups jointly zero" "Observations")) ///
    noomitted nomtitles ///
	prehead("\begin{table}[H]\centering" "\def\sym#1{\ifmmode^{#1}\else\(^{#1}\)\fi}" "\caption{Effects of provincial layoff rates on educational outcomes, alternative age windows}" "\label{tab:ittage}" "\begin{tabular}{l*{8}{c}}" "\hline\hline") ///
	posthead(" & \multicolumn{4}{c}{Treatment = \$Lrate\$}& \multicolumn{4}{c}{Treatment = \$E(loss)\$}\\" "\cmidrule(r){2-5} \cmidrule(r){6-9}" "& \multicolumn{2}{c}{College}& \multicolumn{2}{c}{High school}& \multicolumn{2}{c}{College}& \multicolumn{2}{c}{High school}\\" " \cmidrule(r){2-3}\cmidrule(r){4-5} \cmidrule(r){6-7}\cmidrule(r){8-9}" " & (1) & (2) & (3) & (4) & (5) & (6) & (7) & (8)\\" "& Full & Non-laid-offs & Full & Non-laid-offs& Full & Non-laid-offs & Full & Non-laid-offs\\" "\hline") ///
	postfoot("\hline" "\end{tabular}" "\caption*{\footnotesize \textit{Notes:} This table reports age-window-specific triple-differences estimates from Equation \eqref{equ:itt}. The college and high school outcomes indicate having completed or being currently enrolled at the respective education level. The treatment variable is either the provincial SOE layoff-intensity rate, \$Lrate\$, or the expected monetary loss from SOE layoffs, \$E(loss)\$, both measured in percentage points. \`\`Full'' columns use the full sample of SOE-unit and government-sector households, while \`\`Non-laid-offs'' columns use only children whose fathers were not laid off during the reform period. Each coefficient is the interaction between the indicated age-at-peak window, the treatment variable, and SOE-household status. \`\`Older groups'' refer to children who had already passed the relevant schooling transition before their province reached peak layoff intensity, used as placebo pre-exposure checks. The F-test reports the p-value for the joint test that the older-group coefficients are equal to zero. Standard errors, clustered at the province level, are reported in parentheses. \sym{+} \$p<0.15\$, \sym{*} \$p<0.10\$, \sym{**} \$p<0.05\$, \sym{***} \$p<0.01\$.}" "\end{table}")
	
	
************************************************************************	
* Figure A1: Maternal layoff and educational attainment
************************************************************************
clear

use samp_ate_mother, clear
preserve
qui reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_mother $ctrls_mother if sample_college, cluster(provyr) 
keep if e(sample)
bysort hhcode person: g n=_n
keep if n==1
su g08_job98_mother_adj if layoff_mother==0
su g08_job98_mother_adj if layoff_mother==1
restore
preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_mother $ctrls_mother if sample_college, cluster(provyr) 
eststo univ
esmats_mother
clear
svmat univreg
label variable univreg1 "Age at potential maternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.5) xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figunivcoef_m.pdf", replace
restore

use samp_ate_mother, clear
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_mother $ctrls_mother if sample_high, cluster(provyr)
eststo high
esmatshigh_mother
clear
svmat univreg
label variable univreg1 "Age at potential maternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.5) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/fighighcoef_m.pdf", replace

************************************************************************
* Figure A2: Heterogeneous effects by child's gender
************************************************************************


use samp_ate, clear
g group = a03 - 1
keep if sample_college
esmats_hetero
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"

gen stars = ""
replace stars = "+"   if univreg8 < 0.15
replace stars = "*"   if univreg8 < 0.10
replace stars = "**"  if univreg8 < 0.05
replace stars = "***" if univreg8 < 0.01
gen p_label = "p=" + string(univreg8, "%4.2f") + stars if univreg1 > 0
gen p_y = -0.60
g univreg0 = univreg1 + 0.2

twoway ///
	(scatter univreg5 univreg1 if univreg1>0, ///
		scheme(s1mono) ylabel(-0.6(0.2)0.6) xline(4) yline(0) ///
		xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ///
		ytitle("College completion or" "current enrollment")) ///
	(rcap univreg6 univreg7 univreg1 if univreg1>0) ///
	(scatter univreg2 univreg0 if univreg1>0) ///
	(scatter p_y univreg1 if univreg1>0, ///
		msymbol(none) mlabel(p_label) mlabpos(12) mlabsize(small) mlabcolor(black)) ///
	(rcap univreg3 univreg4 univreg0 if univreg1>0, ///
		legend(order(1 "Girls" 2 "95%CI" 3 "Boys" 5 "95%CI")))
graph export "$OUTPUT/figunivheterosex2.pdf", replace


use samp_ate, clear
g group = a03 - 1
keep if sample_high
esmatshigh_hetero
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"

gen stars = ""
replace stars = "+"   if univreg8 < 0.15
replace stars = "*"   if univreg8 < 0.10
replace stars = "**"  if univreg8 < 0.05
replace stars = "***" if univreg8 < 0.01
gen p_label = "p=" + string(univreg8, "%4.2f") + stars if univreg1 > 1
gen p_y = -0.50
g univreg0 = univreg1 + 0.2

twoway ///
	(scatter univreg5 univreg1 if univreg1>1, ///
		scheme(s1mono) ylabel(-0.6(0.2)0.6) xline(5) yline(0) ///
		xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ///
		ytitle("High school completion or" "current enrollment")) ///
	(rcap univreg6 univreg7 univreg1 if univreg1>1) ///
	(scatter univreg2 univreg0 if univreg1>1) ///
	(scatter p_y univreg1 if univreg1>1, ///
		msymbol(none) mlabel(p_label) mlabpos(12) mlabsize(small) mlabcolor(black)) ///
	(rcap univreg3 univreg4 univreg0 if univreg1>1, ///
		legend(order(1 "Girls"  2 "95%CI" 3 "Boys" 5 "95%CI")))
graph export "$OUTPUT/fighighheterosex2.pdf", replace


**********************************************************
*************** Fig A3: Propensity-score matching ********
**********************************************************


use samp_ate, clear

qui reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr) 
keep if e(sample)

set seed 1000
gen ranorder=runiform()
sort ranorder
replace job98soe_mother = 77 if job98soe_mother==.
psmatch2 layoff_father i.a03 i.g06_job98_father i.a04_1_father i.tenure_job98_father c.lg08_job98_father_adj i.a13_1_father i.a13_1_mother i.province#c.age18yr i.a04_1 i.te_father i.g05_job98_mother, out(univ) neighbor(4) 


g female = a03 - 1
label variable female "Female"
label variable univ "College completion or current enrollment"
label variable high "High school completion or current enrollment"
g age = 2013 - a04_1
label variable age "Age in 2013"
g age_father = 2013 - a04_1_father
label variable age_father "Father's age in 2013"
g age_mother = 2013 - a04_1_mother
label variable age_mother "Mother's age in 2013"
tab educ_father, generate(educ_father)
tab educ_mother, generate(educ_mother)

egen indid = group(hhcode person)
count if  _weight!=.& _treated==0
codebook indid if  _weight!=.& _treated==0
codebook indid if  _weight!=.& _treated==1

g match_freq=_weight
replace match_freq = match_freq*4 if layoff_father==0

preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college [fweight=match_freq], cluster(provyr)
esmats_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.3) xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figpsmuniv.pdf", replace
restore

preserve
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high [fweight=match_freq], cluster(provyr)

esmatshigh_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/figpsmhigh.pdf", replace
restore
***********************************************************
****************** Fig A4: Anticipation *******************
***********************************************************


use educ, clear

keep if layoff_father!=.
drop if g05_job98_father==1
replace te_father = 1998 if layoff_father==0
g period = age18yr - 1998
drop if age18yr < 1978
drop if age18yr >= 2013

keep if period>=-10
recode period (-10/-9 = 0) (-8/-7 = 1) (-6/-5 = 2) (-4/-3 = 3) (-2/-1 = 4) ///
    (0/2 = 85) (3/5 = 86) (6/11 = 87) (12/15 = 88), gen(periodreggroup)
gen age_at_event = 18 - period
gen sample_college = inrange(age_at_event, 3, 26)
gen sample_high = inrange(age_at_event, 3, 24)

replace a15_5 = . if a15_5<0

g province = g03_job98_father
replace province = floor(coun/10000) if province==.

replace a04_1_father = . if a04_1_father > a04_1
g agelayoff_father = te_father - a04_1_father
drop if agelayoff_father>=60

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)

g tenure_job98_father = te_father - entry_job98_father
drop if tenure_job98_father<0

egen provyr = group(province te_father)

preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr) 
eststo univ
esmats_father
clear
svmat univreg
label variable univreg1 "Age in 1998"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.3) xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figunivcoefanti98.pdf", replace
restore


preserve
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high, cluster(provyr) 
eststo high
esmatshigh_father
clear
svmat univreg
label variable univreg1 "Age in 1998"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/fighighcoefanti98.pdf", replace
restore
*************************************************************
****************** Fig A5: Removing marginal ages ***********
*************************************************************



use samp_ate, clear

preserve
drop if period==-1 | period == 0 | period == -2
reg univ ib(3).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college, cluster(provyr) 
eststo univ
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 1/3 5/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
clear
svmat univreg
drop if univreg1==4
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.3) xlabel(1 "25~26" 2 "23~24" 3 "21~22"  5 "16~17" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/figunivlag.pdf", replace
restore


preserve
drop if period==1 | period==2 | period==3
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high, cluster(provyr)
eststo high
esmatshigh_father
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(2 "23~24" 3 "21~22" 4 "19~20" 5 "18" 6 "13~14" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/fighighlag.pdf", replace
restore


************************************************************************
* Figure A6: Alternative window choices, specification 1
************************************************************************
clear

use educ, clear

keep if layoff_father!=.
drop if g05_job98_father==1
expand 7 if layoff_father==0
bysort hhcode person: g temp = _n
replace te_father = temp + 1997 if layoff_father==0
drop temp
g period = age18yr - te_father
drop if age18yr < 1978
drop if age18yr >= 2013

keep if period>=-10
recode period (-10/-8 = 2) (-7/-5 = 3) (-4/-1 = 4) ///
    (0/2 = 85) (3/5 = 86) (6/11 = 87) (12/15 = 88), gen(periodreggroup)
gen age_at_event = 18 - period
gen sample_college_window1 = inrange(age_at_event, 3, 28)
gen sample_high_window1 = inrange(age_at_event, 3, 25)

replace a15_5 = . if a15_5<0

g province = g03_job98_father
replace province = floor(coun/10000) if province==.

replace a04_1_father = . if a04_1_father > a04_1
g agelayoff_father = te_father - a04_1_father
drop if agelayoff_father>=60

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)

g tenure_job98_father = te_father - entry_job98_father
drop if tenure_job98_father<0

egen provyr = group(province te_father)


preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college_window1, cluster(provyr) 
eststo univ
esmats_window1
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>1, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.5(0.1)0.3) xlabel(2 "26~28" 3 "23~25" 4 "19~22" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>1)
graph export "$OUTPUT/figunivperiodwindow.pdf", replace
restore

preserve
reg high ib(85).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high_window1, cluster(provyr) 
eststo high
esmatshigh_window1
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>2, scheme(s1mono) connect(direct) legend(off) xline(5) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(3 "23~25" 4 "19~22" 5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>2)
graph export "$OUTPUT/fighighperiodwindow.pdf", replace
restore


************************************************************************
* Figure A6: Alternative window choices, specification 2
************************************************************************
clear
*********** College ************

use educ, clear

keep if layoff_father!=.
drop if g05_job98_father==1
expand 7 if layoff_father==0
bysort hhcode person: g temp = _n
replace te_father = temp + 1997 if layoff_father==0
drop temp
g period = age18yr - te_father
drop if period==0 | period==-1|period==-2
gen ageplayoff = 18 - period
drop if age18yr < 1978
drop if age18yr >= 2013

keep if period>=-7
recode period (-7 = 0) (-6 = 1) (-5 = 2) (-4 = 3) (-3 = 4) ///
    (1 = 85) (2/3 = 86) (4/5 = 87) (6/7 = 88) (8/9 = 89) ///
    (10/11 = 90) (12/13 = 91) (14/15 = 92), gen(periodreggroup)
gen sample_college_window2 = inrange(ageplayoff, 3, 24)

replace a15_5 = . if a15_5<0

g province = g03_job98_father
replace province = floor(coun/10000) if province==.

replace a04_1_father = . if a04_1_father > a04_1
g agelayoff_father = te_father - a04_1_father
drop if agelayoff_father>=60

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)

g tenure_job98_father = te_father - entry_job98_father
drop if tenure_job98_father<0

egen provyr = group(province te_father)
tab periodreggroup ageplayoff

preserve
reg univ ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_college_window2, cluster(provyr) 
eststo univ
esmats_window2
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in college completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0 & univreg1<=12, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0) ylabel(-0.8(0.1)0.3) xlabel(1 "24" 2 "23" 3 "22" 4 "21" 5 "17" 6 "15~16" 7 "13~14" 8 "11~12"  9 "9~10" 10 "7~8" 11 "5~6" 12 "3~4") ytitle("College completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0 & univreg1<=12)
graph export "$OUTPUT/figunivperiodwindow2.pdf", replace
restore

************ High ***********
use educ, clear

keep if layoff_father!=.
drop if g05_job98_father==1
expand 7 if layoff_father==0
bysort hhcode person: g temp = _n
replace te_father = temp + 1997 if layoff_father==0
drop temp

drop if age18yr < 1978
drop if age18yr >= 2013

gen period = age15yr - te_father
drop if period==0 | period==-1|period==-2
gen ageplayoff = 15 - period
keep if period>=-7
recode period (-7 = 0) (-6 = 1) (-5 = 2) (-4 = 3) (-3 = 4) ///
    (1/2 = 85) (3/4 = 86) (5/6 = 87) (7/8 = 88) (9/10 = 89) ///
    (11/12 = 90) (13/14 = 91), gen(periodreggroup)
gen sample_high_window2 = inrange(ageplayoff, 3, 21)

replace a15_5 = . if a15_5<0

g province = g03_job98_father
replace province = floor(coun/10000) if province==.

replace a04_1_father = . if a04_1_father > a04_1
g agelayoff_father = te_father - a04_1_father
drop if agelayoff_father>=60

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)

g tenure_job98_father = te_father - entry_job98_father
drop if tenure_job98_father<0

egen provyr = group(province te_father)
tab periodreggroup ageplayoff

preserve
reg high ib(4).periodreggroup i.periodreggroup#i.layoff_father $ctrls_father if sample_high_window2, cluster(provyr)
eststo high
esmatshigh_window2
clear
svmat univreg
label variable univreg1 "Age at potential paternal layoff"
label variable univreg2 "Change in high school completion or current enrollment"
twoway (scatter univreg2 univreg1 if univreg1>0, scheme(s1mono) connect(direct) legend(off) xline(4) yline(0)  ylabel(-0.5(0.1)0.3) xlabel(1 "21" 2 "20" 3 "19" 4 "18" 5 "13~14" 6 "11~12"  7 "9~10" 8 "7~8" 9 "5~6" 10 "3-4") ytitle("High school completion or" "current enrollment")) (rcap univreg3 univreg4 univreg1 if univreg1>0)
graph export "$OUTPUT/fighighperiodwindow2.pdf", replace
restore
