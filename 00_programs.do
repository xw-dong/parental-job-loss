* Helper programs used by 02_tabfigs.do
* Loaded after the analysis control-variable globals are defined.

program esmats_father
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 1/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmatshigh_father
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 2/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmats_hetero
mat univreg = J(8,8,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
reg univ (ib(4).periodreggroup i.periodreggroup#i.layoff_father)##i.group $ctrls_father, cluster(provyr)
foreach i of numlist 1/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
	lincom `temp0'.periodreggroup#1.layoff_father + `temp0'.periodreggroup#1.layoff_father#1.group
	mat univreg[`i',5] = `r(estimate)'
	mat univreg[`i',6] = `r(lb)'
	mat univreg[`i',7] = `r(ub)'
	lincom `temp0'.periodreggroup#1.layoff_father#1.group
	mat univreg[`i',8] = `r(p)'
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmatshigh_hetero
mat univreg = J(8,8,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
reg high (ib(85).periodreggroup i.periodreggroup#i.layoff_father)##i.group $ctrls_father, cluster(provyr)
foreach i of numlist 2/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
	qui lincom `temp0'.periodreggroup#1.layoff_father + `temp0'.periodreggroup#1.layoff_father#1.group
	mat univreg[`i',5] = `r(estimate)'
	mat univreg[`i',6] = `r(lb)'
	mat univreg[`i',7] = `r(ub)'
	lincom `temp0'.periodreggroup#1.layoff_father#1.group
	mat univreg[`i',8] = `r(p)'
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmats_mother
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 1/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_mother]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_mother","`temp0'.periodreggroup#1.layoff_mother"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_mother] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_mother] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmatshigh_mother
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 2/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_mother]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_mother","`temp0'.periodreggroup#1.layoff_mother"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_mother] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_mother] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmats_window1
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 2/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmatshigh_window1
mat univreg = J(8,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
foreach i of numlist 3/8{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/8{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmats_window2
mat univreg = J(12,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
mat univreg[9,1] = 89
mat univreg[10,1] = 90
mat univreg[11,1] = 91
mat univreg[12,1] = 92

foreach i of numlist 1/12{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/12{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program esmatshigh_window2
mat univreg = J(10,4,0)
mat univreg[1,1] = 1
mat univreg[2,1] = 2
mat univreg[3,1] = 3
mat univreg[4,1] = 4
mat univreg[5,1] = 85
mat univreg[6,1] = 86
mat univreg[7,1] = 87
mat univreg[8,1] = 88
mat univreg[9,1] = 89
mat univreg[10,1] = 90
foreach i of numlist 1/10{
	local temp0 = univreg[`i',1]
	mat univreg[`i',2] = _b[`temp0'.periodreggroup#1.layoff_father]
	scalar temp`i' = sqrt(e(V)["`temp0'.periodreggroup#1.layoff_father","`temp0'.periodreggroup#1.layoff_father"])
	mat univreg[`i',3] = _b[`temp0'.periodreggroup#1.layoff_father] - temp`i'*invt(`e(df_r)',0.975)
	mat univreg[`i',4] = _b[`temp0'.periodreggroup#1.layoff_father] + temp`i'*invt(`e(df_r)',0.975)
}
forvalues i=5/10{
	mat univreg[`i',1] = univreg[`i',1] - 80
}
end

program define rename_coefs_for_table, eclass
    syntax , TYPE(string)

    matrix b = e(b)
    matrix V = e(V)

    local cn : colfullnames b

    if inlist("`type'", "lrate_age1", "lrate_age2") {
        local treatment lrate_soe_aroundpeak
    }
    else if inlist("`type'", "eloss_age1", "eloss_age2") {
        local treatment eloss_aroundpeak
    }
    else {
        display as error "Unknown coefficient-renaming type: `type'"
        exit 198
    }

    forvalues group = 1/8 {
        local cn : subinstr local cn "1.treated_f#`group'.agepeakgroup#c.`treatment'" "g`group'", all
    }
    local cn : subinstr local cn "1.treated_f#1b.agepeakgroup#c.`treatment'" "g1", all

    matrix colnames b = `cn'
    matrix colnames V = `cn'
    matrix rownames V = `cn'

    ereturn repost b = b V = V, rename
end
