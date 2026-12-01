use "$RAW/lrate_prov_yr.dta", clear
sort province year
by province: keep if _n == 1
isid province
save "$WORK/lrate_prov.dta", replace

cd "$WORK"
use "$RAW/CHIP2013_urban_person", clear
keep if a02==1
save CHIP2013_urban_head, replace

use "$RAW/CHIP2013_urban_household_g_workExperience", clear

merge 1:1 hhcode using CHIP2013_urban_head, keepus(a03)
drop if _merge==2
drop _merge
rename a03 headmale
replace headmale=0 if headmale==2

forvalues i = 1/6{
	replace g01_`i' = g01_`i'*100 if g01_`i'>1900 & g01_`i'<2100
	replace g01_`i' = . if g01_`i' < 0
	replace g02_`i' = 201300 if g01_`i'!=. & (g02_`i'<0 | g02_`i'==.)
}
replace g02_1 = . if g02_1>g01_2
replace g02_2 = . if g02_2>g01_3
replace g02_4 = . if g02_4>g01_5
replace g02_5 = . if g02_5>g01_6 


expand 2
bysort hhcode: g head=_n
replace head = 2 - head 
forvalues i = 1/9{
	g g0`i'_first = .
	replace g0`i'_first = g0`i'_1 if head==1
	replace g0`i'_first = g0`i'_4 if head==0
	g g0`i'_second = .
	replace g0`i'_second = g0`i'_2 if head==1
	replace g0`i'_second = g0`i'_5 if head==0
	g g0`i'_last = .
	replace g0`i'_last = g0`i'_3 if head==1
	replace g0`i'_last = g0`i'_6 if head==0
}


g father = cond((head==1 & headmale==1) | (head==0 & headmale==0),1,0)

keep if g01_first<199800

g job98no = .
replace job98no = 1 if g01_first<199800 & g02_first>199800 & g02_first!=.
replace job98no = 2 if g01_second<199800 & g02_second>199800 & g02_second!=.
replace job98no = 3 if g01_last<199800 & g02_last>199800 & g02_last!=.
label define jobno 1 "first" 2 "second" 3 "last"
label values job98no jobno

keep if job98no!=.

forvalues i = 1/9{
	g g0`i'_job98 = .
	replace g0`i'_job98 = g0`i'_first if job98no==1
	replace g0`i'_job98 = g0`i'_second if job98no==2
	replace g0`i'_job98 = g0`i'_last if job98no==3
}

g job98soe = .
replace job98soe = cond(g05_job98==3|g05_job98==4, 1, 0)
replace job98soe = . if g05_job98==.

g layoff = .
replace layoff = cond(g02_job98<=200412, 1, 0) if job98soe==1
g job9804gov = 0
replace job9804gov = 1 if (g05_job98==1) & (g02_job98>200412 & !missing(g02_job98)) 
replace layoff = 0 if job9804gov==1

replace g08_job98 = . if g08_job98<0

g lg08_job98=log(g08_job98)
g entry_job98=floor(g01_job98/100)
g quit_job98=floor(g02_job98/100)
g entry_second=floor(g01_second/100)
save workexper, replace

use workexper, clear
keep if father==1
rename job98no-entry_second =_father
save workexperfather, replace
use workexper, clear
keep if father==0
rename job98no-entry_second =_mother
save workexpermother, replace


cd "$WORK"

use workexperfather, clear
merge 1:1 hhcode using workexpermother, nogen
merge 1:1 hhcode using "$RAW/CHIP2013_urban_household_hij_parents_siblings_children"
drop j0*_7 j0*_8
keep if _merge==3
reshape long j01 j02 j03 j04 j05 j06 j07, i(hhcode) string
drop if j03==. | j03<0
drop if j02<0
drop _merge

rename _j person
destring person, ignore("_") replace
replace person = person + 100 // to avoid being mixed with main inhome individuals
rename j01 a03 // sex
rename j02 a04_1 // birthy
rename j03 a13_1 // educ
rename j05 c03_2 // unit
keep hhcode person a* *father c03_2 *mother

g apart=1

save apart, replace


cd "$WORK"

use "$RAW/CHIP2013_urban_person", clear
keep if a02==1 | a02==2
keep if a03==1
rename person-e03_4 =_father
bysort hhcode: g N=_N
drop if N>1
drop N
save person_father, replace
use "$RAW/CHIP2013_urban_person.dta", clear
keep if a02==1 | a02==2
keep if a03==2
rename person-e03_4 =_mother
bysort hhcode: g N=_N
drop if N>1
drop N
save person_mother, replace

use "$RAW/CHIP2013_urban_person", clear
merge m:1 hhcode using workexperfather, keepus(*father) nogen
merge m:1 hhcode using workexpermother, keepus(*mother) nogen
append using apart
merge m:1 hhcode using person_father, keepus(*father) nogen
merge m:1 hhcode using person_mother, keepus(*mother) nogen

keep if a02==3 | apart==1 // head's children or children living apart
drop if layoff_father==. & layoff_mother==.
drop if a04_1<1978 - 17
drop if a13_1==.
g univ = 0
replace univ = 1 if a13_1>6
g high = 0
replace high = 1 if a13_1>3


g univtype2 = .
replace univtype2 = 1 if a13_1==8 | a13_1==9
replace univtype2 = 0 if a13_1==7

g hightype2 = .
replace hightype2 = 1 if a13_1==4 | univ==1
replace hightype2 = 0 if a13_1==5 | a13_1==6

