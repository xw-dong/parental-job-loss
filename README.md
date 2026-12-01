# parental-job-loss

This repository provides the code to replicate the tables and figures in "Parental job loss and the child's educational outcomes: the importance of timing" by Xinwei Dong.

## About data

The analysis uses the urban sample of the 2013 Chinese Household Income Project (CHIP). The CHIP microdata and the processed individual- and household-level datasets cannot be shared in this repository. Researchers interested in replicating the results should obtain the CHIP 2013 urban data through the [CHIP website](https://chip.bnu.edu.cn/), subject to the data provider's access and use requirements.

The following three files are required:

- `CHIP2013_urban_person.dta`
- `CHIP2013_urban_household_g_workExperience.dta`
- `CHIP2013_urban_household_hij_parents_siblings_children.dta`

Two auxiliary datasets are included in `raw/`:

- `cpi.dta` contains the national CPI series for 1951–1997 from the National Bureau of Statistics of China, National Data (annual data, Consumer Price Index, preceding year = 100). The series is rebased to 1951 = 100 to adjust starting wages.
- `lrate_prov_yr.dta` contains provincial layoff measures based on the *China Labour Statistical Yearbook*, including each province's peak layoff year and the three-year averages around that peak for layoff intensity and expected monetary loss.

## To run the code

The code is tested using Stata 19. Install the required packages once before running:

```stata
ssc install estout
ssc install psmatch2
```

### 1. PUT THE DATA IN PLACE

Place the three CHIP files in `raw/`, alongside `cpi.dta` and `lrate_prov_yr.dta`. Keep the filenames unchanged.

### 2. RUN THE MASTER FILE

Set Stata's working directory to the folder containing `00_master.do`, then run:

```stata
cd "/path/to/replication-package"
do 00_master.do
```

Replace the example path with the location of the package on your computer. The master file sets the paths and runs the following scripts in order:

- `01_samp.do` constructs the analysis samples.
- `02_tabfigs.do` generates Tables 1, 2, A1 and A2, Figures 2–5, and Figures A1–A6. It loads the helper programs in `00_programs.do` automatically.
- `03_bootstrap.do` performs 500 bootstrap repetitions and generates Figure A7.

### 3. FIND THE RESULTS

The code creates `work/` for the processed datasets and `output/` for the tables (`.tex`) and figures (`.pdf`). 
