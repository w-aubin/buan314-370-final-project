# Run from the project root in a clean copy of the project.
if ("--download" %in% commandArgs(trailingOnly = TRUE)) {
  source("scripts/download_nhis.R")
}
scripts <- c(
  "scripts/01_harmonize_nhis.R",
  "scripts/02_nhis_age_tables.R",
  "scripts/03_nhis_activity_tables.R",
  "scripts/04_nhis_screens.R",
  "scripts/05_nhis_models.R",
  "scripts/06_nhis_figures.R",
  "scripts/07_group_workouts_by_age.R",
  "scripts/07_report_figures.R",
  "scripts/08_duration_screen.R",
  "scripts/09_duration_model.R",
  "scripts/10_interactive_data.R",
  "scripts/11_eda_checks.R"
)

rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
for (script in scripts) {
  message("Running ", script)
  status <- system2(rscript, c("--no-restore", "--no-save", script))
  if (status != 0L) stop("Failed at ", script, " (exit code ", status, ")")
}
message("PASS: all ", length(scripts), " project scripts finished successfully.")
