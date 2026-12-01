clear all
set more off

local reps 500
local seed 1000
local boot_results "bootstrap_event_two_outcomes.dta"

cd "$WORK"

global ctrls i.a04_1 i.te_father i.a03 i.g06_job98_father ///
    ib(20).agelayoff_father i.entry_job98_father ///
    c.lg08_job98_father_adj i.province#c.age18yr ///
    ib(1).a13_1_father ib(1).a13_1_mother ///
    i.province i.g05_job98_mother

capture program drop boot_event_two
program define boot_event_two, rclass
    args mode

    quietly {
        use educ, clear
        keep if layoff_father != .
        drop if g05_job98_father == 1

        * Resample complete households within province.
        gen province_boot = g03_job98_father
        replace province_boot = floor(coun/10000) if missing(province_boot)
        drop if missing(province_boot)

        egen hhid = group(hhcode)
        bysort province_boot hhid: gen tag_hh = (_n == 1)
        bysort province_boot: egen n_hh_prov = total(tag_hh)
        drop if n_hh_prov < 2
        drop tag_hh n_hh_prov

        if "`mode'" == "boot" {
            bsample, strata(province_boot) cluster(hhid) idcluster(boot_hhid)
        }
        else {
            gen boot_hhid = hhid
        }

        egen boot_personid = group(boot_hhid person)

        * Reconstruct the estimation sample after resampling.
        expand 7 if layoff_father == 0
        bysort boot_personid: gen temp = _n
        replace te_father = temp + 1997 if layoff_father == 0
        drop temp

        gen period = age18yr - te_father
        drop if age18yr >= 2013
        keep if period >= -10

        recode period (-10/-9 = 0) (-8/-7 = 1) (-6/-5 = 2) ///
            (-4/-3 = 3) (-2/-1 = 4) (0/2 = 85) (3/5 = 86) ///
            (6/11 = 87) (12/15 = 88), gen(periodreggroup)

        gen age_at_event = 18 - period
        gen sample_college = inrange(age_at_event, 3, 26)
        gen sample_high = inrange(age_at_event, 3, 24)

        gen province = g03_job98_father
        replace province = floor(coun/10000) if missing(province)

        replace a04_1_father = . if a04_1_father > a04_1
        gen agelayoff_father = te_father - a04_1_father
        drop if agelayoff_father >= 60

        merge m:1 entry_job98_father using "$RAW/cpi.dta", keepus(cpi1951)
        drop if _merge == 2
        drop _merge

        gen g08_job98_father_adj = g08_job98_father * 100 / cpi1951
        gen lg08_job98_father_adj = log(g08_job98_father_adj)
        drop cpi1951

        replace g05_job98_mother = 88 if missing(g05_job98_mother)

        gen tenure_job98_father = te_father - entry_job98_father
        drop if tenure_job98_father < 0

        egen provyr = group(province te_father)

        local univ_groups 1 2 3 4 85 86 87 88
        foreach group of local univ_groups {
            return scalar u_b_`group' = .
        }

        capture regress univ ///
            ib(4).periodreggroup i.periodreggroup#i.layoff_father ///
            $ctrls if sample_college, cluster(provyr)

        if !_rc {
            foreach group of local univ_groups {
                capture return scalar u_b_`group' = ///
                    _b[`group'.periodreggroup#1.layoff_father]
            }
        }

        local high_groups 2 3 4 85 86 87 88
        foreach group of local high_groups {
            return scalar h_b_`group' = .
        }

        capture regress high ///
            ib(85).periodreggroup i.periodreggroup#i.layoff_father ///
            $ctrls if sample_high, cluster(provyr)

        if !_rc {
            foreach group of local high_groups {
                capture return scalar h_b_`group' = ///
                    _b[`group'.periodreggroup#1.layoff_father]
            }
        }
    }
end

local stats u_b_1 u_b_2 u_b_3 u_b_4 u_b_85 u_b_86 u_b_87 u_b_88 ///
    h_b_2 h_b_3 h_b_4 h_b_85 h_b_86 h_b_87 h_b_88

* Original-sample point estimates.
boot_event_two original
foreach stat of local stats {
    scalar orig_`stat' = r(`stat')
}

* Household bootstrap.
set seed `seed'
tempname posth
postfile `posth' `stats' using "`boot_results'", replace

_dots 0, title(Bootstrap replications) reps(`reps')
forvalues replication = 1/`reps' {
    capture boot_event_two boot
    local rc = _rc

    if `rc' == 0 {
        local posted_values
        foreach stat of local stats {
            local posted_values `posted_values' (r(`stat'))
        }
        post `posth' `posted_values'
    }
    else {
        post `posth' (.) (.) (.) (.) (.) (.) (.) (.) ///
            (.) (.) (.) (.) (.) (.) (.)
    }

    _dots `replication' `rc'
}
postclose `posth'

* College plot: original point estimates and normal-approximation bootstrap CIs.
use "`boot_results'", clear
local univ_stats u_b_1 u_b_2 u_b_3 u_b_4 u_b_85 u_b_86 u_b_87 u_b_88
local index = 0
foreach stat of local univ_stats {
    local ++index
    quietly summarize `stat'
    scalar plot_b_`index' = orig_`stat'
    scalar plot_lb_`index' = orig_`stat' - 1.96*r(sd)
    scalar plot_ub_`index' = orig_`stat' + 1.96*r(sd)
}

