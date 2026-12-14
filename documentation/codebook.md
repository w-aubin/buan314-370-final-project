# Codebook

| Variable name | Plain-English label | Type | Units | Values / range | Missing share | Raw source column(s) | Transformation | Dictionary reference / notes |
|---|---|---|---|---|---|---|---|---|
| HHX | Sample household key | text | ID | Within year | 0% | HHX | Pair with year to check uniqueness | Omitted from website and reports |
| SRVY_YR | Interview year | integer | year | 2020, 2022, 2024 | 0% | SRVY_YR | Annual analyses | Independent cross-sections |
| SEX_A | Reported sex | integer | category | 1 male, 2 female | 0% | SEX_A | Women's analyses use 2 | Other codes excluded from sex comparisons |
| AGEP_A | Reported age | integer | years | 18–85 | 0% | AGEP_A | Five age bands | 85 includes older adults |
| STRFREQW_A | Strength training | integer | sessions/week | 0–28, 94 | 0% | STRFREQW_A | 2–28 meet the threshold | See indicator rules below |
| MODFREQW_A | Moderate aerobic exercise | integer | sessions/week | 0–28, 94 | 0% | MODFREQW_A | 1–28 indicate weekly activity | See indicator rules below |
| VIGFREQW_A | Vigorous aerobic exercise | integer | sessions/week | 0–28, 94 | 0% | VIGFREQW_A | Weekly indicator or numeric count | See step 09 |
| MODMIN_A | Moderate session duration | integer | minutes | 1–720 | 30.454% | MODMIN_A | Numeric outcome | Other responses excluded |
| VIGMIN_A | Vigorous session duration | integer | minutes | 1–720 | 65.529% | VIGMIN_A | Numeric predictor | Other responses excluded |
| WTFA_A | Annual adult weight | numeric | weight | Positive | 0% | WTFA_A | Weighted descriptive estimates | Applied within year |
| PSTRAT | Public design stratum | integer | category | Survey codes | 0% | PSTRAT | Survey strata | Annual design |
| PPSU | Public primary sampling unit | integer | category | Survey codes | 0% | PPSU | Survey clusters | Nested within strata |

Missing share counts literal R missing values across 91,848 records, including survey skips. Codes outside the analysis ranges are also ineligible. Including these codes, the duration measures exclude 28,311 moderate and 60,340 vigorous responses, respectively. The [source register](data_provenance.md) links to each annual codebook. The [raw data audit](data_audit.md) records source definitions and earlier checks.

## Script 07 | Measures used for the report graphics

Source fields come from the 2020, 2022 and 2024 NHIS Sample Adult files. The rules below describe how the project uses them. See the NHIS annual codebooks and the original project codebook for source definitions.

| Display variable | Definition |
|---|---|
| Year, Sex, age | SRVY_YR, SEX_A and AGEP_A. The women's analyses use SEX_A equal to 2. The age analyses retain 18–85, with 85 including older respondents. |
| Age_Group, Highlight | Groups 18–24, 25–34, 35–44, 45–54 and 55+. Highlight is true for 55+. Weighted_Percent and the confidence limits come from script 02, in percentage points. |
| Moderate, Vigorous, Responses | MODMIN_A and VIGMIN_A in minutes per session, valid from 1 through 720. Responses counts adults with identical minute pairs within each year. |
| mod_freq, vig_freq, strength_freq | MODFREQW_A, VIGFREQW_A and STRFREQW_A. For the matrix, 1–28 are weekly frequencies. Codes 0 (less than weekly) and 94 (never) both contribute zero. Other codes are missing. |
| mod_week, vig_week, strength_twice | Binary measures. One indicates at least one moderate session, one vigorous session or two strength sessions per week, respectively. Zero means below the relevant threshold. Invalid answers remain missing. |
| r, N | Unweighted Pearson correlation and number of valid pairs. Each diagonal count uses all valid responses for that measure. |
| Predicted, Residual | Annual fitted moderate minutes and actual moderate minutes minus fitted minutes. Positive residuals show underprediction. |
| Activity, Probability | Neither, moderate only, vigorous only or both weekly aerobic activities, and the linear probability model estimate for that profile as a fraction. |
| Outcome, N, Percent | Observed strength group, count for a profile within that group and its percentage of that group. The two denominators are 12,238 and 4,616. |

