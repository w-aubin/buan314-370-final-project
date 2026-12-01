# Raw data audit

| Variable / test | Data type | Missing share | Distinct values | Summary / observed issue | Example rows | Source dictionary reference |
|---|---|---|---|---|---|---|

## Preliminary Sport Services raw-file inspection — 2026-11-18

- Source candidate: Mendeley Sport Services Dataset, file `DadosV3.csv` (downloaded alongside `yprk4jdgnv-1.zip`).
- Raw path currently on student's local machine: `data/raw/DadosV3.csv`. The source archive is `data/raw/yprk4jdgnv-1.zip`.
- Original archive lists one `DadosV3.csv` member, uncompressed length **4,488,165 bytes**.
- Student's read-only R commands reported `dim(sports_raw)` = **14,942 rows × 47 columns**.
- Student's CSV file size = **4,488,165 bytes**, matching the archive's uncompressed length (not yet hash-verified).
- `sum(duplicated(sports_raw$Id))` = **0**, i.e. no duplicate non-first IDs in imported dataset.
- File delimiter observed: semicolon; decimal separator: period.
- Published dataset description previously mentioned 45 attributes; imported file has 47 columns. Resolve against the file dictionary before finalizing column mapping.
- Pending: column types, missingness, sample rows, coverage, dictionary mapping, correlation and temporal leakage tests.
- **No cleaning, row removals, model fitting, or source modifications have occurred.**

## Column types and initial NA audit — 2026-11-18

Student supplied the `column_audit` table generated in R from `sports_raw`. All **47** columns returned **Missing_Count = 0** and **Missing_Percent = 0** using `is.na()`.

- **12 character** columns (including identifiers, grouping labels and three date/time fields).
- **35 numeric/integer** columns; some integer columns are actually category codes (for example `Dropout`, `HasReferences`), not continuous quantities.
- **Dates are currently character strings** (`EnrollmentStart`, `EnrollmentFinish`, `LastPeriodStart`, `LastPeriodFinish`, `DateLastVisit`); no date conversion approved or performed.
- **Caution:** `is.na()` results alone do not rule out blank strings, encoded missing-value sentinels, or invalid values. Await checks before calling dataset complete.

## Blank-string check — 2026-11-18

Student ran `sapply(sports_raw[, text_columns, drop = FALSE], function(x) sum(trimws(x) == "", na.rm = TRUE))`. All **12 imported character columns** returned **0 blank or whitespace-only values**: Id, AgeClass, Gender, EnrollmentStart, EnrollmentFinish, EnrollmentDurationClass2, LastPeriodStart, LastPeriodFinish, DateLastVisit, DaysWithoutFrequencyClass2, AverageFrequencyClass2, RatioClass2.

**Limit:** Blank-string and `is.na()` checks do not reveal special numeric/text codes for unknown, not applicable, or missing observations; check the published dictionary and frequency distributions before classifying the data as complete. No source files modified.

## Gender and dropout coding screen — 2026-11-18

Read-only counts supplied by student, `n = 14,942`:
- `Gender`: Female **8,931 (59.8%)**, Male **6,011 (40.2%)**.
- `Dropout`: 0 = **2,974 (19.9%)**; 1 = **11,968 (80.1%)**.
- No missing categories in these two tables (`useNA = "ifany"`).

Original data dictionary in Pinheiro & Cavique (2021), Table 1, defines `Dropout` as **True when quitting**, False otherwise; Table 5 records **11,968 True / 2,974 False**. On this imported integer-coded file, **1 = dropout and 0 = not dropout**.
Source: https://pmc.ncbi.nlm.nih.gov/articles/PMC8100056/

This is an outcome status at the documented finish date, **not an 80.1% annual churn rate**. Cohort and prediction-timing concerns remain. Next check cross-tabulation by Gender.

## Gender × dropout conditional shares — 2026-11-18

Student reported within-gender percentages from `round(prop.table(gender_dropout, margin = 1) * 100, 1)`:
- Female: **18.9% Dropout=0**, **81.1% Dropout=1**
- Male: **21.4% Dropout=0**, **78.6% Dropout=1**
- Female-minus-male reported dropout difference: **+2.5 percentage points** (rounded).
- Cross-tabulation absolute counts (`addmargins(gender_dropout)`) not yet provided; request them for exact numerical verification.

**Interpretation limit:** Historical within-gender proportions among records in this one facility, not an annual churn rate. No statistical significance, causal mechanism, or effect of a new training program established.

## Gender × dropout counts verified — 2026-11-18

```text
             Dropout 0  Dropout 1   Total
Female           1688       7243    8931
Male             1286       4725    6011
Total            2974      11968   14942
```

- Row and column totals all reconcile.
- Female dropout share: 7,243 / 8,931 ≈ **81.1%**.
- Male dropout share: 4,725 / 6,011 ≈ **78.6%**.
- Female-minus-male difference: **about 2.5 percentage points**.
- These are retrospective proportions from one facility, not annual rates or causal program effects.
- Cross-tabulation counts and shares now verified. Continue with age and other variable availability audit before viability decision.

## Existing age classes × gender — 2026-11-18

Student supplied `table(sports_raw$AgeClass, sports_raw$Gender)`:

