# Health Club Service and Customer Demand Analysis

BUAN 314-370 | University of San Diego

## Project outputs

- [Project proposal](documentation/proposal.md)
- [AI collaboration prompt log](documentation/prompt_log.md)
- [NHIS clean-run verification](documentation/nhis_clean_run_verification.txt)
- [Project postmortem](documentation/postmortem.md) (forthcoming)
- Static report, interactive report, slides, and recorded presentation (forthcoming)

## Business question

Which strength-training programs should a full-service health club prioritize for women across age groups? The operator is considering small-group training and an introduction to weights. NHIS describes activity patterns that can inform that choice. Testing whether a program improves retention requires member outcome data.

## Reproduce the NHIS analysis

1. Start with a clean project copy containing `run_nhis.R` and the six files in `scripts/`. Script 01 stops if the combined processed file already exists.
2. Put `adult20csv.zip`, `adult22csv.zip`, and `adult24csv.zip` in `data/raw/nhis/`. Leave them zipped.
3. Use R with the `survey` and `ggplot2` packages installed. The linked verification log records the versions used.
4. Open a terminal in the project root and run `Rscript run_nhis.R`.

| Script | What it produces |
| --- | --- |
| `01_harmonize_nhis.R` | Combined 2020, 2022, and 2024 NHIS adult data |
| `02_nhis_age_tables.R` | Age-group estimates for women and men and the differences between them |
| `03_nhis_activity_tables.R` | Activity-group tables for all adults and for women |
| `04_nhis_screens.R` | Predictor screening and activity-duration tables |
| `05_nhis_models.R` | Duration models, prediction checks, strength-training classification, and case predictions |
| `06_nhis_figures.R` | Activity-duration, predicted-versus-actual, and residual plots |

## Verification

The clean run combined 91,848 records across three survey years, with 12 selected columns and zero duplicate year-household IDs. The combined dataset and nine table files matched the saved R objects. All three PNGs matched byte for byte.

## AI-use disclosure

ChatGPT assisted with project organization, R code, troubleshooting, and reproducibility checks. The student ran the scripts in RStudio and verified the rebuilt outputs. The prompt log documents the collaboration.