## Step 08 | Reading the candidate comparison

The outcome is moderate aerobic minutes per session (MODMIN_A). The existing predictor is vigorous aerobic minutes per session (VIGMIN_A). Both durations must lie between 1 and 720 minutes. Age uses AGEP_A codes 18 through 85, with the highest code including older adults. The frequency variables use VIGFREQW_A, MODFREQW_A and STRFREQW_A, carrying forward the coding in script 07. Less than weekly (0) and never (94) contribute zero. Values 1 through 28 represent sessions per week. Other values are missing. The weekly vigorous indicator is one at one or more weekly sessions and zero below this threshold. Unknown values stay missing.

Each candidate is a separate option. The count and weekly indicator for vigorous exercise come from the same question. The count distinguishes once a week from several times per week. All predictors assume the club has already collected those responses before estimating moderate workout length. These survey measures describe the same period and cannot establish cause.

In candidates.csv, r_moderate_minutes is the Pearson correlation with the outcome. The column r_vigorous_minutes checks how closely the candidate tracks the existing predictor. Above_080_with_vigorous_minutes flags absolute values greater than 0.8. In samples.csv, Pair_r reproduces the two-variable comparison, Original_duration_r compares the two durations, and With_frequency_r measures the relationship between vigorous frequency and moderate minutes among women with all three valid answers.

## Step 09 | Women's annual duration regression

| Measure | Definition |
|---|---|
| Moderate | MODMIN_A, minutes of moderate activity per session. This is the numeric outcome. |
| Vigorous | VIGMIN_A, vigorous minutes per session. The slope gives the change in fitted moderate minutes per one additional vigorous minute at the same weekly frequency. |
| Frequency | VIGFREQW_A. Values 1–28 give vigorous sessions per week. Code 0 means less than weekly and is represented by zero. The broader frequency convention treats never (94) as zero, but no woman reporting both valid durations gave that answer. Other special codes are excluded. The slope gives the change in fitted moderate minutes per additional weekly vigorous session at the same vigorous session length. |
| Predicted | Fitted moderate minutes per session at the reported vigorous session length and weekly frequency, using that year's estimates. |
| Residual | Reported moderate minutes minus fitted moderate minutes. A positive value means underprediction. |
| RMSE_minutes | Square root of the mean of squared residuals over the rows used for fitting. |
| R_squared | Share of variation in moderate minutes accounted for by both predictors in that year's model sample. |

Both predictors describe exercise habits that a member could report before an estimate is made. The NHIS data are cross-sectional. No measure of endurance or conditioning is included in the model.

Script 10 reuses these definitions. See the [interactive data notes](interactive_data_notes.md) for the displayed units, counts and grouping rules.

## Step 11 | Exploration tables

[Questions 1–12](eda_plan.md) correspond to the numbers in the CSV filenames. The rows summarize existing measures. No respondent-level variables are added to the stored data.

| Field | Meaning |
|---|---|
| N, Total | Unweighted group or pair count and, where shown, the denominator for the share. In question 3, the final two rows are overlapping summaries. |
| Met, Met_Threshold, Below | Counts meeting or falling below the twice-weekly strength threshold. |
| Weighted_pct, Weighted_Percent, Below_pct | Annual design-weighted percentages for the indicated outcome or group. CI_low / CI_high and CI_Lower / CI_Upper give 95% limits. |
| Sample_pct, Unweighted_Percent | Unweighted sample percentages. Question 2 gives two alternative age breakdowns of the same respondents. |
| Q1, Median, Q3 | Unweighted age quartiles in years. All_ fields use the full valid-age sample. Age 85 includes older ages. |
| Rank_in_year | Order of the five weighted point estimates, highest first. |
| Change_from_2020_pp, Both_minus_neither_pp, Complete_minus_full_pp | Percentage-point differences from 2020, between activity groups and between response screens. A repeated difference belongs to the comparison as a whole. |
| Age_frequency_r, Age_threshold_r, r | Pearson correlations using valid pairs. The age correlations refer to numeric frequency and the binary threshold, respectively. |
| Never, Less_than_weekly, Coded_zero | Counts for original strength codes 94 and 0 and their combined count in the numeric frequency measure. |
| Under_30 | TRUE when the row has fewer than 30 contributing observations. |