| Original AgeClass | Female | Male | Total |
|---|---:|---:|---:|
| [00,20[ | 2,137 | 1,678 | 3,815 |
| [20,35[ | 4,920 | 3,122 | 8,042 |
| [35,49[ | 1,099 | 758 | 1,857 |
| [49,65[ | 557 | 326 | 883 |
| [65,inf[ | 218 | 127 | 345 |
| **Total** | **8,931** | **6,011** | **14,942** |

**Observed:** 7,057 of 8,931 female records (79.0%) fall into under-20 or 20–34 age classes; 1,874 (21.0%) are age 35 or older according to these codes. Among women, 218 (2.4%) fall in 65+. The operator described a female membership median age of 46, so transferability is a concern; no claims about sampling representativeness are justified yet. Under-20 respondents may include minors; investigate suitability before research scope is chosen. Still waiting on output of `summary(sports_raw$Age)` to establish observed numeric age distribution. Do not re-bin or modify source data without approval.

## Numeric age summary — 2026-11-18

Student reported `summary(sports_raw$Age)`: **Min 0**, **Q1 19**, **Median 23**, **Mean 26.02**, **Q3 31**, **Max 87** (n = 14,942). The median age of the full dataset is not a female-only median.

According to Pinheiro and Cavique's published dictionary, `Age` is measured as of **2019-10-31 for non-dropouts**, or as of **EnrollmentFinish for dropouts**. It is not necessarily the age at enrollment or a valid earlier-date predictor. Source: https://pmc.ncbi.nlm.nih.gov/articles/PMC8100056/ (Table 1).

A recorded minimum of 0 requires investigating how many child records exist; do **not** interpret it as an error, delete, filter, or recode observations without student approval. Next: tabulate age under 18 and age exactly 0 by gender.

## Under-18 age check — 2026-11-18

Student's read-only `table(Gender = sports_raw$Gender, Under_18 = sports_raw$Age < 18)` and age-zero count:

| Gender | Age >=18 | Age <18 | Total |
|---|---:|---:|---:|
| Female | 7,491 | 1,440 | 8,931 |
| Male | 4,765 | 1,246 | 6,011 |
| Total | 12,256 | 2,686 | 14,942 |

`sum(sports_raw$Age == 0)` returned **19**. Under-18 records constitute approximately **18.0%** of total; female adults n = **7,491**. Source of age zero remains unexplained. No ages changed; no rows removed or filtered from underlying data. Next: read-only three-way tabulation by gender, age eligibility, and dropout.

## Gender × under-18 × dropout — 2026-11-18

Student supplied read-only `table(Gender = sports_raw$Gender, Under_18 = sports_raw$Age < 18, Dropout = sports_raw$Dropout)`:

| Gender / recorded age | Dropout 0 | Dropout 1 | Total | Dropout=1 share |
|---|---:|---:|---:|---:|
| Female 18+ | 1,117 | 6,374 | 7,491 | 85.1% |
| Female under 18 | 571 | 869 | 1,440 | 60.3% |
| Male 18+ | 812 | 3,953 | 4,765 | 83.0% |
| Male under 18 | 474 | 772 | 1,246 | 62.0% |
| **All adults** | **1,929** | **10,327** | **12,256** | **84.3%** |
| **All under 18** | **1,045** | **1,641** | **2,686** | **61.1%** |

The overall total remains **14,942** with **2,974** non-dropout and **11,968** dropout. Adult female-minus-adult male dropout difference ≈2.1 percentage points; adult female-minus-under-18 female ≈24.7 percentage points. This is descriptive, not an annual churn rate or a causal effect. Age is measured at endpoint, which matters for interpretation and predictive feature timing. No records filtered or modified. **Adult-only project scope not yet approved by student.**

## Preliminary analytical scope approved — 2026-11-18

The student explicitly approved evaluating **both female and male records with recorded Age >= 18**, emphasizing women and retaining men as a comparison population. Existing read-only counts imply **n = 12,256** (female **7,491**, male **4,765**); under-18 records = **2,686**. This is a proposed analytical scope for data viability and later analysis, **not a data cleaning action**. The source `data/raw/DadosV3.csv` remains untouched; no processed file or row removal has been performed.

**Critical interpretation:** The published `Age` measure is recorded at the member's endpoint, so `Age >= 18` indicates adulthood **at that recorded reference date**, not necessarily at enrollment. The student's belief that most health clubs require members to be 18 is an assumption, not a dataset finding or a universal entry rule. Confirm eligibility policy for the target club if it becomes relevant.

## Adult recorded ages by gender — 2026-11-18

Student ran `by(sports_raw$Age[sports_raw$Age >= 18], sports_raw$Gender[sports_raw$Age >= 18], summary)`:

| Statistic | Female adults | Male adults |
|---|---:|---:|
| n (from previous approved adult scope) | 7,491 | 4,765 |
| Min | 18 | 18 |
| Q1 | 21 | 21 |
| Median | **24** | **25** |
| Mean | 29.77 | 29.92 |
| Q3 | 35 | 35 |
| Max | 86 | 87 |

Business informant separately reported medians of 46 (women) and 48 (men) across their organization's club memberships; therefore adult medians differ by 22 and 23 years respectively. These data describe different geographic/organizational populations and potentially different measurement contexts; no representativeness established. The source dictionary identifies `Age` at membership endpoint, not necessarily at enrollment. Adult-only scope remains provisional for the ongoing feasibility test.

Potential numeric candidate definitions from source dictionary (not yet selected): `AverageFrequency` = average weekly visits over entire enrollment; `AttendedClassesAverage` = average classes per week. **Both are retrospective aggregate variables**, so timing and leakage require checking if intended as forecasting predictors. Source: Pinheiro and Cavique, *Data in Brief* 36 (2021), DOI 10.1016/j.dib.2021.107054.

## Candidate numeric outcome distributions, adult scope — 2026-11-18

Student supplied read-only R summaries (subset `sports_raw$Age >= 18`, n=12,256; all raw rows preserved):

| Summary | AverageFrequency | AttendedClassesAverage |
|---|---:|---:|
| Min | 0 | 0 |
| Q1 | 0.29 | 0 |
| Median | 0.61 | 0 |
| Mean | 0.8035 | 0.07638 |
| Q3 | 1.09 | 0 |
| Max | 4.94 | 3.01 |

According to the publisher's dictionary, `AverageFrequency` is the average frequency of visits to the club per week during the full enrollment period and `AttendedClassesAverage` is average number of classes attended per week. The latter's 75th percentile equals zero, indicating a large mass at zero; an exact zero count has not yet been established. The former shows much more variation. Neither is yet chosen as the numeric target, and both summarize activity during full enrollment, which creates timing concerns for forecasting a future dropout outcome.

**Next read-only check:** count zero and positive values for each outcome in the approved adult analytical population before selection.

## Zero-versus-positive participation counts — adult scope (student's R results)

From `sapply(adult_numeric, function(x) c(Zero=sum(x==0), Above_Zero=sum(x>0), Percent_Zero=round(mean(x==0)*100,1)))` for **12,256 records with recorded Age >= 18**:

| Variable | Equal to zero | Greater than zero | Reported % zero | Calculated % positive |
|---|---:|---:|---:|---:|
| AverageFrequency | 1 | 12,255 | 0.0% (rounded; actual ~0.0082%) | ~99.99% |
| AttendedClassesAverage | 10,114 | 2,142 | 82.5% | 17.5% |

These are recorded **average weekly visit/class measures** over a member's enrollment, not evidence that the same facilities or program types were available or that zero attendance represents a lack of demand. Exact zero based on imported numeric values. No records removed; not yet testing correlations or prediction timing. In particular, retrospective averages from full enrollment are potentially contemporaneous or post-outcome measures if used to predict future dropout.

Next proposed read-only analysis: stratify mean and median of both attendance measures by observed Dropout status, with n, as a *descriptive diagnostic* only (not causal and not yet a leakage-safe predictor check).

## Attendance by dropout status among adult records — 2026-11-18

Student ran `aggregate(cbind(AverageFrequency, AttendedClassesAverage) ~ Dropout, data=sports_raw[sports_raw$Age >= 18, ], FUN=mean)` on the approved adult scope (n=12,256):

| Outcome | Dropout=0 | Dropout=1 | Difference (0 minus 1) |
|---|---:|---:|---:|
| AverageFrequency, mean weekly visits across enrollment | 1.0928357 | 0.7494723 | 0.3433634 |
| AttendedClassesAverage, mean weekly classes across enrollment | 0.13035251 | 0.06629515 | 0.06405736 |

Counts from earlier cross-tabulation: Dropout=0 adult n=1,929; Dropout=1 adult n=10,327. Relative to Dropout=0 means, dropout-group visits are about 31.4% lower and class attendance is about 49.1% lower. **These are unadjusted descriptive associations only.** Variables summarize enrollment and may contain future information if used to predict dropout at earlier time points. No causal inference or program-specific effect is warranted. No model fitted, no data altered. Next: preliminary read-only pairwise correlation screen for these two numeric candidates and Dropout before testing timing-safe predictors.

## Preliminary three-variable adult correlation screen — 2026-11-18

Student supplied R output from `round(cor(adult_screen, use = "complete.obs"), 3)` on approved adult sample, **n=12,256**, based on previously verified no-NA summaries.

| Variable | AverageFrequency | AttendedClassesAverage | Dropout |
|---|---:|---:|---:|
| AverageFrequency | 1.000 | 0.097 | -0.178 |
| AttendedClassesAverage | 0.097 | 1.000 | -0.097 |
| Dropout | -0.178 | -0.097 | 1.000 |

**Preliminary result:** No pair in this three-variable screen reaches the assignment's approximate absolute 0.20 correlation threshold. For the proposed binary target `Dropout`, neither of these engagement variables passes individually. For proposed numeric target `AverageFrequency`, neither `AttendedClassesAverage` nor `Dropout` passes. **Do not declare the entire dataset nonviable yet**: other independently measured predictors have not been screened. All three variables describe activity/outcome over or at the endpoint of enrollment, so even strong correlations may be unsuitable for forecasting future dropout due to temporal leakage. Correlation is not causation, and these are not annual churn statistics. Neither target nor predictor list has been approved; no changes to underlying data.

## Adult scope: five strongest numeric correlations with two candidate targets — 2026-11-18

Student reported R `top_correlations()` based on numeric fields of the adult (Age >=18) sample (n=12,256):

**Binary target `Dropout`**: `DaysWithoutFrequencyClass1` +0.345, `Ratio` -0.270, `LifetimeValue` -0.262, `NumberOfRenewals` -0.258, `NumberOfFrequencies` -0.249.

**Numeric target `AverageFrequency`**: `AverageFrequencyClass1` +0.838, `RealNumberOfVisits` +0.635, `Ratio` +0.534, `NumberOfFrequenciesClass1` +0.526, `NumberOfFrequencies` +0.505.

**Interpretation**: Both candidate targets have at least one |r| >= 0.20 in the numerical correlation screen. However, this is not yet a pass on *valid prediction*. The publisher's dictionary confirms that:
- `AverageFrequencyClass1` is a categorized encoding of the numeric target itself (mechanical relationship, unusable as its independent predictor).
- `DaysWithoutFrequencyClass1` categorizes days without visits at the member endpoint, not a clean pre-cancellation predictor.
- `LifetimeValue`, `NumberOfRenewals`, and `NumberOfFrequencies` accumulate over the enrollment span.
- `Ratio` and `RealNumberOfVisits` refer to the last activity / last two months of enrollment (attributes 40–44), making their availability at an earlier prediction time questionable.
- `NumberOfFrequenciesClass1` discretizes total visits and is also a retrospective measure.

**Decision:** Do not select the dataset or predictors yet. Next is a **read-only limited correlation screen for characteristics and program-category flags** rather than the mechanically related and endpoint-dependent variables. Original definitions: Pinheiro & Cavique, *Data in Brief* (2021), Table 1 and note (b) below Table 3, https://pmc.ncbi.nlm.nih.gov/articles/PMC8100056/ ; licensed source https://data.mendeley.com/datasets/yprk4jdgnv/1 . No raw files modified, models fitted, or feature selection approved.

## Member and activity-variable correlation screen (adult scope) — 2026-11-18

Student supplied the following `cor()` results for 12,256 records with `Age >= 18`:

| Candidate variable | Dropout | AverageFrequency |
|---|---:|---:|
| Age | -0.178 | 0.097 |
| FitnessActivities | 0.050 | 0.092 |
| WaterActivities | -0.069 | 0.025 |
| DanceActivities | NA | NA |
| RacketActivities | 0.056 | -0.047 |
| CombatActivities | -0.022 | -0.147 |
| NumberOfActivities | -0.080 | 0.022 |
| HasReferences | -0.010 | 0.006 |

**Assessment:** No finite correlation in this restricted predictor screen reaches the professor's approximate |r| >= 0.20 threshold. Correlations over 0.20 in the earlier full numeric screen involve retrospectively measured, endpoint-dependent, or mechanically derived variables. `DanceActivities` yielded undefined correlations; since the previous `is.na()` audit found no missing values, zero variance is suspected but still requires a frequency check. Do not mistake `NA` in the *correlation* for missing source values. Age is an endpoint-age measure, not necessarily a predictor at enrollment. This screen alone does not establish the usefulness, ineffectiveness, or causal impacts of programs. **No dataset approval, predictor choice, data cleaning, or model fitting has occurred.**

## Constant variable confirmation — 2026-11-18

Student ran `table(adult_data$DanceActivities, useNA="ifany")` and received only `0 = 12,256`. In the adult analytical scope, the recorded `DanceActivities` activity flag is **identically zero**, with zero variance. This explains the undefined (`NA`) Pearson correlation with both target candidates in the earlier correlation screen. It does *not* indicate a data missingness problem, a software malfunction, or the lack of demand for dance activities in other facilities. Exclude the constant variable from any future adult-sample correlation/multivariable predictor candidates, **without deleting or modifying the raw column**.

The Sport Services candidate remains under evaluation: highly retrospective/derived variables can satisfy |r| >=0.20 numerically, but the screened basic member and activity variables have not. To compare fairly with the student's other candidate, next investigate the CDC's 2024 NHIS Sample Adult public-use CSV (`adult24csv.zip`; official publication page https://www.cdc.gov/nchs/nhis/documentation/2024-nhis.html). This is a different business proxy (physical activity, not member retention), and no selection is made.

## NHIS 2024 ZIP README inspection — 2026-11-18

Student read `readme.txt` directly from `data/raw/adult24csv.zip` via an R `unz()` connection (read-only). ZIP manifest: `adult24.csv` = 32,782,569 bytes; `readme.txt` = 2,644 bytes. README states **32,629 observations** in 2024 Sample Adult file.

Publisher warns that some NHIS variables have sparse or out-of-universe responses, which can cause data-type/length inference problems when software looks only at early rows. For **base R**, README specifically recommends `read.csv("adult24.csv", stringsAsFactors=FALSE)`, which inspects the full file before assigning variable attributes. If using `readr::read_csv`, README recommends `guess_max=32629`. Publisher also advises comparing observed frequencies with official codebook frequencies, especially sparse columns. Empty/not-asked codes must be considered in later missingness checks.

No NHIS CSV loaded or modified yet. Next: use `read.csv()` on an `unz()` connection and compare `dim()` against the documented 32,629 rows.

## NHIS 2024 adult data import verified — 2026-11-18

Student executed a base-R `read.csv()` import of `adult24.csv` through `unz("data/raw/adult24csv.zip", "adult24.csv")` with `stringsAsFactors=FALSE`. The subsequent `close(nhis_connection)` returned `invalid connection`, apparently because the connection had already been closed by the read. The following explicit verification **succeeded**: `dim(nhis_raw)` = **32,629 rows × 630 columns**, matching the CDC ZIP README's expected 32,629 observations. The source ZIP remains unchanged; the data are in the in-memory object `nhis_raw`; no extracted or processed files have been created. Additional import integrity checks remain pending (variable values versus codebook, type and missingness screening). We should not attempt to close the already invalid connection again.

## 2024 NHIS candidate column names — 2026-11-18

User ran a read-only grep across `names(nhis_raw)` and received the exact matches: `SPOUSESEX_A`, `PRTNRSEX_A`, `STRFREQW_A`, `SEX_A`, and `AGEP_A`. The **exact strengthening frequency column in the student's imported 2024 file is `STRFREQW_A`**, not `STRFREQ_A`; preserve the spelling in all next R checks. `SEX_A` and `AGEP_A` are the respondent characteristics to inspect; spouse/partner-sex columns are not the respondent's own sex. The dataset is in memory and unchanged.

Potential coding pitfall: strengthening-frequency recodes include special numeric codes for never, unable, and nonresponse, which are not literal numbers of weekly training sessions. Do not calculate the mean or correlations until verifying the **exact 2024 codebook and observed code frequencies**. Next read-only check: `table(nhis_raw$SEX_A, useNA="ifany")` and `table(nhis_raw$STRFREQW_A, useNA="ifany")`, with `AGEP_A` inspected subsequently. Official documentation landing page: https://www.cdc.gov/nchs/nhis/documentation/2024-nhis.html .

## 2024 NHIS strengthening activity coding verified — 2026-11-19

Student supplied complete read-only R frequency tables. The values match the **official CDC 2024 NHIS Sample Adult codebook** (version 18 June 2025), for `SEX_A` (codebook p.19) and the weekly strengthening frequency field imported as **`STRFREQW_A`** (codebook p.483); original source https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/Adult-codebook.pdf .

| SEX_A | Publisher label | R count |
|---|---|---:|
| 1 | Male | 14,985 |
| 2 | Female | 17,639 |
| 7 | Refused | 3 |
| 9 | Don't know | 2 |

Sex code 8 (not ascertained) has 0 observations.

| STRFREQW_A code | Publisher label | R count |
|---|---|---:|
| 0 | Less than once per week | 970 |
| 1–28 | 1–28 times per week (aggregated) | 11,757 |
| 94 | Never | 18,783 |
| 95 | Extreme value | 61 |
| 96 | Unable to do this type of activity | 158 |
| 97 | Refused | 32 |
| 98 | Not ascertained | 815 |
| 99 | Don't know | 53 |
| **Total** | | **32,629** |

**Major coding caveat**: `94` denotes never; `95` extreme; `96` unable; `97` refused; `98` not ascertained; `99` don't know. Neither `94–99` nor `0` should be read as literal counts of exercise episodes (`0` denotes *less than once per week*, not necessarily never). Do not calculate numeric means or correlations on these original codes. The sample's unweighted `94` proportion is 57.57%; this is not the female-specific proportion and not a weighted population estimate. No recoding, exclusions or processed file created. Download and preserve the 2024 codebook locally before proceeding with any derived variables.

## NHIS 2024 sex × never-strengthening code screen — 2026-11-19

Student ran the original-code cross-tabulation SEX_A against STRFREQW_A == 94:

| SEX_A code | STRFREQW_A != 94 | STRFREQW_A == 94 | Total |
|---|---:|---:|---:|
| 1 (Male) | 7,074 | 7,911 | 14,985 |
| 2 (Female) | 6,770 | 10,869 | 17,639 |
| 7 (Refused) | 1 | 2 | 3 |
| 9 (Don't know) | 1 | 1 | 2 |
| **Total** | **13,846** | **18,783** | **32,629** |

Unweighted within-sex never proportions: Female **61.6%**, Male **52.8%**, difference about **8.8 percentage points**. These are not survey-weighted national estimates. The FALSE column includes numeric strengthening responses, code 0 (less than weekly), and missing/unknown response codes 95–99. Do not label all FALSE cases active participants. No conclusions about willingness to buy a service or membership retention. No data changes.

Next: inspect sex-specific special codes 95–99 without editing records.

## NHIS special strengthening-frequency codes by sex — 2026-11-19

Student's read-only output of `table(nhis_raw$SEX_A, nhis_raw$STRFREQW_A)[, as.character(95:99), drop=FALSE]`:

| SEX_A | 95 Extreme | 96 Unable | 97 Refused | 98 Not ascertained | 99 Don't know | Sum |
|---|---:|---:|---:|---:|---:|---:|
| 1 Male | 28 | 59 | 18 | 399 | 26 | **530** |
| 2 Female | 33 | 99 | 14 | 416 | 27 | **589** |
| 7 Refused sex | 0 | 0 | 0 | 0 | 0 | 0 |
| 9 Don't know sex | 0 | 0 | 0 | 0 | 0 | 0 |
| **Total** | **61** | **158** | **32** | **815** | **53** | **1,119** |

Totals exactly match the official 2024 NHIS Sample Adult frequency table: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/Adult-codebook.pdf . The five codes are not literal sessions per week and must not be used numerically as 95–99. Code 96 represents respondents unable to participate and is a distinct substantive group, not a technical missing answer; preserve it separately for descriptive context. No coding decisions have been applied or rows removed.

**Documentation check to resolve:** The current CDC 2024 PDF's printed weekly-strengthening recode is named `STRFREQ_A`, but the student's imported `adult24.csv` column is `STRFREQW_A`. Frequency distributions match exactly. Check release-specific naming before finalizing the codebook. Proposed next decision: for an exploratory grouping, preserve three known-frequency categories `94=never`, `0=less than weekly`, `1–28=at least weekly`; hold `95–99` apart as non-standard responses pending student's approval. Preserve source data.

## NHIS participation categories — student-approved preliminary plan (2026-11-19)

The student approved a **read-only, in-memory exploratory classification** of `STRFREQW_A`: 94 = Never; 0 = Less than weekly; 1–28 = At least weekly; 95–99 = Special response, retaining their original codes separately in the raw data. No recodes, exclusions, or updates to `nhis_raw` or the ZIP have been performed yet. The classification is intended solely for descriptive comparisons and viability checks, not as an approved regression target or treatment of missingness. Use the source codes, include sex categories 7/9 in checks, and report within-sex denominators clearly. The `96 = unable` category stays distinct in the original source and must not be described as a refusal.

## NHIS preliminary strengthening activity by sex — student-reported percentages (2026-11-19)

The student supplied the **within-sex percentage table** from the approved read-only in-memory categorization of 2024 NHIS `STRFREQW_A`. The code-to-group mapping remains: 94 = Never, 0 = Less than weekly, 1–28 = At least weekly, 95–99 = Special response. No raw values overwritten.

| SEX_A | At least weekly | Less than weekly | Never | Special response |
|---|---:|---:|---:|---:|
| 1 (Male) | 40.5% | 3.2% | 52.8% | 3.5% |
| 2 (Female) | 32.3% | 2.8% | 61.6% | 3.3% |
| 7 (Sex refused) | 33.3% | 0.0% | 66.7% | 0.0% |
| 9 (Sex don't know) | 0.0% | 50.0% | 50.0% | 0.0% |

Female-minus-male: **-8.2 percentage points** for at least weekly; **+8.8 percentage points** for never. These percentages are **unweighted within recorded-sex groups**. They do not establish demand for a paid class, retention effects, or population rates. Very small sex code 7/9 groups (n=3, n=2), so do not interpret their percentages substantively.

**Outstanding acceptance check:** The student has not yet supplied the **raw counts** from `print(strength_by_sex)`. Verify exact cell counts and that they sum to n=32,629 before recording this checkpoint as fully passed. No modifications to data, no final dataset selected, no model fitted.

## NHIS preliminary strength-group count reconciliation — 2026-11-19

Student ran `addmargins(strength_by_sex)` using the previously approved **in-memory** strength categories based on `STRFREQW_A`. Exact unweighted observed counts:

| SEX_A | At least weekly (1–28) | Less than weekly (0) | Never (94) | Special response (95–99) | Total |
|---|---:|---:|---:|---:|---:|
| 1 Male | 6,062 | 482 | 7,911 | 530 | 14,985 |
| 2 Female | 5,694 | 487 | 10,869 | 589 | 17,639 |
| 7 Sex refused | 1 | 0 | 2 | 0 | 3 |
| 9 Sex unknown | 0 | 1 | 1 | 0 | 2 |
| **Total** | **11,757** | **970** | **18,783** | **1,119** | **32,629** |

Row and column sums reconcile and match earlier separate original-code frequency tables. Women's unweighted at-least-weekly percentage ≈32.3% (5,694/17,639), men's ≈40.5% (6,062/14,985); female never ≈61.6% and male never ≈52.8%. These are **unweighted sample shares** rather than nationally representative estimates; correct weighting is required for population claims. The 95–99 special responses remain segregated; zero source rows modified or discarded. Next check is read-only inspection of `AGEP_A` codes before any age-group definition or stratification.

## NHIS 2024 age coding and provisional age summary — 2026-11-19

Student's read-only R output for `AGEP_A` (n=32,629): min 18, Q1 37, median 55, mean 53.45, Q3 69, max 99; unique highest codes reported: 78–85, 97, 99. **These descriptive statistics are provisional** because 97 and 99 are non-age responses and 85 is top-coded.

Official CDC 2024 NHIS Sample Adult frequency codebook (`AGEP_A`, printed page 21; https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/Adult-codebook.pdf ) defines:
- 18–84: valid exact ages, published total 31,388.
- 85: 85 years or older (top coded), published total 1,189.
- 97: refused, published total 48.
- 98: not ascertained, published total 0.
- 99: don't know, published total 4.

The student's max=99 **does not mean a 99-year-old respondent**. Because 85 includes ages 85+, any revised mean based on code 85 is a top-coded approximation, not the unobserved exact population age. Check R frequencies for these five codes against published totals before approving any cleanup; no original data changed or excluded. Adult respondent survey age distributions are not equivalent to health-club-member age distributions; survey weights are needed for national estimates.

## NHIS 2024 special age codes verified — 2026-11-19

Student ran a read-only frequency table for `AGEP_A` codes 85, 97, 98, and 99 and supplied:

| AGEP_A code | Official interpretation | Observed count |
|---|---|---:|
| 85 | 85 years or older (top-coded) | 1,189 |
| 97 | Refused | 48 |
| 98 | Not ascertained | 0 |
| 99 | Don't know | 4 |

All observed counts match the CDC 2024 NHIS Sample Adult codebook counts discussed in the prior verification. Of the 32,629 imported rows, 52 (48+4) have unknown respondent age; 32,577 have `AGEP_A` 18–85, where code 85 means 85+ and not necessarily exactly 85. No data recoding, filtering, or deletion performed. **Pending student approval:** use codes 97/99 as unknown for age-specific summaries (retaining original records) and present code 85 as "85+". Do not interpret the original 99 maximum as an observed age or treat 85 as exact 85 in age means.

## NHIS age-handling decision approved — 2026-11-19

The student explicitly approved, for **temporary age-specific summaries only**, treating `AGEP_A` values **18–84** as recorded ages, **85** as the grouped category **85 years or older**, and **97 / 99** as unknown ages excluded from age-specific comparisons. Code **98** has no observed records. All **32,629** raw observations remain intact; no change to the source file, no processed file created, and no automatic changes to outcome variables. Exactly **32,577** survey records have a valid age code from 18 through 85; this includes 1,189 top-coded 85+ respondents. Subsequent age summaries must not treat 85 as an exact age for calculating a true mean, or interpret 99 as age 99. When comparing recorded sex groups, keep clear that SEX_A = 1 means Male, 2 means Female and 7/9 are nonresponse, not male/female.

## NHIS usable-age distribution by respondent sex — 2026-11-19

User ran the read-only approved selection `valid_age_sex <- nhis_raw$AGEP_A %in% 18:85 & nhis_raw$SEX_A %in% c(1,2)` and reported the following unweighted distribution summaries (with age code 85 meaning **85+**, not exactly 85):

| Sex | Usable observations | Q1 | Median | Q3 |
|---|---:|---:|---:|---:|
| Male (SEX_A=1) | 14,963 | 36 | 53 | 68 |
| Female (SEX_A=2) | 17,609 | 38 | 56 | 70 |
| Total | 32,572 | — | — | — |

Subtracting from original sex counts confirms 22 male and 30 female observations had unusable age codes; 52 age unknown overall, plus 5 with unknown sex, consistent with 32,629 - 32,572 = 57. The friend's club reports medians of 48 (men) and 46 (women), so the NHIS sample's medians are older by 5 and 10 years respectively; the Sport Services adult female median is 24. Populations and age recording contexts differ, so these contrasts **do not establish either dataset represents the business**. No cleaning or saved subsets occurred. Next planned diagnostic: characterize women's strengthening participation across age groups, with the student's approval of age-group boundaries first.


## Provisional company-aligned NHIS age bands approved — 2026-11-19

Student explicitly approved using these **temporary five age bands** for NHIS age-stratified exploratory analysis: **18–24, 25–34, 35–44, 45–54, 55+**. This is based on the business contact's age table with original overlapping labels **45–59** and **55+**. The student assumes 45–54 is intended and will request confirmation. Keep the company's raw summary as supplied; the temporary analytical categorization must not overwrite NHIS's `AGEP_A` or any original data.

Maintain previously approved handling: 18–84 as literal ages, 85 as **85+**, and 97/99 as unknown for age-specific comparisons only. Codes for unknown reported sex (SEX_A 7/9) should remain separately visible in audit counts, not interpreted as male/female. R code should create age groups **in memory** and verify counts before comparing strength participation across groups. Company member counts are aggregate observations and should never be joined as though NHIS respondents are those members.

## NHIS company-aligned provisional age bands × sex — 2026-11-19

Student ran `table(Age_Group = nhis_age_group, Sex = nhis_raw$SEX_A, useNA = "ifany")` for the agreed provisional categories. Observed values:

| Age group | Male (1) | Female (2) | Sex refused (7) | Sex don't know (9) | Full group total |
|---|---:|---:|---:|---:|---:|
| 18–24 | 1,024 | 982 | 1 | 1 | 2,008 |
| 25–34 | 2,220 | 2,454 | 1 | 1 | 4,676 |
| 35–44 | 2,385 | 2,671 | 1 | 0 | 5,057 |
| 45–54 | 2,085 | 2,361 | 0 | 0 | 4,446 |
| 55+ | 7,249 | 9,141 | 0 | 0 | 16,390 |
| Unknown age | 22 | 30 | 0 | 0 | 52 |
| **Total** | **14,985** | **17,639** | **3** | **2** | **32,629** |

All 32,629 observations accounted for; 32,577 valid age-band codes, 52 with special age values. Female usable-age n=17,609, male usable-age n=14,963. No changes to the source data; `nhis_age_group` remains an in-memory categorical vector. Source company-provided age distribution uses all club memberships; do not directly equate to female-only NHIS subgroup. Original company reported 45–59 and 55+ overlap; student's 45–54 interpretation remains explicitly provisional. Survey data unweighted.

**Next read-only question:** Tabulate the existing approved strength-category vector for female respondents by `nhis_age_group`, including unknown ages; verify counts before computing conditional percentages.

## Female NHIS strength-training response categories by provisional business age bands — 2026-11-19

User supplied the read-only R `addmargins(female_strength_by_age)` table, using previously approved temporary strength categories (94 never; 0 less than weekly; 1–28 at least weekly; 95–99 special) and provisional company age bands (18–24;25–34;35–44;45–54;55+). Unknown age stays visible.

| Provisional age band | At least weekly | Less than weekly | Never | Special response | Total |
|---|---:|---:|---:|---:|---:|
| 18–24 | 398 | 62 | 499 | 23 | 982 |
| 25–34 | 1,017 | 122 | 1,229 | 86 | 2,454 |
| 35–44 | 1,077 | 107 | 1,411 | 76 | 2,671 |
| 45–54 | 824 | 66 | 1,401 | 70 | 2,361 |
| 55+ | 2,368 | 130 | 6,314 | 329 | 9,141 |
| Unknown age | 10 | 0 | 15 | 5 | 30 |
| **Total** | **5,694** | **487** | **10,869** | **589** | **17,639** |

Column totals match earlier female counts exactly. Unweighted at-least-weekly fractions of *all* women in each known age band (including special response cases in denominators) are approximately 40.5%, 41.4%, 40.3%, 34.9%, and 25.9%, respectively. These are exploratory percentages, not survey-weighted national population estimates. The 45–54 analytical category remains a **student-approved provisional correction** to the operator's overlapping reported labels; do not present it as officially confirmed.

Next: compute entire within-age-group percent table in R from `female_strength_by_age` using `prop.table(..., margin=1)`, showing no claims of program demand or effectiveness. The eventual report should use NHIS survey weights and acknowledge general population versus health-club membership differences. No original NHIS data edited or processed file written.

## Female weekly strengthening percentages by company-aligned age groups — 2026-11-19

Student ran `round(prop.table(female_strength_by_age, margin=1)*100, 1)` on previously approved **in-memory**, unweighted NHIS 2024 strength categories; supplied:

| Age group | At least weekly | Less than weekly | Never | Special response |
|---|---:|---:|---:|---:|
| 18–24 | 40.5% | 6.3% | 50.8% | 2.3% |
| 25–34 | 41.4% | 5.0% | 50.1% | 3.5% |
| 35–44 | 40.3% | 4.0% | 52.8% | 2.8% |
| 45–54 | 34.9% | 2.8% | 59.3% | 3.0% |
| 55+ | 25.9% | 1.4% | 69.1% | 3.6% |
| Unknown age | 33.3% | 0.0% | 50.0% | 16.7% |

Within-group percentages agree with prior exact counts; small deviations from 100% come from rounding. The weekly participation percentage gap between women aged 25–34 and 55+ is 15.5 percentage points (41.4 vs 25.9); never-participation gap is 19.0 percentage points (69.1 vs 50.1). Because these are unweighted sample percentages and include special responses in the denominators, do not present them as US prevalence. These rates do not measure fitness club membership, demand for paid introductory classes, or member retention. Age bands are provisional: business source originally said 45–59 and 55+, with overlap; 45–54 is a student-approved working correction. No raw data modified. The next stage is a read-only scan for independent candidate predictors and two outcome targets before assessing the professor's |r| ≈ 0.20 requirement.

## NHIS public release-year clarification — 2026-11-19

The full NHIS **2025** public-use release is available, but 2025 does **not** include the detailed strength-training questions: physical-activity rotating core years applicable to our topic are **2020, 2022, 2024** and (future) 2026. The 2024 dataset remains latest *available for strengthening*, whereas 2025 is the latest publicly released annual NHIS dataset. CDC: https://www.cdc.gov/nchs/documentation/2025-nhis.html (or https://www.cdc.gov/nchs/nhis/documentation/2025-nhis.html); https://www.cdc.gov/nchs/data/nhis/Sample-Adult-Questionnaire.pdf .

Possible trend extension is an unapproved proposal. Do not label earlier descriptive differences across age groups as a temporal trend. Check 2020/2022 codebooks, special values, and complex-survey weights before interpreting population trends.

## 2022 NHIS source documentation check, preliminary — November 19, 2026

User authorized expanding the viability research to **2020, 2022 and 2024**, beginning with 2022. CDC 2022 annual documentation and Sample Adult codebook identify `STRFREQW_A` as the weekly strength-training frequency recode, with the same broad codes used in the already audited 2024 file. Reported total n=27,651; published frequency table: 0: 802; 1–28: 9,523; 94: 16,228; 95: 60; 96: 177; 97: 24; 98: 789; 99: 48. Source: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2022/adult-codebook.pdf (p.469); downloaded data not yet verified locally. Source for download: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2022/adult22csv.zip . 

**Critical caveats:** Matching code labels is encouraging, not proof of full comparability for inference: check original question wording, sampling weights/design, ancillary predictors, and 2020 pandemic context. The 2024 printed codebook has `STRFREQ_A` although the student's imported 2024 CSV uses `STRFREQW_A`; verify rather than silently renaming. No raw data modified or combined.

## 2022 NHIS Sample Adult import verified — 2026-11-19

Student ran the CDC-recommended base-R import of `adult22.csv` from the untouched `data/raw/nhis/adult22csv.zip`, with `stringsAsFactors=FALSE`, and reported `dim(nhis22_raw)` = **27,651 rows × 637 columns**. The row count matches the published 2022 NHIS Sample Adult total. For comparison, the previously verified 2024 imported file `nhis_raw` contains **32,629 rows × 630 columns**. Different column counts are expected possibilities across survey years, and the files have **not** been appended or harmonized. Next: inspect actual field-name availability for sex, age and weekly strength-training frequency in both imported files before checking coded response distributions. All operations so far are read-only.

## 2022 versus 2024 NHIS core-column presence — 2026-11-19

The student ran a read-only `key_variables %in% names(...)` comparison against imported `nhis22_raw` and `nhis_raw`. All three candidate fields — **`SEX_A`**, **`AGEP_A`**, and **`STRFREQW_A`** — were present (`TRUE`) in **both 2022 and 2024** files. This confirms column-name presence, **not** complete comparability or coding equivalence. The next check is the original 2022 `STRFREQW_A` frequency distribution against the 2022 published codebook, followed by age/sex code confirmation. No source files edited or years appended.

## 2022 NHIS weekly strength frequency codes validated — 2026-11-19

Student reported read-only R `table(nhis22_raw$STRFREQW_A, useNA="ifany")` with exact frequencies:

```text
0:802; 1:1591; 2:2033; 3:2332; 4:964; 5:824; 6:196; 7:1445;
8:1; 9:2; 10:5; 11:3; 12:3; 13:1; 14:73; 20:5; 21:33; 23:2; 28:10;
94:16228; 95:60; 96:177; 97:24; 98:789; 99:48
```

Grouped totals: 0 less-than-weekly **802**; 1–28 weekly numeric **9,523**; 94 never **16,228**; 95–99 special **1,098**; **total 27,651**. These match publisher codebook totals. Unweighted percentages of all respondents: weekly **34.4%**, less-than-weekly **2.9%**, never **58.7%**, special **4.0%**. 2024 counterparts: weekly **36.0%**, less-than-weekly **3.0%**, never **57.6%**, special **3.4%**, using 2024 n=32,629 and previously verified counts. These are not survey-weighted trends, not sex-specific results, and do not indicate gym memberships.

Code categories are consistent at a first pass; still need verify exact question wording, sampling weights, and year-specific codebook definitions before appending.

## 2024 NHIS candidate-variable name discovery — 2026-11-19

Student ran read-only `grep("^(MOD|VIG|AEROB|LEIS|PHSTAT|BMI)", names(nhis_raw), value=TRUE)` and observed **15 matched columns**: `BMICATD_A`, `BMICAT_A`, `MODFREQW_A`, `MODNR_A`, `MODTPR_A`, `MODLNR_A`, `MODLTPR_A`, `MODMIN_A`, `VIGNR_A`, `VIGTPR_A`, `VIGLNR_A`, `VIGLTPR_A`, `VIGFREQW_A`, `VIGMIN_A`, `PHSTAT_A`.

The official 2024 NHIS Sample Adult summary and codebook define **`MODFREQW_A`** = moderate leisure-time physical activity frequency, **`VIGFREQW_A`** = vigorous leisure-time physical activity frequency, both standardized to times/week. **`PHSTAT_A`** = self-rated general health (ordinal category) and **`BMICAT_A` / `BMICATD_A`** = BMI category variables (categorical, not continuous BMI). Sources: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/Adult-summary.pdf and https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/Adult-codebook.pdf .

These are **potentially independently measured variables**, but their presence alone does not establish |r| >= 0.20 with either strengthening outcome. `MODFREQW_A` and `VIGFREQW_A` also have special code values (0 = less than weekly, 94 = never, 95–99 = nonstandard response categories); raw numerical correlations would be invalid if those codes were treated literally as frequencies. `PHSTAT_A` and BMI category codes also require dictionary-grounded interpretation. No coding or predictor choices approved yet; next inspect exact raw response frequencies for the two aerobic frequency variables before proposing transformations.

## 2024 NHIS moderate and vigorous activity frequency codes — 2026-11-19

Student provided read-only frequency tables for `MODFREQW_A` and `VIGFREQW_A` in the 2024 Sample Adult dataset (`nhis_raw`). Aggregated totals:

| Code grouping | CDC meaning | Moderate (`MODFREQW_A`) | Vigorous (`VIGFREQW_A`) |
|---|---|---:|---:|
| 0 | Less than once a week | 1,192 | 1,891 |
| 1–28 | 1–28 times/week | 21,435 | 9,357 |
| 94 | Never | 8,786 | 20,179 |
| 95 | Extreme value | 170 | 64 |
| 96 | Unable to do this activity | 132 | 199 |
| 97 | Refused | 32 | 27 |
| 98 | Not ascertained | 801 | 810 |
| 99 | Don't know | 81 | 102 |
| **Total** | | **32,629** | **32,629** |

The student-observed counts match the published 2024 CDC Sample Adult codebook at printed pp.470 and 476 (https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/adult-codebook.pdf); the corresponding PDF printed variable names show MODFREQ_A and VIGFREQ_A, whereas the imported 2024 CSV has MODFREQW_A and VIGFREQW_A. This release-specific name difference should remain documented and not silently overwritten.

Never (94), extreme value (95), unable (96), refused (97), not ascertained (98), and unknown (99) are not literal weekly counts. Code 0 means less than once per week (not necessarily never). Both predictors are separately measured domains, but more work is needed to define a valid numeric outcome and non-mechanically derived binary outcome. No conversion has been implemented and no correlations calculated yet. **Await student approval** to apply the same four-category, temporary grouping as for strengthening.

## Approval for exploratory moderate/vigorous frequency grouping — 2026-11-19

Student explicitly approved an **in-memory, read-only** four-way grouping for **both** 2024 NHIS `MODFREQW_A` and `VIGFREQW_A`: code 94 = Never; code 0 = Less than weekly; codes 1–28 = At least weekly; codes 95–99 = Special response. Any unexpected code should be labeled `Other / undocumented`, never silently treated as zero. No original data changed and no new predictor/target or numerical imputation approved. Next: construct temporary vectors, verify counts against source frequencies and confirm each contains 32,629 observations. Only then consider converting valid categories into a binary participation indicator for an exploratory correlation screen, keeping special responses separate.

## NHIS 2024 moderate/vigorous preliminary categorization — approved 2026-11-19

The student explicitly approved applying the **same temporary, in-memory four-category mapping** to each of `MODFREQW_A` and `VIGFREQW_A`, independently:

| Source values | Preliminary category |
|---|---|
| 94 | Never |
| 0 | Less than once per week |
| 1–28 | At least weekly |
| 95–99 | Special responses (source codes preserved individually in raw data) |

No records are to be dropped or rewritten in `nhis_raw`. These groups are for provisional descriptive/feasibility screening, not a finalized treatment of missingness or numeric frequency. In particular, category `0` means less than weekly, **not exactly zero** sessions. The next read-only code step creates two vectors in memory and confirms category counts sum to the 2024 sample n=32,629 before considering correlation. An independent numerical and binary prediction target, and treatment of special codes, still need student approval before modeling.

## 2024 NHIS aerobic category count verification — 2026-11-19

The student ran the *approved in-memory* four-category recodes of `MODFREQW_A` and `VIGFREQW_A` and reported:

| Category | Moderate | Vigorous |
|---|---:|---:|
| At least weekly (original 1–28) | 21,435 | 9,357 |
| Less than weekly (original 0) | 1,192 | 1,891 |
| Never (original 94) | 8,786 | 20,179 |
| Special response (original 95–99) | 1,216 | 1,202 |
| **Total** | **32,629** | **32,629** |

Both totals reconcile exactly to the imported 2024 NHIS Sample Adult file, and they match the original-code frequency tables previously supplied. No unexpected `Other / undocumented` categories were observed. The student has *not* approved any additional 0/1 recode yet, no numeric correlation has been calculated, no rows removed, and the source dataset remains unchanged.

**Next proposed decision:** To screen the 2024 strengthening **binary** outcome against separately measured aerobic activity, define `1 = at least weekly`, `0 = less than weekly or never`, `NA = special response 95–99`, preserving source codes and reporting pairwise denominators. Ask student approval before creating these temporary indicators. This is an independent binary target screen, not the full two-target or survey-weighted viability check.

## NHIS strengthening 2+ weekly binary target approved — November 19, 2026

The student explicitly approved a **candidate binary outcome** defined from the 2024 `STRFREQW_A` source field:

| Input code | Proposed binary outcome | Descriptive meaning retained separately |
|---|---|---|
| 94 | 0 | Never |
| 0 | 0 | Less than weekly |
| 1 | 0 | Once weekly |
| 2–28 | 1 | At least twice weekly |
| 95–99 | `NA` for this model | Extreme / unable / refused / not ascertained / don't know kept distinct in original data |

This preserves the distinction between **never** and **infrequent** activity for descriptive comparisons. The 0/1 outcome answers specifically whether the respondent reported *at least twice-weekly* strengthening, **not whether they do strength training at all**. For a correct group count, expected from previously verified 2024 source frequencies (not yet run as a new R check): yes **9,813** (=11,757 numeric 1–28 minus code 1 count 1,944); no **21,697** (=18,783 never + 970 less-than-weekly + 1,944 once weekly); missing **1,119** (special 95–99); total **32,629**. Counts must be verified against the student's actual R output. Do not use the numeric frequency codes 94–99 as ordinary exercise counts. No data changed or removed and no regression fit.

## 2024 NHIS 2+ times/week strength target — actual R validation (2026-11-19)

After explicit student approval of the source-code mapping, the student created an in-memory integer vector `strength_twice_weekly` from `nhis_raw$STRFREQW_A` without modifying source data. Observed `table(strength_twice_weekly, useNA="ifany")`: `0=21,697`, `1=9,813`, `NA=1,119`, **total=32,629**. These match the independently predicted counts derived from the original source-code frequency table. Valid binary response count = **31,510**; yes fraction among valid = **9,813 / 31,510 = 31.1%** (unweighted). `0` means fewer than two strengthening sessions weekly, not never; special codes 95–99 remain separately identified in source data and missing only in this temporary binary indicator. No rows deleted, no correlation computed, no final dataset selected.

Next request student approval to define separately measured moderate/vigorous activity binary indicators for the **preliminary independent predictor correlation screen**, with clear thresholds, excluding each variable's 95–99 codes from its own indicator. The NHIS numeric regression target is still unselected.

## Preliminary 2024 NHIS moderate/vigorous binary predictor coding approved — 2026-11-19

Student explicitly approved creating **temporary in-memory** binary indicators for separately measured moderate and vigorous aerobic activity as candidate explanatory variables for the already approved binary outcome `strength_twice_weekly`:

| Raw MODFREQW_A or VIGFREQW_A code | Predictor value | Meaning |
|---|---|---|
| 1–28 | 1 | Aerobic activity at least once weekly |
| 0, 94 | 0 | Less than once weekly or never |
| 95–99 | NA | Nonstandard / special response; do not assign zero |

This coding applies independently to the moderate and vigorous fields; the underlying source columns and NHIS ZIP files remain intact. For a **binary indicator**, 0 consistently means not meeting a weekly threshold and does not imply never participating. The binary strength target continues to indicate strength training at least **twice** weekly and uses independently collected strengthening responses. No predictors have been definitively selected; correlations still pending. Correlation results must display **pairwise complete-case n** and be compared with the assignment's approximate `|r| >= 0.20` guideline, without attributing causality. This test does not establish suitability of the second numeric target.

## 2024 NHIS preliminary binary target correlation screen — 2026-11-19

Student ran the approved temporary in-memory binary coding for `MODFREQW_A` and `VIGFREQW_A`: 1 = activity at least weekly (codes 1–28); 0 = less than weekly or never (codes 0 or 94); NA = special 95–99. Target is `strength_twice_weekly`: 1 for strengthening code 2–28; 0 for strengthening codes 0/1/94; NA for strengthening codes 95–99.

| Predictor | Complete-pair n | Pearson r with twice-weekly strengthening | Meets approximate |r| ≥ 0.20? |
|---|---:|---:|---|
| Moderate aerobic activity at least weekly | 31,238 | +0.3486380 | Yes |
| Vigorous aerobic activity at least weekly | 31,315 | +0.4517252 | Yes |

Both correlations **exceed the numerical threshold** for the preliminary binary target and relate independently measured survey domains, rather than a recode of the target itself. These are unweighted cross-sectional associations; no causal inference, membership demand, or retention benefit is established. This does NOT complete the full dataset scorecard: the required separate numeric target, its substantive predictors, year harmonization, survey weighting, and data dictionary/variable screening remain pending.

Student supplied the final correlation table but not the two intermediate predictor-count tables from the same command. Source frequencies imply expected MOD binary counts 0=9,978;1=21,435;NA=1,216, and VIG counts 0=22,070;1=9,357;NA=1,202; verify actual objects in R before treating predictor coding as fully audited.

## 2024 NHIS aerobic binary predictor counts verified — 2026-11-19

Student supplied an explicit post-approval check of in-memory vectors `moderate_weekly` and `vigorous_weekly`:

| Binary code | Moderate aerobic activity | Vigorous aerobic activity |
|---|---:|---:|
| 0 = less than weekly / never | 9,978 | 22,070 |
| 1 = at least weekly | 21,435 | 9,357 |
| NA = original special response 95–99 | 1,216 | 1,202 |
| **Total** | **32,629** | **32,629** |

All counts exactly match the independent expectations from previously verified 2024 source-code frequencies. This completes the binary *predictor construction* count checkpoint. Previously observed pairwise correlations with the approved preliminary binary strengthening twice-weekly target remain **r=+0.3486380** (moderate, n=31,238) and **r=+0.4517252** (vigorous, n=31,315), exceeding the professor's approximate absolute 0.20 threshold. The required separate numeric regression target and its correlations remain untested. No original data overwritten, cleaned, merged, or dropped.

Next: inspect documented candidate **numeric outcome variables** and their special-value coding in the 2024 adult file before choosing a numeric target. Do not pick a variable based solely on high correlation, or use variables that are merely transformations of an identical binary target.

## 2024 NHIS duration screening of candidate numeric targets — 2026-11-19

Student ran read-only `check_minutes()` on 2024 `MODMIN_A` and `VIGMIN_A`:

| Category | MODMIN_A | VIGMIN_A |
|---|---:|---:|
| Valid coded minutes 1–720 | 22,687 | 11,265 |
| 996 Extreme | 12 | 3 |
| 997 Refused | 5 | 1 |
| 998 Not ascertained | 6 | 2 |
| 999 Don't know | 87 | 41 |
| NA / not in question universe | 9,832 | 21,317 |
| **Total** | **32,629** | **32,629** |

All counts match the official 2024 CDC NHIS Sample Adult Codebook, **p. 473 (MODMIN_A)** and **p. 479 (VIGMIN_A)**: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/adult-codebook.pdf. These variables measure **reported duration of leisure-time moderate/vigorous physical activity in minutes**, standardized from source duration units; their question universe consists of respondents who do the corresponding activity. These are **not measures of total weekly minutes**. The substantial `NA` counts primarily reflect restricted survey question universes (not necessarily file corruption), which matter for a descriptive or regression population definition.

Still no **numeric target** selected, no 0.20 screen for this target, and no automatic recoding or exclusions approved. Next: read-only `summary()` of observed valid-duration values (1–720) for each variable, keeping originals untouched. If selecting an outcome later, explicitly define population, denominator and any handling of never/nonresponse.

## 2024 NHIS valid moderate/vigorous activity duration summaries — 2026-11-19

Student supplied read-only `summary(...[... %in% 1:720])` for the two activity duration candidate targets:

| Statistic | MODMIN_A | VIGMIN_A |
|---|---:|---:|
| Valid responses (verified previously) | 22,687 | 11,265 |
| Minimum (minutes per reported activity) | 1 | 1 |
| Q1 (minutes) | 30 | 30 |
| Median (minutes) | 45 | 45 |
| Mean (minutes) | 60.40 | 57.89 |
| Q3 (minutes) | 60 | 60 |
| Maximum (minutes) | 720 | 720 |

Interpretation: Both have identical 30–60 minute interquartile ranges and 45-minute medians, with mean greater than median (suggesting a right tail); maximum 720 is unusually high and merits checking its frequency/sensitivity, but is inside the CDC's ordinary 1–720 duration range, not automatically a missing code. These are **minutes of a moderate/vigorous activity episode**, not total weekly activity minutes. Duration questions apply to eligible respondents who do that activity; unusable special codes and out-of-universe values were excluded **only from these read-only summaries**. No outcome selected and no numeric correlation computed. Potential candidate: `MODMIN_A` provides more than twice the usable cases, but relevance and correlation with independent predictors must still be assessed.

## 2024 NHIS numeric duration target correlation screen — 2026-11-19

Student executed the read-only `check_duration_correlation()` test on the approved numeric **candidate** outcomes `MODMIN_A` and `VIGMIN_A` (minutes per reported exercise bout), retaining source values only in 1:720 for each outcome and pairwise-complete responses of binary independently measured predictors:

| Numeric candidate | Predictor | Pairwise valid n | Pearson r | |r| >= 0.20? |
|---|---|---:|---:|---|
| MODMIN_A | vigorous_weekly (vigorous exercise >=1/week) | 22,518 | +0.056 | No |
| MODMIN_A | strength_twice_weekly (strength >=2/week) | 22,550 | -0.015 | No |
| VIGMIN_A | moderate_weekly (moderate exercise >=1/week) | 11,174 | -0.065 | No |
| VIGMIN_A | strength_twice_weekly (strength >=2/week) | 11,204 | -0.053 | No |

**Assessment:** The numeric target criterion has **not** been met for either duration variable *using the two predictors screened for each*. The data source as a whole is **not yet rejected**: duration against the *other duration* and age has not been screened, nor alternative numeric outcomes. Low correlations of duration with binary weekly activity indicators should not be generalized to all exercise behavior. The existing binary strength target still passes its own earlier screen with aerobic indicators (r=.349 and .452). No model selected or fit; no raw data modified. Next: screen MODMIN_A and VIGMIN_A against one another and independently measured recorded age using pairwise valid values; document all sample sizes and any outcome-eligibility restrictions.

## 2024 NHIS two-duration numeric correlation — 2026-11-19

Student ran `valid_both <- nhis_raw$MODMIN_A %in% 1:720 & nhis_raw$VIGMIN_A %in% 1:720`, and checked `sum(valid_both)` and `cor(nhis_raw$MODMIN_A[valid_both], nhis_raw$VIGMIN_A[valid_both])`.

**Observed:** `n = 10,687` with valid values for both exercise duration variables, Pearson `r = +0.3297101`. This meets the assignment's approximate `|r| >= 0.20` numeric target threshold for a candidate target of either `MODMIN_A` or `VIGMIN_A`, with the other as a separately recorded duration variable. In a hypothetical *simple* linear regression with one duration predictor among these respondents, `r^2 ≈ 0.1087` (10.9%), not a fitted multivariable model.

**Important limitations:** This is a conditional sample of respondents reporting both types of exercise duration, not all adult respondents. These duration variables are measured in the same survey and the prediction moment has not been specified, so avoid claims of a prospective forecast or causal relationship. The 720-minute high values could influence Pearson's correlation; the required outlier/association verification plot and sensitivity check are still pending. No regression model fitted, no source data changed or removed, no final numeric target selected. The binary target separately passed its preliminary correlation screen with moderate/vigorous activity indicators. The 2020/2022/2024 harmonization remains a proposal, not a completed dataset.

## NHIS 2024 duration correlation upper-tail sensitivity check — 2026-11-19

Student ran read-only R code calculating `cor(MODMIN_A, VIGMIN_A)` among valid paired duration responses, then temporarily retained observations with **both** durations at or below their respective 99th-percentile thresholds.

| Test | Observations | Pearson correlation |
|---|---:|---:|
| Original paired valid duration observations | 10,687 | +0.330 (earlier unrounded: +0.3297101) |
| At/below both individual 99th percentiles | 10,535 | +0.339 |

**152** of the original 10,687 paired observations (about 1.42%) were outside at least one upper percentile cutoff; excluding the union of two upper tails need not exclude exactly 1%. The correlation remained above the course's approximate |r| >= 0.20 benchmark and changed by just +0.009. This supports robustness *to this particular upper-tail trimming* but does not prove absence of all influential observations or guarantee predictive performance. The target remains a duration observed among participants with valid reports, not overall exercise minutes or gym retention. Original raw data unchanged; the trim is sensitivity only and not an approved cleaning step. A report-quality scatterplot/group averages with source counts remain to be addressed during full EDA.

Next planned workflow: download and inspect **2020 NHIS** data as already approved, then check its strength-training coding and year-specific comparability before any append/harmonization.

## 2020 NHIS source ZIP manifest — 2026-11-19

User ran `unzip("data/raw/nhis/adult20csv.zip", list=TRUE)` and reported a **single archived member**: `adult20.csv`, uncompressed length **30,453,241 bytes**, ZIP entry timestamp **2022-08-12 13:45**. No README or codebook was bundled in this ZIP. Archive inspection was read-only and no CSV has yet been imported. CDC's official 2020 NHIS release page reports a revised Sample Adult Interview file released in **September 2022**, consistent with the ZIP entry's 2022 timestamp, but the timestamp alone does not prove release identity or file integrity. Source: https://www.cdc.gov/nchs/nhis/documentation/2020-nhis.html . The official 2020 Sample Adult codebook URL is https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2020/Adult-codebook.pdf and is needed to verify the revised variables and codes. Next student action is to download this codebook and store alongside the 2020 ZIP with a distinct year-label filename, preserving an unaltered reference copy.

## 2020/2022/2024 NHIS source file availability — 2026-11-19

Student ran `list.files("data/raw/nhis")` and verified the local source folder contains six files:

- `Adult-codebook '20.pdf` (locally year-labeled 2020 codebook)
- `adult-codebook '22.pdf` (locally year-labeled 2022 codebook)
- `Adult-codebook '24.pdf` (locally year-labeled 2024 codebook)
- `adult20csv.zip`
- `adult22csv.zip`
- `adult24csv.zip`

These are the student's verified filenames; capitalization and single quotes matter if referenced in future scripts. Files being present does not alone validate their content or checksums. Already-verified 2020 ZIP member is `adult20.csv` (30,453,241 uncompressed bytes). Next: read-only base R import of `adult20.csv` within its ZIP and `dim()` check against the publisher's 31,568 sample-adult rows. No datasets have been appended or raw contents modified.

## 2020 NHIS Sample Adult import verified — 2026-11-19

Student successfully imported `adult20.csv` directly from the unchanged `data/raw/nhis/adult20csv.zip` archive with base R `read.csv()` and reported `dim(nhis20_raw)` = **31,568 rows × 617 columns**. This matches the official published 2020 Sample Adult row count; column count is as observed in the import. Already verified: 2022 `nhis22_raw` = **27,651 × 637** and 2024 `nhis_raw` = **32,629 × 630**. If appended after full compatibility and scope checks, the **potential combined original sample size would be 91,848** (31,568 + 27,651 + 32,629), subject to the final harmonization plan. No appending, harmonization, row deletion, or edits to raw files have occurred. Next: check presence of `SEX_A`, `AGEP_A`, and `STRFREQW_A` in all three years before inspecting 2020 source-code frequencies against its codebook.

## 2020/2022/2024 NHIS core-variable presence verified — 2026-11-19

Student ran a read-only `sapply()` test of `c("SEX_A","AGEP_A","STRFREQW_A") %in% names(...)` on `nhis20_raw`, `nhis22_raw`, and `nhis_raw`. All nine tests returned **TRUE**. All three raw datasets remain unmodified and uncombined, with published row totals 31,568 (2020), 27,651 (2022), and 32,629 (2024), summing to **91,848**. Same column names do not by themselves establish comparability.

Additional source verification: CDC revised 2020 Sample Adult codebook (document version August 15, 2022) describes `STRFREQW_A` as strength-training frequency in times/week and publishes code totals **0=835; 1–28=11,110; 94=18,580; 95=54; 96=227; 97=21; 98=653; 99=88** (n=31,568). Source: https://ftp.cdc.gov/pub/health_statistics/nchs/dataset_documentation/NHIS/2020/Adult-codebook.pdf (printed p.479). Next read-only step is to check the imported 2020 raw-code distribution against these counts; after that, inspect sex/age coding and weighted trend compatibility. No 2020 recodes or final dataset appends approved yet.

## 2020 NHIS strengthening frequency verified from student raw-code table — 2026-11-19

Student supplied `table(nhis20_raw$STRFREQW_A, useNA="ifany")` with counts for all present values. Summed counts by published response class:

| Source code(s) | Meaning | Student observed count | Percent of all 31,568 (unweighted) |
|---|---|---:|---:|
| 0 | Less than once per week | 835 | 2.6% |
| 1–28 | Once weekly or more | 11,110 | 35.2% |
| 94 | Never | 18,580 | 58.9% |
| 95–99 | Extreme/Unable/Refused/Not ascertained/Don't know | 1,043 | 3.3% |
| **Total** | | **31,568** | **100.0%** |

Detailed special codes: 95=54; 96=227; 97=21; 98=653; 99=88. Counts reconcile and match previously noted CDC 2020 codebook frequencies. For the previously approved candidate target **strength ≥2 times weekly**, the observed 2020 code counts imply 9,345 "yes" (2–28), 21,180 "no" (0,1,94), and 1,043 special/unknown. This derived count has **not yet been independently verified by a 2020 R recode**. The 2020/2022/2024 response codes appear consistent at this level, but exact question wording, age/sex distributions, survey weights, and year harmonization remain unverified. These are raw sample counts, not weighted national trends. No raw source modified or data appended.

## 2020 NHIS demographic code preliminary check — 2026-11-19

Student's read-only 2020 `SEX_A` frequencies: **1=14,521; 2=17,045; 7=1; 9=1** (n=31,568), matching official 2020 Sample Adult codebook (p.19). `tail(sort(unique(nhis20_raw$AGEP_A)),12)` returned **76,77,78,79,80,81,82,83,84,85,97,99**. Official CDC revised 2020 Sample Adult codebook, p.17 (https://ftp.cdc.gov/pub/health_statistics/nchs/dataset_documentation/NHIS/2020/Adult-codebook.pdf) defines `AGEP_A` as age top-coded: **18–84** actual ages (published count 30,315), **85** = ages 85+ (1,183), **97** = refused (63), **98** = not ascertained (0), **99** = don't know (7). These are **source-published expected counts**, not yet verified against user's 2020 age frequency table. Never interpret code 99 as a respondent aged 99.

Next read-only check: explicit tabulation of `AGEP_A` values 85/97/98/99 in `nhis20_raw`. The user's prior decision for 2024 age handling is a proposed harmonized rule, not automatically applied to 2020 until the codes match and a harmonization plan is approved. No raw source changed.

## 2020 NHIS special and top-coded ages independently verified — 2026-11-19

The student ran a **read-only** table of `nhis20_raw$AGEP_A` codes 85, 97, 98 and 99 using `factor(..., levels=c(85,97,98,99))` and reported **85 = 1,183; 97 = 63; 98 = 0; 99 = 7**. These exactly match the official 2020 CDC Sample Adult codebook counts checked in the prior step.

- `85`: age 85 years or older (**valid top-coded age**, not an unknown response).
- `97`: refused (63).
- `98`: not ascertained (0).
- `99`: don't know (7).
- Exactly **70** of the 31,568 original respondent rows have unavailable age (97/99); **31,498** have a usable age code of 18–85, including the top-coded age-85 category.

This completes the **2020 age-code frequency verification**, not the whole cross-year comparability test. No R recoding, original-file editing, or harmonization was performed. Next is to inspect the corresponding 2022 sex/age code distributions.

## 2022 NHIS sex and age special-code frequency reconciliation — 2026-11-19

Student provided read-only `table(nhis22_raw$SEX_A, useNA="ifany")`: male (1) **12,598**; female (2) **15,050**; refused (7) **1**; don't know (9) **2**; total **27,651**. These exactly match the official 2022 CDC Sample Adult codebook's SEX_A table.

Student also provided a read-only `AGEP_A` special-code frequency table: **85=1,002** (valid top-coded 85+), **97=59** (refused), **98=0** (not ascertained), **99=5** (don't know). These exactly match the 2022 CDC Sample Adult codebook's AGEP_A table. Hence unknown-age n=**64** (59+5), valid age-code n=**27,587** (27,651−64) including 85+.

Source: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2022/Adult-codebook.pdf (SEX_A and AGEP_A tables, pages 17–18). Survey source code values are now cross-checked for all three years 2020, 2022 and 2024; the codes' agreement does not establish identical survey wording or year-to-year weights. No raw data altered, no appended file created.

Next verification: confirm design-weight fields WTFA_A, PSTRAT and PPSU exist in all three survey-year datasets. These are relevant for survey-weighted descriptive trends and nationally representative inferences, though the course's required exploratory Pearson correlation screen was unweighted.

## NHIS three-year survey-design column presence — 2026-11-19

Student ran an in-memory, read-only check that `WTFA_A` (Sample Adult final weight), `PSTRAT` (public-use stratum), and `PPSU` (public-use PSU) are present in each of `nhis20_raw` (2020), `nhis22_raw` (2022) and `nhis_raw` (2024). **All nine tests returned TRUE.** This establishes names only—not valid positive weight values or correct combined survey design. Survey-weighted proportions will require applying the proper within-year weights; a pooled design must explicitly address survey-year-specific stratum/PSU labels and weighting. Next do read-only weight-missing/positive, stratum/PSU-missing and distinct-count checks on all years. No changes, append, or modeling performed.

## 2020/2022/2024 NHIS survey weight and design-value audit — 2026-11-19

Student supplied R read-only `check_survey_design` output:

| Year | Rows | Missing WTFA_A | Nonpositive WTFA_A | Missing PSTRAT | Missing PPSU | Distinct PSTRAT codes | Distinct PPSU codes |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 31,568 | 0 | 0 | 0 | 0 | 52 | 110 |
| 2022 | 27,651 | 0 | 0 | 0 | 0 | 52 | 104 |
| 2024 | 32,629 | 0 | 0 | 0 | 0 | 52 | 108 |

No missing or nonpositive weights and no missing stratum/PSU codes were found. The distinct `PPSU` count is the count of *code values overall*, not necessarily the number of unique sampling units across all strata or all years. This screen does **not** validate combined-year weights or survey design. When combining years, identify strata and PSUs nested by survey year as appropriate; verify against the NCHS methodological guidance before population-level inference. No rows filtered or altered; original ZIPs untouched.

**Next read-only check**: verify common availability of candidate numeric outcomes `MODMIN_A`, `VIGMIN_A`, separate aerobic frequencies `MODFREQW_A`, `VIGFREQW_A`, and the already confirmed strengthening outcome `STRFREQW_A` across 2020/2022/2024. Presence alone does not prove coding consistency.

## 2020/2022/2024 NHIS duration-code audit verified — 2026-11-19

Student ran `check_duration_codes()` across `MODMIN_A` and `VIGMIN_A` for the three raw annual Sample Adult files and supplied the following full read-only results.

| Duration variable | Valid 1–720 | 996 extreme | 997 refused | 998 not ascertained | 999 don't know | NA | Other codes | Row sum |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| MODMIN_A 2020 | 21,982 | 22 | 3 | 8 | 109 | 9,444 | 0 | 31,568 |
| VIGMIN_A 2020 | 10,779 | 19 | 0 | 2 | 40 | 20,728 | 0 | 31,568 |
| MODMIN_A 2022 | 18,868 | 4 | 1 | 3 | 80 | 8,695 | 0 | 27,651 |
| VIGMIN_A 2022 | 9,464 | 3 | 2 | 1 | 39 | 18,142 | 0 | 27,651 |
| MODMIN_A 2024 | 22,687 | 12 | 5 | 6 | 87 | 9,832 | 0 | 32,629 |
| VIGMIN_A 2024 | 11,265 | 3 | 1 | 2 | 41 | 21,317 | 0 | 32,629 |
| **Valid duration responses, sum over years** | **Moderate 63,537; Vigorous 31,508** | | | | | | | |

The six row sums reconcile exactly to 31,568, 27,651, and 32,629, respectively. No numeric codes outside the source-documented 1–720 or 996–999 categories were observed. A substantial number of NA values remain because duration is asked for only part of the survey question universe; not every NA necessarily represents an error or participant who did zero activity. Totals across years count survey observations, not repeated measurements of the same individuals. This demonstrates preliminary coding compatibility only; questionnaire wording, study population, weighting, and other fields still require verification. Raw files remain unchanged; no rows removed and no year append executed.

**Next:** Check the moderate and vigorous **frequency** variables (`MODFREQW_A`/`VIGFREQW_A`) across 2020 and 2022 using a compact raw-code screen, since 2024 was already audited. Never treat source codes 94–99 as literal exercise frequencies.

## 2020 and 2022 NHIS aerobic frequency code screen — 2026-11-19

Student supplied the read-only output of `check_frequency_codes()` for the original `MODFREQW_A` and `VIGFREQW_A` columns.

| Year / measure | 0: less than weekly | 1–28: at least weekly | 94: never | 95–99: special | Missing NA | Other codes | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 moderate | 992 | 20,986 | 8,477 | 1,113 | 0 | 0 | **31,568** |
| 2020 vigorous | 1,678 | 9,105 | 19,632 | 1,153 | 0 | 0 | **31,568** |
| 2022 moderate | 928 | 17,915 | 7,669 | 1,139 | 0 | 0 | **27,651** |
| 2022 vigorous | 1,536 | 7,925 | 17,044 | 1,146 | 0 | 0 | **27,651** |

Each four-category sum exactly matches that year's original sample size, with **zero** missing raw frequency values and **zero** undocumented frequency codes. Prior 2024 codes were audited separately (2024 moderate: 1,192 / 21,435 / 8,786 / 1,216; 2024 vigorous: 1,891 / 9,357 / 20,179 / 1,202).

**Interpretation:** The *observed coding structure* is consistent across all three years for strength, moderate, and vigorous frequency, and for moderate/vigorous duration. This does **not yet demonstrate** exact question wording, survey design comparability, year-specific weight treatment, or final model relevance. None of these descriptive summaries are survey-weighted national trends. The three raw annual dataframes have not been appended or altered.

**Pending harmonization plan approval:** narrow to common relevant source columns (sex, age, activity frequencies, durations, WTFA_A, PSTRAT, PPSU), preserve source code values, add survey year and unique within-year row identifier, derive only approved in-memory age and activity group indicators, document all missingness and programmatic transformations, compare source versus appended row totals, and ensure survey year-specific PSU/stratum handling. Check questionnaire wording and any required other numeric/categorical predictors before writing final processing scripts.

## Three-year NHIS column storage-type audit — 2026-11-19

Student reported the read-only R `type_check` for 2020, 2022, and 2024 on 10 proposed common columns. All 10 matched across all three imports:

| Variables | Class in 2020, 2022, and 2024 |
|---|---|
| `SEX_A`, `AGEP_A`, `STRFREQW_A`, `MODFREQW_A`, `VIGFREQW_A`, `MODMIN_A`, `VIGMIN_A`, `PSTRAT`, `PPSU` | `integer` |
| `WTFA_A` | `numeric` |

This verifies **30 of 30 class checks**, meaning no initial coercion is needed solely to stack these fields. It does not establish complete definition or question wording equivalence or correct joint survey design. No data appended, recoded or saved. Proposed provisional harmonization is to preserve these ten untouched input columns plus `SurveyYear` and a row-in-year audit key, with all code changes implemented in an approved numbered script to data/processed; do **not** run until question wording and data choices are approved.

## Provisional harmonization approved, not executed — November 19, 2026

Student approved the *structure* for a narrow NHIS 2020/2022/2024 append: all **91,848** source observations retained, 10 verified source fields, survey-year value, source-row audit key, and previously approved derived response/age groups kept separate. Raw data must remain unchanged. The CDC's documentation identifies the Sample Adult Interview file as suitable for trend analyses, while special 2020 COVID-era collection could affect comparability (https://www.cdc.gov/nchs/nhis/documentation/2020-nhis.html). CDC codebooks include `SRVY_YR`, so inspect its presence and values before creating a second year column. Do not simply concatenate the 52 PSTRAT codes and PPSU codes across years as if they uniquely identify sampling units. Source documentation, year-specific weights, age-band confirmation, meaningful outcome descriptions, and explicit approval remain prerequisites for producing a combined file.

## Three-year survey-year identifier verification — 2026-11-19

Student ran the read-only `year_check` to inspect `SRVY_YR` in the three imported NHIS Sample Adult objects. Observed distinct values: `nhis20_raw`: only **2020**; `nhis22_raw`: only **2022**; `nhis_raw`: only **2024**. All three datasets contain this field and it matches the archive year. Therefore **reuse the original `SRVY_YR`** instead of creating a redundant year column. Presence/distinct-year checks do not establish respondent identifiers or the validity of pooling survey-design IDs. No rows combined or modified.

Next: inspect whether `HHX` (public-use household identifier) exists, is nonmissing, and uniquely identifies one Sample Adult row within each survey year; if not, plan a separate reproducible year-specific row key. Never assume `HHX` is unique across years.

## Sample Adult HHX uniqueness verified, each year — 2026-11-19

Student ran a read-only `check_id()` on `HHX` in imported 2020, 2022, and 2024 Sample Adult data. Each annual file has exactly one household identifier per observed Sample Adult record and no missing IDs:

| Year | Rows | Missing HHX | Duplicated HHX within year |
|---|---:|---:|---:|
| 2020 | 31,568 | 0 | 0 |
| 2022 | 27,651 | 0 | 0 |
| 2024 | 32,629 | 0 | 0 |

The official CDC Adult codebook describes `HHX` as a randomly assigned household number unique to a household. The IPUMS NHIS documentation clarifies that it is only uniquely identifiable **across surveys when combined with year**. Sources: https://ftp.cdc.gov/pub/health_statistics/nchs/dataset_documentation/NHIS/2024/Adult-codebook.pdf and https://nhis.ipums.org/nhis-action/variables/HHX . Hence use `SRVY_YR + HHX` as the provisional combined Sample Adult record key. This preserves the original HHX strings, including possible leading characters/zeros, instead of converting them to numeric. No 91,848-row append or processed file was created. Next verify that HHX is imported as character in all three years before implementing a combined key.

## HHX storage-class validation — 2026-11-19

Student ran the read-only `sapply(..., function(data) class(data$HHX)[1])` on the three raw Sample Adult objects. Observed `HHX` class **character** for **2020, 2022, and 2024**. With the prior within-year checks (0 missing, 0 duplicated in each year), these results support retaining `HHX` as text without coercion. No leading-zero loss should be introduced by the proposed processing script. A composite `SRVY_YR + HHX` key is proposed, but its global uniqueness has not yet been checked directly. No raw data or combined dataset modified.

Next read-only check: create *only a temporary vector* containing year-qualified HHX strings across the three objects and verify its length, missing values and duplicates. This is not a dataset append or approval of final harmonization.

## Cross-year identifier verification — 2026-11-19

Student supplied a read-only R check of composite identifiers formed by `paste(SRVY_YR, HHX, sep="_")` and concatenated across the three annual datasets:

| Audit test | Student result |
|---|---:|
| Total composite identifiers | **91,848** |
| Missing identifiers | **0** |
| Duplicated composite identifiers | **0** |

This confirms unique nonmissing survey-year-qualified identifiers in the proposed three-year population. This is a temporary vector, not a saved row-bound dataset. The original HHX values are stored as character in each year, and SRVY_YR matches the source year.

**Source comparability review:** CDC public-use NHIS 2020, 2022 and 2024 Sample Adult codebooks show the same core question about frequency of leisure-time physical activity specifically intended to strengthen muscles (examples include sit-ups, push-ups and lifting weights). Frequency recode values were independently checked in R against annual codebooks. 2020 had pandemic-era collection changes and annual survey designs should not be conflated; maintain year-specific estimates, and distinguish national population survey data from private health-club records. Original CDC sources: https://ftp.cdc.gov/pub/health_statistics/nchs/dataset_documentation/NHIS/2020/Adult-codebook.pdf ; https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2022/adult-codebook.pdf ; https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/adult-codebook.pdf ; https://www.cdc.gov/nchs/nhis/documentation/2020-nhis.html .

**Awaiting authorization for execution:** Proposed script should select the 12 raw columns HHX, SRVY_YR, SEX_A, AGEP_A, STRFREQW_A, MODFREQW_A, VIGFREQW_A, MODMIN_A, VIGMIN_A, WTFA_A, PSTRAT, PPSU; append all 91,848 rows while preserving raw codes; verify per-year counts, uniqueness, and source frequency distributions; write to `data/processed` only after approval. Student has already approved the structure conditionally but has not explicitly approved executing the append.

## First NHIS harmonization script committed; local run pending — 2026-11-19

Following student's explicit approval to create and execute the initial append, created [`scripts/01_harmonize_nhis.R`](../scripts/01_harmonize_nhis.R). This pure-base-R script reads the original 2020, 2022, and 2024 adult CSV ZIP archives directly from local `data/raw/nhis/`, explicitly selects the 12 approved source columns, appends the 3 annual cross-sections without recoding or filtering, and checks **31,568 + 27,651 + 32,629 = 91,848** rows, `SRVY_YR`-by-`HHX` composite key uniqueness, annual weight/design-field presence, exact field-by-field preservation, and exact RDS save/reload. It writes only to `data/processed/nhis_2020_2022_2024_combined.rds` and stops before overwriting that file if it already exists. This file is created only **after the user executes the script in their local RStudio**, not by GitHub. The assistant has **not run this script against the student's local ZIPs**, and the expected 91,848 combined rows remain unverified until the student supplies the console output. No dataset has been uploaded to the public GitHub repository; raw ZIPs remain local.

## First local script run and connection fix — 2026-11-19

Student ran `source("scripts/01_harmonize_nhis.R")`, which printed `Validated 2020: 31568 source rows` before aborting on `Error in close.connection(connection): invalid connection`. The CSV load and validation worked for 2020, but `read.csv` closed the unopened `unz` connection, and the function's `on.exit(close(connection))` tried to close it again. Corrected the committed GitHub R script with `unz(zip_path, csv_names[[1]], open = "r")`, so the script owns the opened connection. This is a connection-lifecycle error rather than evidence of bad survey records. **No append and no processed output occurred** before the failure. The student must re-download corrected script locally and rerun before claiming 2022/2024 validation or 91,848 processed rows.

## Successful first NHIS harmonization — student's actual RStudio output (2026-11-19)

Student re-ran locally the corrected `source("scripts/01_harmonize_nhis.R")` and supplied successful output:

```text
Validated 2020: 31568 source rows
Validated 2022: 27651 source rows
Validated 2024: 32629 source rows

PASS: NHIS append completed and verified
  SurveyYear Expected_Rows Observed_Rows
1       2020         31568         31568
2       2022         27651         27651
3       2024         32629         32629
Total_Rows: 91848
Duplicate_Year_HHX_IDs: 0
Selected_Columns: 12
Saved_To: data/processed/nhis_2020_2022_2024_combined.rds
Raw ZIP files unchanged; no filters, recodes, or imputation applied.
```

This is the **observed student's local program run**, not merely an expected or simulated result. The script also checked original selected values before/after append and verified reloaded RDS against the appended table. Exactly **91,848 rows × 12 original source columns** retained. File remains on student's Windows computer; the assistant cannot access those local RDS contents and has not uploaded it to public GitHub. There have been no row exclusions, categorical harmonization recodes, or model fits. NHIS remains a repeated-cross-section design, not a longitudinal individual panel. Weighted national prevalence should use the correct **within-year survey design** before interpretation; a pooled multi-year survey design/model requires separate deliberate decisions.

## Survey package verified and CDC design method reviewed — 2026-11-19

Student reported R `requireNamespace("survey", quietly=TRUE)` as `TRUE` and `packageVersion("survey")` as **4.5**. This follows successful Windows binary downloads from the Oregon State University CRAN HTTPS mirror; original cloud.r-project.org downloads had SSL errors. The official CDC *2024 NHIS Survey Description*, p. 46, explicitly gives the R survey design setup `svydesign(id=~PPSU, strata=~PSTRAT, nest=TRUE, weights=~WTFA_A, data=<data frame>)`, matching our planned annual 2024 construction. Source: https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Dataset_Documentation/NHIS/2024/srvydesc-508.pdf . Student's saved 91,848-row combined file is unchanged; next create and print the *2024 only* survey-design object. No survey-weighted participation estimates calculated or survey-derived model claims made yet.

## 2024 annual NHIS survey-design construction — 2026-11-30

Student supplied the actual RStudio output of `print(nhis24_design)` following construction using `survey::svydesign(ids = ~PPSU, strata = ~PSTRAT, weights = ~WTFA_A, nest = TRUE, data = subset(nhis_combined, SRVY_YR == 2024))` with survey package 4.5. Output: "Stratified 1 - level Cluster Sampling design (with replacement)" and "With (662) clusters." No error reported. This verifies successful object construction, not yet weighted prevalence or full variance-design validation. The 662 reported clusters are consistent with PSU codes nested in strata; the prior count of 108 distinct raw PPSU codes is not a count of distinct stratum/PSU pairs. Next verify observations, number of strata, unique stratum/PSU pairs, strata with a single PSU, and survey design degrees of freedom directly. No recoding, filtering of the saved combined file, or regression performed.

## 2024 annual NHIS survey-design validation — 2026-11-30

Student reported actual R output for the full 2024 annual design: 32,629 observations; 52 strata; 662 distinct stratum/PSU pairs; 0 single-PSU strata; minimum 5 and maximum 20 PSUs per stratum; survey design degrees of freedom 610 (662 - 52). These confirm the expected annual design structure. No full-design singleton strata observed; domain analyses may still need separate variance checks. No saved data modified and no weighted estimates calculated yet.

Next: use the previously student-approved preliminary binary definition for strength training at least twice weekly (STRFREQW_A 2–28 = 1; 0, 1, 94 = 0; 95–99 = excluded from this estimate). Compute the first 2024 annual weighted proportion among adults with valid responses using a temporary survey design variable and survey::svymean, and compare against the unweighted valid-response proportion. Code 96 (unable) remains excluded under the approved preliminary definition; this is a valid-response estimand, not necessarily the official all-adult guideline prevalence. Consider sensitivity to including unable as no before finalizing. No final model or saved recode authorized by this calculation.

## First 2024 survey-weighted strengthening estimate — 2026-11-30

Student supplied actual RStudio results from the validated annual survey design (survey 4.5), temporary binary variable strength_twice_weekly, and valid-response domain. Previously approved exploratory coding: STRFREQW_A 2–28 = 1; 0, 1, 94 = 0; 95–99 = NA. Results:

| Statistic | Observed result |
|---|---:|
| Valid responses | 31,510 |
| Excluded special responses | 1,119 |
| Unweighted percentage | 31.14249% |
| Survey-weighted percentage | 32.05542% |
| Standard error (percentage points) | 0.3950906 |
| 95% CI lower (%) | 31.27952 |
| 95% CI upper (%) | 32.83133 |
| Weighted minus unweighted (percentage points) | 0.91293 |

Method: survey::svymean on subset of the 2024 survey design with nonmissing temporary binary outcome; confidence interval from confint with survey::degf of the valid-response design. This is an exploratory valid-response estimate, not a claim of official all-adult prevalence. Code 96 (unable) is excluded under the approved definition, alongside extreme and nonresponse codes. The weighted/unweighted difference is descriptive, not a significance test. No saved data modified or final model fitted. Next: request student approval for a temporary sensitivity comparison including code 96 as below twice weekly while leaving all other special responses excluded. No final recode or overwrite authorized by this proposal. A numbered reproduction script for the weighted analysis still needs to be created after the definition is settled.

## Approved temporary code-96 sensitivity analysis — 2026-11-30

Student explicitly approved an exploratory comparison of two definitions of twice-weekly muscle-strengthening participation using the validated 2024 annual design. A retains the previously approved definition (2–28=1; 0,1,94=0; 95–99=NA). B differs only by treating 96 (unable) as 0; 95,97–99 remain NA. Expected valid counts A=31,510 and B=31,668 (158 additional records). Compare weighted proportions, unweighted proportions, standard errors, confidence intervals and percentage-point difference using temporary design objects and survey::svymean. No final recode, saved dataset change, model fit, or sensitivity result has been approved or observed yet. Code 96 treatment is an analytical assumption, not proof of exact exercise frequency or demand for programming.

## 2024 NHIS results recorded from RStudio, 2026-11-30

Outcome: reported muscle-strengthening activity at least twice per week. Annual design: WTFA_A weights, PSTRAT strata, PPSU clusters nested within strata. A counts codes 2–28 as meeting the threshold and 0, 1 and 94 as below it. B also counts 96 (unable) as below the threshold. The sex-specific estimates use A.

| Population and definition | Valid responses | Unweighted % | Weighted % | SE (percentage points) | 95% CI (%) |
|---|---:|---:|---:|---:|---:|
| All adults, A | 31,510 | 31.14249 | 32.05542 | 0.3950906 | 31.27952 to 32.83133 |
| All adults, B | 31,668 | 30.9871 | 31.9156 | 0.3934 | 31.1431 to 32.6882 |
| Women, A | 17,050 | — | 27.5612 | — | 26.6250 to 28.4974 |
| Men, A | 14,455 | — | 36.8163 | — | 35.7344 to 37.8983 |

Including code 96 added 158 respondents. The weighted difference B minus A was −0.1398007 percentage points. Women minus all adults under A was approximately −4.49 percentage points. The direct survey-weighted women-minus-men contrast was −9.2551 percentage points (95% CI −10.5587 to −7.9516). The two sex groups contributed 31,505 of the 31,510 valid A responses. Dashes mark statistics absent from the pasted subgroup output.

Next RStudio checkpoint: validate the separate 2020 and 2022 survey designs before calculating comparable annual estimates. The student requested completing the R analyses before drafting or discussing the report. Definition A remains the working definition.

## Annual design checks for 2020 and 2022, 2026-11-30

RStudio diagnostics from the separate annual survey designs:

| Year | Observations | Strata | Nested clusters | Single-PSU strata | Min PSUs per stratum | Max PSUs per stratum | Design df |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 31,568 | 52 | 624 | 0 | 4 | 19 | 572 |
| 2022 | 27,651 | 52 | 623 | 0 | 4 | 18 | 571 |

Both sample totals match the source files. The design degrees of freedom equal nested clusters minus strata in each year. Next checkpoint: compute separate annual all-adult valid-response estimates using Definition A. Previously audited frequency counts imply 9,345 of 30,525 valid responses meeting the threshold in 2020 and 7,932 of 26,553 in 2022. Survey-weighted results for these years are pending RStudio output.

## Annual all-adult estimates under Definition A, 2026-11-30

The student ran the annual survey-weighted calculation in RStudio. Both valid-response counts and both counts meeting the twice-weekly threshold match the previously audited raw frequencies.

| Year | Valid responses | Met threshold | Unweighted % | Weighted % | SE (percentage points) | 95% CI lower (%) | 95% CI upper (%) |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 30,525 | 9,345 | 30.6143 | 31.0876 | 0.4220 | 30.2586 | 31.9165 |
| 2022 | 26,553 | 7,932 | 29.8723 | 30.6356 | 0.4152 | 29.8202 | 31.4511 |

Each estimate uses its annual valid-response survey design and a confidence interval based on the design degrees of freedom. Next RStudio checkpoint: estimate the same outcome separately for women and men in each year.

## 2020 and 2022 strength-training estimates by sex, 2026-11-30

RStudio output for the annual Definition A valid-response designs, with women selected by SEX_A = 2 and men by SEX_A = 1.

| Year | Group | Valid responses | Met threshold | Unweighted % | Weighted % | SE (percentage points) | 95% CI lower (%) | 95% CI upper (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | Women | 16,481 | 4,432 | 26.8916 | 27.0569 | 0.5227 | 26.0302 | 28.0837 |
| 2020 | Men | 14,042 | 4,912 | 34.9808 | 35.4081 | 0.5666 | 34.2952 | 36.5211 |
| 2022 | Women | 14,477 | 3,808 | 26.3038 | 26.6284 | 0.4760 | 25.6935 | 27.5633 |
| 2022 | Men | 12,073 | 4,123 | 34.1506 | 34.8718 | 0.5604 | 33.7710 | 35.9726 |

The two groups account for 30,523 of 30,525 valid responses in 2020 and 26,550 of 26,553 in 2022. One respondent meeting the strength threshold in each year falls outside the two selected sex codes. The rounded weighted estimates imply women-minus-men differences of −8.3512 and −8.2434 percentage points, respectively. Direct design-based contrast intervals are pending.

## Annual women-minus-men contrasts verified in RStudio, 2026-11-30

| Survey year | Women minus men (percentage points) | 95% CI lower (pp) | 95% CI upper (pp) |
|---|---:|---:|---:|
| 2020 | −8.3512 | −9.7190 | −6.9834 |
| 2022 | −8.2434 | −9.4708 | −7.0160 |

The student used separate annual Definition A survey designs restricted to SEX_A codes 1 and 2. Each point estimate agrees with the difference between the corresponding weighted subgroup percentages at the displayed precision. Intervals are from the annual survey-weighted models. Next RStudio checkpoint: run the all-adult code-96 sensitivity calculation for both earlier years.

## All-adult code-96 sensitivity results for 2020 and 2022, 2026-11-30

Student-supplied RStudio output for Definition B, which includes respondents reporting “unable” (code 96) as below twice weekly.

| Year | Valid responses | Met threshold | Unweighted % | Weighted % | SE (pp) | 95% CI lower (%) | 95% CI upper (%) | B minus A (pp) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 30,752 | 9,345 | 30.3883 | 30.8905 | 0.4206 | 30.0643 | 31.7166 | −0.1971 |
| 2022 | 26,730 | 7,932 | 29.6745 | 30.4654 | 0.4153 | 29.6497 | 31.2810 | −0.1703 |

The denominators increased by 227 and 177, respectively, matching the audited code-96 counts. Both numerators match Definition A. Differences are taken directly from R's full-precision comparison. The 2024 sensitivity output is recorded above. Next RStudio checkpoint: estimate twice-weekly strengthening among women by year and provisional age band under working Definition A.

## Women’s twice-weekly strengthening by confirmed age group, 2026-11-30

The student reported that the business contact confirmed 45–54 and 55+ as the last two groups. All five analysis bands match the confirmed boundaries. The student ran the Definition A age-domain estimates within each annual survey design. Age code 85 is in 55+. Unknown ages are excluded from these rows.

| Year | Age group | Valid responses | Met threshold | Unweighted % | Weighted % | SE (pp) | 95% CI lower (%) | 95% CI upper (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 18–24 | 823 | 310 | 37.6671 | 37.5693 | 2.1688 | 33.3042 | 41.8343 |
| 2020 | 25–34 | 2160 | 787 | 36.4352 | 34.9198 | 1.2515 | 32.4610 | 37.3786 |
| 2020 | 35–44 | 2496 | 862 | 34.5353 | 31.0669 | 1.1189 | 28.8688 | 33.2650 |
| 2020 | 45–54 | 2335 | 661 | 28.3084 | 25.7591 | 1.1076 | 23.5832 | 27.9350 |
| 2020 | 55+ | 8625 | 1801 | 20.8812 | 19.4985 | 0.6356 | 18.2500 | 20.7470 |
| 2022 | 18–24 | 839 | 331 | 39.4517 | 38.5782 | 1.8517 | 34.9375 | 42.2188 |
| 2022 | 25–34 | 2028 | 666 | 32.8402 | 32.1073 | 1.2127 | 29.7249 | 34.4898 |
| 2022 | 35–44 | 2228 | 659 | 29.5781 | 28.2735 | 1.0676 | 26.1762 | 30.3707 |
| 2022 | 45–54 | 1982 | 549 | 27.6993 | 26.2784 | 1.1465 | 24.0261 | 28.5307 |
| 2022 | 55+ | 7362 | 1589 | 21.5838 | 20.4051 | 0.5485 | 19.3277 | 21.4825 |
| 2024 | 18–24 | 959 | 310 | 32.3253 | 30.9801 | 1.8007 | 27.4408 | 34.5195 |
| 2024 | 25–34 | 2368 | 814 | 34.3750 | 31.7877 | 1.0638 | 29.6983 | 33.8771 |
| 2024 | 35–44 | 2595 | 866 | 33.3719 | 32.1271 | 1.1601 | 29.8485 | 34.4057 |
| 2024 | 45–54 | 2291 | 695 | 30.3361 | 29.8257 | 1.1350 | 27.5964 | 32.0549 |
| 2024 | 55+ | 8812 | 1976 | 22.4240 | 22.0228 | 0.5537 | 20.9353 | 23.1103 |

All 15 unweighted percentages match the displayed counts to four decimals. Across age bands there were 16,439 valid responses in 2020, 14,439 in 2022 and 17,025 in 2024. Compared with the annual totals for women with a valid strength response, 42, 38 and 25, respectively, lacked a usable age. The 2024 counts for the two youngest groups matched the previously audited 959 and 2,368. Next RStudio checkpoint: equivalent estimates for men by year and age.

## Men's twice-weekly strengthening by confirmed age group, 2026-11-30

Student-supplied RStudio output for men with valid age and Definition A strength responses in each annual survey design.

| Year | Age group | Valid responses | Met threshold | Unweighted % | Weighted % | SE (pp) | 95% CI lower (%) | 95% CI upper (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 18–24 | 841 | 450 | 53.5077 | 52.0183 | 2.1937 | 47.7045 | 56.3321 |
| 2020 | 25–34 | 2050 | 987 | 48.1463 | 45.2657 | 1.4846 | 42.3491 | 48.1824 |
| 2020 | 35–44 | 2200 | 902 | 41.0000 | 38.3057 | 1.3095 | 35.7330 | 40.8784 |
| 2020 | 45–54 | 2127 | 744 | 34.9788 | 32.5091 | 1.2782 | 29.9980 | 35.0201 |
| 2020 | 55+ | 6803 | 1820 | 26.7529 | 24.8042 | 0.6232 | 23.5802 | 26.0283 |
| 2022 | 18–24 | 832 | 430 | 51.6827 | 49.6922 | 1.9518 | 45.8543 | 53.5301 |
| 2022 | 25–34 | 1822 | 851 | 46.7069 | 45.1489 | 1.3684 | 42.4605 | 47.8374 |
| 2022 | 35–44 | 1884 | 781 | 41.4544 | 39.2525 | 1.2569 | 36.7831 | 41.7218 |
| 2022 | 45–54 | 1733 | 595 | 34.3335 | 33.2706 | 1.2720 | 30.7714 | 35.7698 |
| 2022 | 55+ | 5783 | 1456 | 25.1772 | 23.8280 | 0.6854 | 22.4816 | 25.1743 |
| 2024 | 18–24 | 1001 | 520 | 51.9481 | 52.0672 | 1.8625 | 48.4064 | 55.7280 |
| 2024 | 25–34 | 2157 | 1042 | 48.3078 | 46.4204 | 1.3436 | 43.7811 | 49.0596 |
| 2024 | 35–44 | 2303 | 977 | 42.4229 | 40.3902 | 1.1509 | 38.1296 | 42.6507 |
| 2024 | 45–54 | 2012 | 747 | 37.1272 | 35.8425 | 1.3067 | 33.2758 | 38.4093 |
| 2024 | 55+ | 6965 | 1850 | 26.5614 | 26.0530 | 0.6807 | 24.7163 | 27.3898 |

All 15 unweighted percentages equal 100 times the displayed numerator divided by its denominator to four decimal places. Age-group totals are 14,021 of 14,042 valid male responses in 2020, 12,054 of 12,073 in 2022, and 14,438 of 14,455 in 2024. The differences of 21, 19 and 17 are valid strength responses without a usable age. Next RStudio checkpoint: calculate design-based women-minus-men differences and 95% intervals within each age group and year.

## Annual women-minus-men differences within age groups, 2026-11-30

Observed RStudio results from the annual Definition A age-domain survey models. Differences and pointwise 95% confidence limits are expressed in percentage points.

| Year | Age group | Women minus men | Lower 95% limit | Upper 95% limit |
|---|---|---:|---:|---:|
| 2020 | 18–24 | -14.4490 | -20.3775 | -8.5206 |
| 2020 | 25–34 | -10.3459 | -14.1336 | -6.5582 |
| 2020 | 35–44 | -7.2388 | -10.7037 | -3.7739 |
| 2020 | 45–54 | -6.7500 | -10.0249 | -3.4751 |
| 2020 | 55+ | -5.3057 | -6.9416 | -3.6699 |
| 2022 | 18–24 | -11.1140 | -16.2074 | -6.0206 |
| 2022 | 25–34 | -13.0416 | -16.6972 | -9.3860 |
| 2022 | 35–44 | -10.9790 | -14.1140 | -7.8441 |
| 2022 | 45–54 | -6.9922 | -10.2450 | -3.7394 |
| 2022 | 55+ | -3.4229 | -4.9383 | -1.9075 |
| 2024 | 18–24 | -21.0871 | -26.2234 | -15.9507 |
| 2024 | 25–34 | -14.6327 | -17.9704 | -11.2950 |
| 2024 | 35–44 | -8.2631 | -11.2219 | -5.3042 |
| 2024 | 45–54 | -6.0169 | -9.3354 | -2.6983 |
| 2024 | 55+ | -4.0302 | -5.6492 | -2.4112 |

All 15 point estimates agree within 0.0001 percentage points with the differences calculated from the four-decimal subgroup estimates, and each falls within its reported interval. Next RStudio checkpoint: save and verify the three age-group tables before proceeding to the predictor analysis.

## Age-group results saved in RStudio, 2026-11-30

The student reported successful read-back verification of `output/tables/nhis_age_results_2020_2022_2024.rds` under the local project root. R printed 15 rows in each named table: `women`, `men`, and `women_minus_men`. Next RStudio checkpoint: extend the all-adult unweighted binary predictor correlation screen to 2020 and 2022, using the known 2024 results as a reproduction check. Record pairwise-complete sample sizes with the correlations.

## Annual unweighted activity predictor screen, 2026-11-30

The student screened weekly moderate and vigorous activity separately against twice-weekly strengthening (Definition A). Each row uses respondents with valid responses for that pair.

| Year | Predictor (at least weekly) | Paired respondents | Pearson r |
|---|---|---:|---:|
| 2020 | Moderate activity | 30,262 | 0.3147249 |
| 2020 | Vigorous activity | 30,285 | 0.4482007 |
| 2022 | Moderate activity | 26,353 | 0.3378182 |
| 2022 | Vigorous activity | 26,402 | 0.4516722 |
| 2024 | Moderate activity | 31,238 | 0.3486380 |
| 2024 | Vigorous activity | 31,315 | 0.4517252 |

Both 2024 rows reproduce the earlier pair counts and correlations. All six absolute correlations exceed the course screening benchmark of approximately 0.20. Next RStudio checkpoint: screen the separately reported moderate and vigorous bout durations within each full annual sample, retaining respondents with 1–720 minutes for both fields.

## Annual exercise-duration correlations, 2026-11-30

Student-reported unweighted Pearson correlations between minutes per moderate activity session (MODMIN_A) and minutes per vigorous activity session (VIGMIN_A), among respondents with both durations in 1–720 minutes.

| Year | Valid pairs | Pearson r |
|---|---:|---:|
| 2020 | 10,120 | 0.3496862 |
| 2022 | 8,962 | 0.3853997 |
| 2024 | 10,687 | 0.3297101 |

The 2024 pair count and coefficient reproduce the earlier result. All three exceed the course's approximate absolute correlation benchmark of 0.20. Next checkpoint: calculate the unweighted correlations again after temporarily excluding paired records above either year-specific 99th-percentile duration cutoff.

## Annual duration upper-tail sensitivity, 2026-11-30

Student-supplied RStudio output. For each year's valid paired sample, the sensitivity calculation retained both session durations at or below their respective 99th percentiles. Counts removed are the differences between full and retained N.

| Year | Moderate cutoff (minutes) | Vigorous cutoff (minutes) | Full N | Retained N | Removed N | Full r | Retained r | Change in r |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 300 | 240.0 | 10,120 | 9,968 | 152 | 0.3497 | 0.3254 | −0.0243 |
| 2022 | 360 | 263.4 | 8,962 | 8,816 | 146 | 0.3854 | 0.3055 | −0.0799 |
| 2024 | 360 | 300.0 | 10,687 | 10,535 | 152 | 0.3297 | 0.3390 | +0.0093 |

The 2024 retained count and correlation reproduce the earlier sensitivity check. The largest absolute change is in 2022. All three retained correlations exceed the course's approximate absolute 0.20 screening benchmark. Next diagnostic: inspect the distribution of all valid paired durations by year with the two sensitivity cutoffs indicated.

## Paired-duration plot reviewed, 2026-11-30

The student's RStudio plot displays one panel per survey year on common axes. Moderate minutes per session run horizontally and vigorous minutes vertically. Dot size represents the unweighted count at a given duration pair. In each year the largest concentration lies near the lower-left corner. Smaller points extend beyond the annual cutoffs, including some pairs with long durations on both axes. In 2022 the dashed lines mark 360 moderate minutes and 263.4 vigorous minutes. The prior calculation quantified the combined effect of excluding cases beyond either line: 146 excluded, with Pearson r falling from 0.3854 to 0.3055. The plot alone does not isolate individual observations' influence. Next local checkpoint: save the diagnostic plot and predictor-screen tables in the RStudio project.

## Predictor-screen outputs saved in RStudio, 2026-11-30

The student reported the saved plot at `output/figures/nhis_duration_pairs_by_year.png` and verified the read-back of `output/tables/nhis_predictor_screens.rds`. Table row counts were 6 for `weekly_activity`, 3 for `paired_duration`, and 3 for `duration_sensitivity`. Next RStudio checkpoint: for each annual valid strength-response sample, count respondents with both aerobic frequency predictors available and tabulate the two strength outcome classes in that common sample.

## Common sample for weekly aerobic activity predictors, 2026-11-30

Student-supplied counts from the annual Definition A valid strength-response samples. Both weekly activity predictors are available when each frequency is coded 0–28 or 94. Counts are unweighted.

| Year | Valid strength responses | Both predictors available | Missing one or both predictors | Below threshold in common sample | Met threshold in common sample |
|---|---:|---:|---:|---:|---:|
| 2020 | 30,525 | 30,102 | 423 | 20,886 | 9,216 |
| 2022 | 26,553 | 26,257 | 296 | 18,415 | 7,842 |
| 2024 | 31,510 | 31,109 | 401 | 21,415 | 9,694 |

For each year, the two outcome counts sum to the common sample, and that sample plus those missing one or both predictors equals the valid strength-response total. Next RStudio checkpoint: tabulate the common sample by both weekly activity indicators and the strength outcome.

## Weekly aerobic activity combinations and twice-weekly strengthening, 2026-11-30

Student-supplied annual unweighted sample results for adults with valid responses for all three activity measures. Each group label refers to meeting the at-least-weekly threshold for the indicated aerobic activities.

| Year | Weekly aerobic activity | Respondents | Met strength threshold | Unweighted % |
|---|---|---:|---:|---:|
| 2020 | Neither | 8,749 | 524 | 5.99 |
| 2020 | Moderate only | 12,363 | 3,095 | 25.03 |
| 2020 | Vigorous only | 653 | 332 | 50.84 |
| 2020 | Both | 8,337 | 5,265 | 63.15 |
| 2022 | Neither | 8,051 | 416 | 5.17 |
| 2022 | Moderate only | 10,382 | 2,610 | 25.14 |
| 2022 | Vigorous only | 506 | 235 | 46.44 |
| 2022 | Both | 7,318 | 4,581 | 62.60 |
| 2024 | Neither | 9,342 | 467 | 5.00 |
| 2024 | Moderate only | 12,529 | 3,370 | 26.90 |
| 2024 | Vigorous only | 570 | 281 | 49.30 |
| 2024 | Both | 8,668 | 5,576 | 64.33 |

All 12 percentages match the displayed counts to two decimal places. Respondents and strength-threshold counts sum to 30,102 and 9,216 in 2020, 26,257 and 7,842 in 2022, and 31,109 and 9,694 in 2024. Next: estimate the weighted percentage meeting the strength threshold among women within each of these four activity groups and years.

## Women's strength-training estimates by weekly aerobic activity group, 2026-11-30

Student-supplied RStudio estimates from the annual Definition A survey designs, restricted to women with valid strength, moderate activity and vigorous activity responses. The outcome is strengthening at least twice weekly. Group membership uses the at-least-weekly threshold for each aerobic activity.

| Year | Weekly activity | Valid responses | Met threshold | Unweighted % | Weighted % | SE (pp) | 95% CI lower (%) | 95% CI upper (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | Neither | 5013 | 262 | 5.2264 | 4.7073 | 0.5018 | 3.7216 | 5.6930 |
| 2020 | Moderate only | 7121 | 1626 | 22.8339 | 21.9798 | 0.6883 | 20.6278 | 23.3318 |
| 2020 | Vigorous only | 253 | 126 | 49.8024 | 50.5706 | 4.0811 | 42.5014 | 58.6397 |
| 2020 | Both | 3873 | 2347 | 60.5990 | 62.0057 | 1.0075 | 60.0267 | 63.9847 |
| 2022 | Neither | 4663 | 208 | 4.4606 | 4.0414 | 0.3381 | 3.3774 | 4.7055 |
| 2022 | Moderate only | 6041 | 1425 | 23.5888 | 23.2411 | 0.6651 | 21.9346 | 24.5475 |
| 2022 | Vigorous only | 211 | 79 | 37.4408 | 39.0700 | 4.1034 | 30.9456 | 47.1944 |
| 2022 | Both | 3420 | 2059 | 60.2047 | 60.8283 | 0.9500 | 58.9621 | 62.6945 |
| 2024 | Neither | 5358 | 228 | 4.2553 | 3.9668 | 0.3364 | 3.3063 | 4.6274 |
| 2024 | Moderate only | 7279 | 1818 | 24.9760 | 24.4902 | 0.6531 | 23.2075 | 25.7729 |
| 2024 | Vigorous only | 234 | 107 | 45.7265 | 50.5805 | 4.2868 | 42.0956 | 59.0653 |
| 2024 | Both | 3983 | 2463 | 61.8378 | 62.0259 | 0.9617 | 60.1371 | 63.9147 |

Each group's denominator and numerator fit within the corresponding all-adult counts. All 12 unweighted percentages reproduce to four decimal places, and each weighted estimate lies inside its reported interval. Across the four groups, the annual counts (valid, met threshold) are 2020 (16,260, 4,361), 2022 (14,335, 3,771), and 2024 (16,854, 4,616). Next local checkpoint: save the three joint-sample and activity-group tables and verify their read-back.

## Activity-group tables saved in RStudio, 2026-11-30

The student confirmed the local project file `output/tables/nhis_activity_groups_2020_2022_2024.rds` and printed its read-back counts: `joint_sample` 3 rows, `all_adult_groups` 12 rows and `women_groups` 12 rows. Next RStudio checkpoint: quantify, within each year's full female sample, the availability of moderate and vigorous session duration and their unweighted paired correlation. Both durations remain candidate numeric outcomes.

## Women's annual paired exercise-duration screen, 2026-11-30

Student-supplied RStudio output for women in each full annual sample (SEX_A = 2). Valid session durations are 1–720 minutes. Coverage is the unweighted percentage of all women in that year with both valid durations. Pearson r uses only those pairs.

| Year | Women | Valid moderate | Valid vigorous | Paired N | Paired % | Pearson r |
|---|---:|---:|---:|---:|---:|---:|
| 2020 | 17,045 | 11,650 | 4,969 | 4,715 | 27.66 | 0.2902551 |
| 2022 | 15,050 | 10,067 | 4,399 | 4,192 | 27.85 | 0.3499219 |
| 2024 | 17,639 | 12,031 | 5,190 | 4,955 | 28.09 | 0.2994949 |

All paired percentages reproduce from the counts, and each paired count is within both marginal totals. All correlations exceed the course's approximate absolute 0.20 screening benchmark for this eligible subgroup. Next: repeat the annual 99th-percentile sensitivity check within women's paired samples.

## Women's annual duration sensitivity to long sessions, 2026-11-30

Student-supplied unweighted RStudio output for women with valid paired durations. Cutoffs are year-specific 99th percentiles within each paired sample. The retained sample meets both cutoffs. Changes in Pearson r are R's reported differences calculated before rounding.

| Year | Moderate cutoff (min) | Vigorous cutoff (min) | Full N | Retained N | Excluded N | Full r | Retained r | Change in r |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 240 | 180 | 4,715 | 4,652 | 63 | 0.2903 | 0.3188 | +0.0286 |
| 2022 | 300 | 240 | 4,192 | 4,146 | 46 | 0.3499 | 0.2889 | −0.0611 |
| 2024 | 300 | 240 | 4,955 | 4,882 | 73 | 0.2995 | 0.3366 | +0.0371 |

All full counts match the women's duration screen. Each retained correlation exceeds the approximate 0.20 course screening benchmark. Next local checkpoint: save and verify the women's duration screen and sensitivity tables.

## Women's duration tables saved in RStudio, 2026-11-30

The student confirmed the local project file `output/tables/nhis_women_duration_2020_2022_2024.rds`. The read-back tables `paired_duration` and `duration_sensitivity` each contained three rows. Next exploratory RStudio checkpoint: compare recorded age with each candidate session-duration outcome separately among women with valid age and duration in that year, without requiring a response for the other duration. Record sample sizes and unweighted Pearson correlations. Recorded age 85 represents ages 85 and older.

## Recorded age and session duration among women, 2026-11-30

The student supplied unweighted Pearson correlations using each activity's own valid duration responses (1–720 minutes) and recorded ages 18–85, with 85 representing 85 and older. The unknown-age counts below are calculated by subtracting the age-and-duration count from the previously verified valid-duration count for each activity.

| Year | Activity | Valid age and duration | Valid duration with unknown age | Pearson r |
|---|---|---:|---:|---:|
| 2020 | Moderate | 11,622 | 28 | −0.0302 |
| 2020 | Vigorous | 4,958 | 11 | +0.0525 |
| 2022 | Moderate | 10,040 | 27 | −0.0471 |
| 2022 | Vigorous | 4,389 | 10 | +0.0208 |
| 2024 | Moderate | 12,013 | 18 | −0.0527 |
| 2024 | Vigorous | 5,179 | 11 | +0.0284 |

All six counts reconcile with the annual duration screen. Absolute correlations range from 0.0208 to 0.0527, below the course's approximate 0.20 screening benchmark. The separate moderate–vigorous duration pairing passed that benchmark each year. The direction of the candidate numeric regression remains a student decision.

## Women's age and duration table saved in RStudio, 2026-11-30

The student confirmed a successful six-row read-back of `output/tables/nhis_women_age_duration_2020_2022_2024.rds`, covering moderate and vigorous session durations in each of the three survey years. The choice of outcome for the first exploratory duration regression is pending.

## Women's exploratory numeric regressions by year, 2026-11-30

Student-reported unweighted ordinary least squares fits of moderate minutes per session on vigorous minutes per session, using all women with both durations in 1–720 minutes in each year. RMSE is computed on the same observations used for fitting.

| Year | Paired N | Intercept | Vigorous-duration slope | R-squared | In-sample RMSE (minutes) |
|---|---:|---:|---:|---:|---:|
| 2020 | 4,715 | 39.8577 | 0.2816 | 0.0842 | 39.0159 |
| 2022 | 4,192 | 35.8127 | 0.4125 | 0.1224 | 47.8496 |
| 2024 | 4,955 | 39.7313 | 0.3667 | 0.0897 | 51.7849 |

Annual sample counts and R-squared values agree with the earlier paired counts and squared Pearson correlations at the reported precision. Next RStudio checkpoint: save the results table and verify predictions from the fitted equations against R for three actual observations, one per year.

## Three numeric regression predictions verified, 2026-11-30

RStudio output for the first eligible observation in each annual fit. Values are displayed to four decimal places. Residual is actual minus predicted moderate-session minutes.

| Year | Vigorous minutes | Intercept | Slope × vigorous | Predicted by equation | Predicted by R | Actual moderate minutes | Residual |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 30 | 39.8577 | 8.4484 | 48.3061 | 48.3061 | 60 | +11.6939 |
| 2022 | 60 | 35.8127 | 24.7502 | 60.5629 | 60.5629 | 30 | −30.5629 |
| 2024 | 30 | 39.7313 | 11.0021 | 50.7335 | 50.7335 | 30 | −20.7335 |

All equation predictions match R's predict() within the code's numerical tolerance. Displayed intermediate terms are rounded after calculation. Next RStudio checkpoint: generate and save the predicted-versus-actual and residual-versus-predicted figures using all rows in each annual fit.

## Annual predicted-versus-actual duration figure reviewed, 2026-11-30

The student's diagnostic table contained 4,715 rows in 2020, 4,192 in 2022 and 4,955 in 2024, matching the three fitted samples. The screenshot showed actual moderate minutes on the horizontal axis, predicted moderate minutes on the vertical axis, and a 45-degree equality line in each panel. Fitted values occupy a narrower range than observed durations. Many short sessions lie above the line and the longest reported sessions lie below it. The residual-versus-predicted figure awaits visual review.

## Annual duration residual plots reviewed, 2026-11-30

The student supplied the residual-versus-predicted screenshot for the three annual women's duration regressions. The densest clusters are at lower fitted values near the zero-error line. In each panel, some positive residuals extend several hundred minutes above zero. Some of the higher fitted values have large negative residuals. Positive residuals indicate underprediction of actual moderate-session minutes. Both numeric-model diagnostic figures have now been visually reviewed.

Next RStudio checkpoint: fit a separate unweighted linear probability model in each annual female common sample. Use twice-weekly strengthening under Definition A as the binary outcome and weekly moderate and vigorous activity as two additive predictors. Both predictors are expected to have positive associations given the observed group percentages. Check annual sample sizes, fitted coefficients, and mean predictions against observed proportions before assessing classification.

## Annual women's strength-training linear probability models, 2026-11-30

Student-reported ordinary least squares fits of Definition A twice-weekly strengthening (0/1) on two additive indicators for at-least-weekly moderate and vigorous activity. Each annual fit uses women with valid values on all three items. Coefficients are on the probability scale. Observed and predicted percentages are unweighted and in-sample.

| Year | N | Intercept | Moderate weekly | Vigorous weekly | R-squared | Observed % | Mean predicted % |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 16,260 | 0.0552 | 0.1710 | 0.3836 | 0.2191 | 26.8204 | 26.8204 |
| 2022 | 14,335 | 0.0432 | 0.1938 | 0.3631 | 0.2240 | 26.3062 | 26.3062 |
| 2024 | 16,854 | 0.0443 | 0.2041 | 0.3723 | 0.2301 | 27.3882 | 27.3882 |

The three denominators and observed percentages reproduce the annual women's activity-group totals. Mean fitted equals observed to printed precision. Next RStudio checkpoint: examine fitted probability ranges and out-of-range counts/shares, cross-tabulate classifications at 0.50, and compare in-sample accuracy with the majority-class baseline.

## Annual women's strength model classification checks, 2026-11-30

Unweighted in-sample results at the 0.50 cutoff. Positive class: meeting the twice-weekly strengthening threshold. Baseline: predict below threshold for everyone.

| Year | True below | Actual met, predicted below | Actual below, predicted met | True met | Min fitted probability | Max fitted probability | Outside [0,1] N (%) | Accuracy % | Baseline % | Gain (pp) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2020 | 10,373 | 2,014 | 1,526 | 2,347 | 0.0552 | 0.6099 | 0 (0%) | 78.2288 | 73.1796 | 5.0492 |
| 2022 | 9,203 | 1,712 | 1,361 | 2,059 | 0.0432 | 0.6001 | 0 (0%) | 78.5630 | 73.6938 | 4.8692 |
| 2024 | 10,718 | 2,153 | 1,520 | 2,463 | 0.0443 | 0.6208 | 0 (0%) | 78.2070 | 72.6118 | 5.5951 |

The cell totals reproduce each year's fitted N and the earlier weekly-activity tables. Only the group weekly in both aerobic activities was classified as meeting the threshold. In 2024 the model identified 2,463 of the 4,616 actual positives (53.36%). Next: apply the two fitted models to three illustrative profiles for Part 8.4, check predictor ranges and save the predictions locally.

## Part 8.4 model scenarios checked, 2026-11-30

All three illustrative cases specify weekly moderate activity. A reports less-than-weekly vigorous activity with a 30-minute vigorous session, B weekly vigorous activity with a 30-minute session, and C weekly vigorous activity with a 60-minute session. The numeric prediction is moderate minutes per session and the probability is for meeting the twice-weekly strength threshold. Values are transcribed at the student's display precision.

| Year | Case | Predicted moderate minutes | Strength probability | Outside observed predictor ranges |
|---|---|---:|---:|---|
| 2020 | A | 48.31 | 0.2262 | FALSE |
| 2020 | B | 48.31 | 0.6099 | FALSE |
| 2020 | C | 56.75 | 0.6099 | FALSE |
| 2022 | A | 48.19 | 0.2370 | FALSE |
| 2022 | B | 48.19 | 0.6001 | FALSE |
| 2022 | C | 60.56 | 0.6001 | FALSE |
| 2024 | A | 50.73 | 0.2485 | FALSE |
| 2024 | B | 50.73 | 0.6208 | FALSE |
| 2024 | C | 61.74 | 0.6208 | FALSE |

A and B share the numeric prediction in each year; B and C share the strength probability. The 2024 B predictions agree with the fitted-equation checkpoint within coefficient rounding. All scenario predictor values passed the specified range checks. Next local checkpoint: verify the saved case and model tables against the current R objects and preserve the three actual-row numeric checks.

## Model output read-back verified, 2026-11-30

The student's verification block completed and printed the expected counts. The saved scenario table has 9 rows, the numeric and strength coefficient tables have 3 annual rows each, the classification list contains 3 annual checks and the saved actual-respondent duration prediction check has 3 rows. The read-back comparisons passed against the corresponding in-session R objects. The next local checkpoint is to inventory R scripts, the processed NHIS file, and saved tables and figures before checking clean-session reproducibility.

## Local reproducibility inventory, 2026-11-30

The student's local inventory showed one R script, `scripts/01_harmonize_nhis.R`, the processed three-year NHIS RDS present, and 12 saved analysis outputs (9 RDS files and 3 PNG figures). Script 01 produces the processed data. The inventory identified a gap in saved analysis scripts for downstream results.

Added `scripts/02_nhis_age_tables.R` to reconstruct the three age tables from the processed file using the approved annual survey design, Definition A and confirmed age bands. When the age RDS already exists, script 02 compares the rebuilt tables with it and reports any difference. A clean R process on the student's local data has yet to verify this script. Screens, activity groups, duration and classification models, scenarios and figures still require reproduction coverage.

## Script 02 age tables independently reproduced, 2026-11-30

The student ran script 02 in a separate Windows R process. All three rebuilt tables (women, men, women minus men) matched the saved RDS at tolerance zero, with 15 rows each and exit status 0. R printed a notice that survey was built under R 4.6.2. The comparison completed successfully in the project environment.

Added script 03 to rebuild the joint sample, unweighted all-adult activity groups and survey-weighted women's activity groups from the processed RDS. The expected counts are 3, 12 and 12. A local comparison against the saved activity-group file is pending.

## Script 03 activity tables reproduced, 2026-11-30

The student's separate R process reported that all three rebuilt activity tables matched the existing results. The joint sample had 3 rows, the all-adult groups 12, and the women's groups 12. Exit status was 0. The survey package build warning did not interrupt the comparison.

Script 04 recreates the three screening RDS files using the verified function definitions in the student's console transcript. Validation against the local saved files is pending.

## Script 04 screening tables reproduced, 2026-11-30

The separate R process printed MATCH for nhis_predictor_screens, nhis_women_duration_2020_2022_2024 and nhis_women_age_duration_2020_2022_2024, and exited with status 0. With scripts 02 and 03, five of the nine inventoried RDS outputs have now matched the saved files. The warning about the survey package build version was present during the successful run.

Added script 05 to reconstruct the remaining four model-related RDS files from the processed data, using the annual eligibility rules, model formulas, checks and case profiles from the console analysis. Matching against the student's local files is pending.

## Script 05 model results reproduced, 2026-11-30

The student's Rscript run printed MATCH for nhis_women_duration_models, nhis_women_duration_prediction_checks, nhis_women_strength_classification and nhis_women_case_predictions and exited with status 0. All nine inventoried NHIS RDS outputs have now matched. The local script reported 341 lines and repeated the four matches. The pinned reference has 165 lines. Verification with a clean local copy and reproduction of the three figures remain pending.

The student backed up the 341-line copy and reran script 05. Each of the four model files matched once and the process exited with status 0. Script 06 now reproduces the three original plot specifications and compares regenerated PNG bytes with the saved figures. Its local rendering check is pending.