clear
set obs 8
gen x = _n
gen b = .
gen lb = .
gen ub = .
forvalues index = 1/8 {
    replace b = plot_b_`index' in `index'
    replace lb = plot_lb_`index' in `index'
    replace ub = plot_ub_`index' in `index'
}

twoway ///
    (rcap ub lb x, lwidth(medium)) ///
    (scatter b x, msymbol(O) msize(medium)) ///
    (scatter b x, msymbol(D) msize(medium)) ///
    (line b x, lwidth(medium)), ///
    scheme(s1mono) legend(off) xline(4) yline(0) ///
    ylabel(-0.5(0.1)0.5) ///
    xlabel(1 "25~26" 2 "23~24" 3 "21~22" 4 "19~20" ///
        5 "16~18" 6 "13~15" 7 "7~12" 8 "3~6") ///
    ytitle("College completion or" "current enrollment") ///
    xtitle("Age at potential paternal layoff")
graph export "$OUTPUT/figunivcoef_bs.pdf", replace

* High-school plot.
use "`boot_results'", clear
local high_stats h_b_2 h_b_3 h_b_4 h_b_85 h_b_86 h_b_87 h_b_88
local index = 0
foreach stat of local high_stats {
    local ++index
    quietly summarize `stat'
    scalar plot_b_`index' = orig_`stat'
    scalar plot_lb_`index' = orig_`stat' - 1.96*r(sd)
    scalar plot_ub_`index' = orig_`stat' + 1.96*r(sd)
}

clear
set obs 7
gen x = _n
gen b = .
gen lb = .
gen ub = .
forvalues index = 1/7 {
    replace b = plot_b_`index' in `index'
    replace lb = plot_lb_`index' in `index'
    replace ub = plot_ub_`index' in `index'
}

twoway ///
    (rcap ub lb x, lwidth(medium)) ///
    (scatter b x, msymbol(O) msize(medium)) ///
    (scatter b x, msymbol(D) msize(medium)) ///
    (line b x, lwidth(medium)), ///
    scheme(s1mono) legend(off) xline(4) yline(0) ///
    ylabel(-0.5(0.1)0.5) ///
    xlabel(1 "23~24" 2 "21~22" 3 "19~20" 4 "16~18" ///
        5 "13~15" 6 "7~12" 7 "3~6") ///
    ytitle("High school completion or" "current enrollment") ///
    xtitle("Age at potential paternal layoff")
graph export "$OUTPUT/fighighcoef_bs.pdf", replace