g te_father = floor(g02_job98_father/100)
g te_mother = floor(g02_job98_mother/100)

g age18yr = a04_1 + 18
g age15yr = a04_1 + 15

recode a13_1_father (1 2 3= 1) (4 5 6 = 2) (7 8 9 = 3), generate(educ_father)
recode a13_1_mother (1 2 3= 1) (4 5 6 = 2) (7 8 9 = 3), generate(educ_mother)

save educ, replace

cd "$WORK"

use educ, clear

keep if layoff_father!=.

drop if g05_job98_father==1


expand 7 if layoff_father==0
bysort hhcode person: g temp = _n
replace te_father = temp + 1997 if layoff_father==0
drop temp
g period = age18yr - te_father
drop if age18yr >= 2013

keep if period>=-10
recode period (-10/-9 = 0) (-8/-7 = 1) (-6/-5 = 2) (-4/-3 = 3) (-2/-1 = 4) ///
    (0/2 = 85) (3/5 = 86) (6/11 = 87) (12/15 = 88), gen(periodreggroup)
gen age_at_event = 18 - period
gen sample_college = inrange(age_at_event, 3, 26)
gen sample_high = inrange(age_at_event, 3, 24)

replace a15_5 = . if a15_5<0

g province = g03_job98_father
replace province = floor(coun/10000)  if province==.

replace a04_1_father = . if a04_1_father > a04_1
g agelayoff_father = te_father - a04_1_father
drop if agelayoff_father>=60

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)
drop cpi1951

merge m:1 entry_job98_mother using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_mother_adj = g08_job98_mother*100/cpi1951
g lg08_job98_mother_adj = log(g08_job98_mother_adj)
drop cpi1951

replace g05_job98_mother = 88 if g05_job98_mother==.

replace g06_job98_mother = 88 if g06_job98_mother==.

gen work_mother = cond(g05_job98_mother==88,0,1)

g tenure_job98_father = te_father - entry_job98_father
drop if tenure_job98_father<0

egen provyr = group(province te_father)

replace lg08_job98_mother_adj=0 if lg08_job98_mother_adj==.

save samp_ate, replace

cd "$WORK"

use educ, clear

replace job98soe_father=. if layoff_father==.
replace job98soe_mother=. if layoff_mother==.
keep if job98soe_father!=. 

g province = g03_job98_father
replace province = floor(coun/10000) if province==.

drop if age18yr < 1978
drop if age18yr >= 2013

merge m:1 province using "$WORK/lrate_prov.dta"
drop if _merge!=3
drop _merge

replace a15_5 = . if a15_5<0 

g treated_f = job98soe_father
rename a04_1 cohort
g female = a03 - 1
rename educ_father educ_f
rename educ_mother educ_m
rename a04_1_father cohort_f
rename a08_1 siblings

rename univ educuniv

keep if cohort_f>1944

g agepeak = peakyear - cohort

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)

merge m:1 entry_job98_mother using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge


g g08_job98_mother_adj = g08_job98_mother*100/cpi1951
g lg08_job98_mother_adj = log(g08_job98_mother_adj)
drop cpi1951

replace g05_job98_mother = 88 if g05_job98_mother==.

gen work_mother = cond(g05_job98_mother==88,0,1)

replace g06_job98_mother = 88 if g06_job98_mother==.

save samp_itt, replace

cd "$WORK"

use educ, clear

keep if layoff_mother!=.
expand 7 if layoff_mother==0
bysort hhcode person: g temp = _n
replace te_mother = temp + 1997 if layoff_mother==0
drop temp
g period = age18yr - te_mother
drop if age18yr < 1978
drop if age18yr >= 2013

keep if period>=-10
recode period (-10/-9 = 0) (-8/-7 = 1) (-6/-5 = 2) (-4/-3 = 3) (-2/-1 = 4) ///
    (0/2 = 85) (3/5 = 86) (6/11 = 87) (12/15 = 88), gen(periodreggroup)
gen age_at_event = 18 - period
gen sample_college = inrange(age_at_event, 3, 26)
gen sample_high = inrange(age_at_event, 3, 24)

replace a15_5 = . if a15_5<0

g province = g03_job98_mother
replace province = floor(coun/10000) if province==.

replace a04_1_mother = . if a04_1_mother > a04_1
g agelayoff_mother = te_mother - a04_1_mother
drop if agelayoff_mother>=55

merge m:1 entry_job98_mother using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_mother_adj = g08_job98_mother*100/cpi1951
g lg08_job98_mother_adj = log(g08_job98_mother_adj)
drop cpi1951

merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
drop if _merge==2
drop _merge

g g08_job98_father_adj = g08_job98_father*100/cpi1951
g lg08_job98_father_adj = log(g08_job98_father_adj)
drop cpi1951

replace g05_job98_mother = 88 if g05_job98_mother==.

g tenure_job98_mother = te_mother - entry_job98_mother
drop if tenure_job98_mother<0

egen provyr = group(province te_mother)

drop if g05_job98_mother==1

save samp_ate_mother, replace

capture erase "$WORK/CHIP2013_urban_head.dta"
capture erase "$WORK/workexper.dta"
capture erase "$WORK/workexperfather.dta"
capture erase "$WORK/workexpermother.dta"
capture erase "$WORK/apart.dta"
capture erase "$WORK/person_father.dta"
capture erase "$WORK/person_mother.dta"
capture erase "$WORK/lrate_prov.dta"
