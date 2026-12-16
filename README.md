# Health Club Service and Customer Demand Analysis

**[Open the live interactive report](https://w-aubin.github.io/buan314-370-final-project/)** · [Read the public report (PDF)](report/static/report.pdf) · [Download the interactive report](https://raw.githubusercontent.com/w-aubin/buan314-370-final-project/main/docs/index.html)

[Postmortem](documentation/postmortem.md) · [Six reflections](documentation/postmortem.md#six-reflections) · [Evidence](documentation/postmortem_evidence.md) · [Prompt log](documentation/prompt_log.md) · [Run the analysis](#reproduce-the-analysis) · [Model results and replication check](documentation/replication.md) · [LaTeX source](report/static/)

Should the club pilot small-group strength training for women? This BUAN 314–370 project uses the National Health Interview Survey to compare exercise patterns across age groups. The proposed pilot would measure local demand, repeat attendance, costs and renewals.

The [interactive report](docs/index.html) works offline. On GitHub, choose **Download raw file** and open the saved HTML in a browser. It includes seven charts, the survey year and age explorer, and a downloadable public PDF. The report and interactive page omit the student’s name.

## Business questions

- **Descriptive.** How did the share of U.S. adult women reporting strength training at least twice a week vary by age group and weekly aerobic activity in 2020, 2022 and 2024?
- **Predictive.** Among women reporting both session lengths, how well do vigorous workout length and weekly frequency predict moderate minutes per session? Among women reporting all three activity frequencies, how well do weekly moderate and vigorous activity indicators predict whether a woman strength trains at least twice a week?
- **Prescriptive.** Which introductory strength class should the club offer to retain members within its limits on instructor hours and room capacity?

See the [NHIS viability scorecard](documentation/proposal.md#viability-scorecard) for evidence on all eleven criteria. The club would need local attendance and renewal records to evaluate the pilot.

## Exploration

The [exploration plan and findings](documentation/eda_plan.md) cover twelve questions. The student described the expectations retrospectively. The [numbered tables](output/tables) give counts and estimates for each question. Use the same question number to find the CSV. For example, [Question 12](output/tables/eda_12.csv) compares seven measures with twice-weekly strength training.

## Reproduce the analysis

1. Download or clone the repository into a new folder. Script 01 stops if its processed file already exists. Keep any earlier project copy intact.
2. Use R 4.5 or later. Install the two additional packages in R with `install.packages(c("survey", "ggplot2"))` if needed. The [replication check](documentation/replication.md) gives the versions and runtime. The earlier [RStudio check](documentation/nhis_clean_run_verification.txt) records a second setup.
3. From the repository root, run `Rscript --vanilla run_nhis.R --download`. The [downloader](scripts/download_nhis.R) verifies all three public-use NHIS archives against the [source register](documentation/data_provenance.md). It does not overwrite existing inputs. The full run rebuilds the tables, figures and embedded chart data.
4. Check for the final success message and review [the expected results](documentation/replication.md). The published report PDF is a separate LaTeX build.

For an offline run, first obtain the CDC [2020](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2020/adult20csv.zip), [2022](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2022/adult22csv.zip) and [2024](https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS/2024/adult24csv.zip) archives. Put them in `data/raw/nhis/` under their original names. Leave them zipped. Once the packages and files are in place, run `Rscript --vanilla run_nhis.R`.

### Scripts in run order

[Master script](run_nhis.R) · [All scripts](scripts/) · [Analysis tables](output/tables/) · [Report figures](report/static/figures/)

The combined file is the RDS file in `data/processed/`. Script outputs go under `output/` unless another destination is listed. Base includes the standard R packages.

| Script | Inputs | Output | Packages |
| --- | --- | --- | --- |
| download_nhis (optional) | Three CDC archive URLs | Verified ZIPs in `data/raw/nhis/` | Base |
| 01 | Sample Adult ZIPs | Combined file with 91,848 rows and 12 source fields | Base |
| 02 | Combined file | Weighted age estimates | survey |
| 03 | Combined file | Weighted activity group tables | survey |
| 04 | Combined file | Predictor screens and duration checks | survey |
| 05 | Combined file | Initial duration and strength models, prediction checks and cases | Base |
| 06 | Combined file and predictor screens | Three initial PNG figures | ggplot2 |
| 07_group_workouts_by_age | Published UK values transcribed in script | Age comparison in console | Base |
| 07_report_figures | Combined file and tables from 02–05 | Seven draft figures and supporting tables under `report_R/` | ggplot2 |
| 08 | Combined file | Candidate predictors and sample counts in `tables/duration_screen/` | Base |
| 09 | Combined file and strength model from 05 | Final duration model, predictions and replacement Figures 5 and 6 under `duration_update/` | ggplot2 |
| 10 | Combined file, model and figure tables, HTML and PDF | Chart JSON and refreshed `docs/index.html` | Base |
| 11 | Combined file and report tables | Twelve checked exploration CSVs | survey |

Both scripts numbered 07 are retained under their existing names. The runner calls each once. The duration model in script 09 supersedes the preliminary model in script 05. The strength classification model remains unchanged.

To rerun just the exploration checks after the full analysis, use `Rscript --vanilla scripts/11_eda_checks.R`. This regenerates the tracked tables in `output/tables/eda_01.csv` through `eda_12.csv`.

## Rebuild the public PDF

The [LaTeX source](report/static/main.tex) and seven figure PDFs are in `report/static/`. To refresh them after running R, use the PDFs from `output/figures/report_R/` for Figures 1–4 and 7 and the two files in `output/figures/duration_update/` for Figures 5 and 6. Keep their names when copying them to `report/static/figures/`. Compare the tables and prose with the generated results before recompiling.

Compile main.tex in Overleaf with pdfLaTeX and BibTeX or run pdfLaTeX, BibTeX and pdfLaTeX twice more from that directory. Save the public PDF as `report/static/report.pdf`. Run `Rscript scripts/10_interactive_data.R` from the project root to refresh the PDF attachment. Only use the public version in this repository.

## Documentation

- [Project proposal and viability scorecard](documentation/proposal.md#viability-scorecard) and [data audit](documentation/data_audit.md)
- [Codebook](documentation/codebook.md), [wrangling log](documentation/wrangling_log.md) and [model expectations](documentation/expectations.md)
- [Interactive plan](documentation/interactive_plan.md), [data notes](documentation/interactive_data_notes.md) and [reader checks](documentation/interactive_checks.md)
- [Prompt log](documentation/prompt_log.md), [postmortem and reflections](documentation/postmortem.md) and [task evidence](documentation/postmortem_evidence.md)

## AI use

The student selected the predictors and developed the interpretations and recommendations. ChatGPT assisted with code, debugging, editing, LaTeX, web development and verification. Earlier draft graphics and correlation tables used Python. All report figures and correlation tables were regenerated in R. The student verified the outputs in RStudio and supplied the figure PDFs. The student assigned the ratings and wrote the reflections. ChatGPT organized the log evidence, provided feedback on drafts, formatted the postmortem and checked the replication package.
