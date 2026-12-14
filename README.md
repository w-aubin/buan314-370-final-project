# Health Club Service and Customer Demand Analysis

**[Open the live interactive report](https://w-aubin.github.io/buan314-370-final-project/)** · [Read the public report (PDF)](report/static/report.pdf) · [Download the interactive report](https://raw.githubusercontent.com/w-aubin/buan314-370-final-project/main/docs/index.html)

Should the club pilot small-group strength training for women? This BUAN 314–370 project uses the National Health Interview Survey to compare exercise patterns across age groups. The proposed pilot would measure local demand, repeat attendance, costs and renewals.

The [interactive report](docs/index.html) works offline. On GitHub, choose **Download raw file** and open the saved HTML in a browser. It includes seven charts, the survey year and age explorer, and a downloadable public PDF. The published materials omit the student's name. The course submission is kept separate.

## Business questions

- **Descriptive.** How did the share of U.S. adult women reporting strength training at least twice a week vary by age group and weekly aerobic activity in 2020, 2022 and 2024?
- **Predictive.** Among women reporting both session lengths, how well do vigorous workout length and weekly frequency predict moderate minutes per session? Among women reporting all three activity frequencies, how well do weekly moderate and vigorous activity indicators predict whether a woman strength trains at least twice a week?
- **Prescriptive.** Which introductory strength class should the club offer to retain members within its limits on instructor hours and room capacity?

See the [NHIS viability scorecard](documentation/proposal.md#viability-scorecard) for evidence on all eleven criteria. The club would need local attendance and renewal records to evaluate the pilot.

## Exploration

The [exploration plan and findings](documentation/eda_plan.md) cover twelve questions. The student described the expectations retrospectively. The [numbered tables](output/tables) give counts and estimates for each question. Use the same question number to find the CSV. For example, [Question 12](output/tables/eda_12.csv) compares seven measures with twice-weekly strength training.

## Reproduce the analysis

1. Download or clone the repository into a new folder. Script 01 stops if its processed file already exists. Keep any earlier project copy intact.
2. Save the original CDC Sample Adult ZIPs for [2020](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2020/adult20csv.zip), [2022](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2022/adult22csv.zip) and [2024](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2024/adult24csv.zip) in `data/raw/nhis/` as `adult20csv.zip`, `adult22csv.zip` and `adult24csv.zip`. Keep the archives zipped. The [source register](documentation/data_provenance.md) includes SHA-256 checksums.
3. Use R with the survey and ggplot2 packages. The independent replication used R 4.5.0, survey 4.4-2 and ggplot2 3.5.1. The earlier [RStudio verification](documentation/nhis_clean_run_verification.txt) records R 4.6.1, survey 4.5 and ggplot2 4.0.3.
4. From the project root, run `Rscript --vanilla run_nhis.R`. This creates the combined dataset, analysis tables, figures and chart data locally and refreshes the embedded data in `docs/index.html`. No network connection is needed after obtaining the inputs and packages.

| Script | Output |
|---|---|
| 01 | Append three years with 12 unchanged fields and verify 91,848 rows |
| 02–04 | Survey-weighted age and activity estimates, predictor screens and duration checks |
| 05–06 | Original duration model, strength classification, examples and initial plots |
| 07_group_workouts_by_age | Independent UK age comparison printed to the console |
| 07_report_figures | Seven initial graphics, age tables, correlation matrix, pair counts and classification data |
| 08 | Compare candidates for the second duration predictor |
| 09 | Revised two-predictor models, case predictions and replacement Figures 5 and 6 |
| 10 | Export chart data and refresh the hand-written offline HTML page |
| 11 | Rebuild the twelve aggregate exploration tables and check the counts and correlations against the report |

Both scripts numbered 07 are retained under their existing names. The runner calls each once. The duration model in script 09 supersedes the preliminary model in script 05. The strength classification model remains unchanged.

To rerun just the exploration checks after the full analysis, use `Rscript --vanilla scripts/11_eda_checks.R`. This regenerates the tracked tables in `output/tables/eda_01.csv` through `eda_12.csv`.

## Rebuild the public PDF

The [LaTeX source](report/static/main.tex) and seven figure PDFs are in `report/static/`. To refresh them after running R, use the PDFs from `output/figures/report_R/` for Figures 1–4 and 7 and the two files in `output/figures/duration_update/` for Figures 5 and 6. Keep their names when copying them to `report/static/figures/`. Compare the tables and prose with the generated results before recompiling.

Compile main.tex in Overleaf with pdfLaTeX and BibTeX or run pdfLaTeX, BibTeX and pdfLaTeX twice more from that directory. Save the public PDF as `report/static/report.pdf`. Run `Rscript scripts/10_interactive_data.R` from the project root to refresh the PDF attachment. Only use the public version in this repository.

## Documentation

- [Project proposal and viability scorecard](documentation/proposal.md#viability-scorecard) and [data audit](documentation/data_audit.md)
- [Codebook](documentation/codebook.md), [wrangling log](documentation/wrangling_log.md) and [model expectations](documentation/expectations.md)
- [Interactive plan](documentation/interactive_plan.md), [data notes](documentation/interactive_data_notes.md) and [reader checks](documentation/interactive_checks.md)
- [Prompt log](documentation/prompt_log.md) and [student-authored postmortem](documentation/postmortem.md) (pending)

## AI use

The student selected the predictors and developed the interpretations and recommendations. ChatGPT assisted with code, debugging, editing, LaTeX, web development and verification. Earlier draft graphics and correlation tables used Python. All report figures and correlation tables were regenerated in R. The student verified the outputs in RStudio and supplied the figure PDFs.
