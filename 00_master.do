clear all
set more off

global RELEASE "`c(pwd)'"
global RAW    "$RELEASE/raw"
global WORK   "$RELEASE/work"
global OUTPUT "$RELEASE/output"

capture mkdir "$WORK"
capture mkdir "$OUTPUT"

do "$RELEASE/01_samp.do"
do "$RELEASE/02_tabfigs.do"
do "$RELEASE/03_bootstrap.do"

cd "$RELEASE"
exit, clear
