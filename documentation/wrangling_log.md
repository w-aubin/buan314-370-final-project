# Wrangling log

| Step number | What changed | Why / student's approval | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 01 — script committed (execution pending) | Approved plan: read the three unchanged NHIS Sample Adult ZIPs, select original 12 columns (HHX, SRVY_YR, SEX_A, AGEP_A, STRFREQW_A, MODFREQW_A, VIGFREQW_A, MODMIN_A, VIGMIN_A, WTFA_A, PSTRAT, PPSU), append whole rows, verify values and year+HHX composite IDs, save only processed RDS. **No recoding or filtering**. Not yet run in student's local RStudio. | Student explicitly approved structure and execution, 2026-11-19; no raw files or GitHub data uploads. | 2020: 31,568; 2022: 27,651; 2024: 32,629 (previously verified) | **Expected 91,848; not yet locally observed** | [scripts/01_harmonize_nhis.R](../scripts/01_harmonize_nhis.R) |
| 01 — debugging update (run blocked) | First local execution validated 2020 (31,568 rows) but stopped due to invalid ZIP connection when exiting file-reader function. Corrected `unz(..., open = "r")` to avoid double-closing the initially unopened connection. No source data transformed, no row bind/save completed. | Bug fix to the already approved operation; 2026-11-19 | 2020 31,568 confirmed in this run; others not reached | Not created or verified | [scripts/01_harmonize_nhis.R](../scripts/01_harmonize_nhis.R) |
| 01 — **COMPLETED; student verified 2026-11-19** | User ran `source("scripts/01_harmonize_nhis.R")` in local RStudio. Original 2020/2022/2024 NHIS Sample Adult ZIP CSV rows were read, 12 original source fields retained, and 2020/2022/2024 vertically appended. Annual row counts, zero duplicated SRVY_YR+HHX, exact column value preservation and RDS readback checks all **PASSED**. No data cleaned, filtered, recoded or imputed. Output only local: `data/processed/nhis_2020_2022_2024_combined.rds`; public GitHub contains script but not dataset. | Student explicitly approved append script and execution on 2026-11-19. Student supplied exact RStudio console result and PASS summary. | 31,568 + 27,651 + 32,629 | **91,848 verified** | [scripts/01_harmonize_nhis.R](../scripts/01_harmonize_nhis.R) |
| 02 | Annual age estimates for women | Valid age and strength responses | 91,848 | 47,903 women across 15 year and age cells | 02_nhis_age_tables.R |
| 03 | Annual activity groups for women | Require all three frequency measures | 91,848 | 16,260, 14,335 and 16,854 women in successive years | 03_nhis_activity_tables.R |
| 04 | Examine moderate and vigorous session duration | Both durations from 1 to 720 minutes | 91,848 | 29,769 adults including 13,862 women | 04_nhis_screens.R |
| 05 | Original annual duration and classification models | Use each model's eligible women | 91,848 | 13,862 duration and 47,449 classification observations | 05_nhis_models.R |
| 06 | First three figures | Display earlier duration samples | 29,769 adults and 13,862 women | Same observations | 06_nhis_figures.R |
| 07 (UK) | Published female visit shares by age | Separate contextual comparison | Seven published percentages | Seven age groups, no link to individual survey records | 07_group_workouts_by_age.R |

## December 13, 2026 | Script 07

All steps use scripts/07_report_figures.R. Counts describe temporary subsets. Each branch starts from the stated sample. The combined file retains all 91,848 records.

| Step | Operation and purpose | Before | After |
|---|---|---:|---:|
| 07.1 | Check annual weighted age estimates using women with valid age and strength frequency | 91,848 | 47,903 |
| 07.2 | Select 2024 for the age bar chart | 47,903 | 17,025 |
| 07.3 | Select all adults with both session lengths in 1–720 minutes and count repeated minute pairs by year | 91,848 | 29,769 people |
| 07.4 | Select 2024 women for the nine-measure correlation matrix. Use valid pairs separately | 91,848 | 17,639 women before pair exclusions |
| 07.5 | Select women with paired session lengths for annual predictions and errors | 29,769 | 13,862 |
| 07.6 | Require valid moderate, vigorous and strength frequencies for the 2024 probability plot | 17,639 | 16,854 |
| 07.7 | Aggregate four activity profiles within each of two observed outcomes | 16,854 | 8 groups |

## Step 08 | Temporary samples for predictor screening

Script 08_duration_screen.R reads the 91,848 original processed records. All comparisons are unweighted. Each annual comparison starts with women, using SEX_A equal to 2. The data on disk remain unchanged.

| Year | Women | Valid moderate duration and vigorous frequency | Valid moderate and vigorous durations | Both durations plus valid vigorous frequency |
|---|---:|---:|---:|---:|
| 2020 | 17,045 | 11,557 | 4,715 | 4,690 |
| 2022 | 15,050 | 9,990 | 4,192 | 4,176 |
| 2024 | 17,639 | 11,941 | 4,955 | 4,929 |

The middle two samples each start from all women. The last column starts from women with both durations. For each of the five candidates separately, candidates.csv reports the starting count, usable count and additional exclusions. No model has been fitted in this step.

## Step 09 | Duration model

The script scripts/09_duration_model.R uses the unchanged combined file of 91,848 respondents. Each annual analysis starts with women, using SEX_A equal to 2. The counts below apply each exclusion to the remaining rows, so a person missing both durations is counted only once.

| Year | Women | Exclude missing or invalid moderate minutes | Then exclude missing or invalid vigorous minutes | Both minutes available | Then exclude invalid vigorous frequency | Model rows |
|---|---:|---:|---:|---:|---:|---:|
| 2020 | 17,045 | 5,395 | 6,935 | 4,715 | 25 | 4,690 |
| 2022 | 15,050 | 4,983 | 5,875 | 4,192 | 16 | 4,176 |
| 2024 | 17,639 | 5,608 | 7,076 | 4,955 | 26 | 4,929 |

Both durations must be between 1 and 720 minutes per session. The 67 additional exclusions across all three years were code 95 on VIGFREQW_A. The original 13,862 duration pairs remain appropriate for the descriptive comparison. The 13,795 complete records are used for the revised model. All models use unweighted ordinary least squares within each year, with no sample split.

## Step 10 | Interactive views

The [interactive data notes](interactive_data_notes.md) document the input and output counts for each view. The export uses repeated-value counts for dense charts. It never includes the household key.

## Step 11 | Eligibility checks for the exploration plan

The combined file retains 91,848 rows. Script 11 uses the existing annual survey designs and eligibility rules. No source values or stored records changed. The 2024 sample of 17,639 women gave 17,609 valid ages, 17,050 valid strength responses, 16,911 valid pairs of aerobic frequencies and 17,025 valid age–strength pairs. These are separate eligibility checks.

Requiring both aerobic responses in addition to strength reduced the 2024 count from 17,050 to 16,854. Of the 196 excluded, 53 met the threshold. The same check reduced 16,481 to 16,260 in 2020 and 14,477 to 14,335 in 2022. The [response comparison](../output/tables/eda_11.csv) records the changes in weighted estimates. The detailed 55+ breakdown in question 2 changes only the display. The original five age bands still define the report comparisons.
