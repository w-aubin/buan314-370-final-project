# Rebuild the three annual age-group tables from the output of script 01.
# Project reference versions: R 4.6.1, survey 4.5.
# Run from the project root: Rscript --vanilla scripts/02_nhis_age_tables.R
library(survey)

input <- "data/processed/nhis_2020_2022_2024_combined.rds"
output <- "output/tables/nhis_age_results_2020_2022_2024.rds"
people <- readRDS(input)
age_labels <- c("18\u201324", "25\u201334", "35\u201344", "45\u201354", "55+")
years <- c(2020, 2022, 2024)

strength_summary <- function(domain) {
  outcome <- domain$variables$strength_twice_weekly
  estimate <- svymean(~strength_twice_weekly, domain)
  ci <- 100 * confint(estimate, df = degf(domain))
  c(
    Valid_Responses = length(outcome),
    Met_Threshold = sum(outcome),
    Unweighted_Percent = 100 * mean(outcome),
    Weighted_Percent = 100 * as.numeric(coef(estimate)),
    Standard_Error_PP = 100 * as.numeric(SE(estimate)),
    CI_Lower = ci[1, 1],
    CI_Upper = ci[1, 2]
  )
}

strength_gap <- function(domain) {
  comparison <- subset(domain, SEX_A %in% c(1, 2))
  fit <- svyglm(strength_twice_weekly ~ I(SEX_A == 2), design = comparison)
  ci <- confint(fit, parm = 2)
  100 * c(
    Women_Minus_Men_PP = unname(coef(fit)[2]),
    CI_Lower_PP = ci[1, 1],
    CI_Upper_PP = ci[1, 2]
  )
}

annual_age_tables <- function(year) {
  annual <- people[people$SRVY_YR == year, ]
  design <- svydesign(ids = ~PPSU, strata = ~PSTRAT, weights = ~WTFA_A,
                      nest = TRUE, data = annual)
  design <- update(
    design,
    strength_twice_weekly = ifelse(STRFREQW_A %in% 2:28, 1,
                             ifelse(STRFREQW_A %in% c(0, 1, 94), 0, NA_real_)),
    age_band = cut(AGEP_A, breaks = c(18, 25, 35, 45, 55, 86),
                   labels = age_labels, right = FALSE)
  )
  valid <- subset(design, !is.na(strength_twice_weekly))
  by_age <- function(domain, summarize) {
    rows <- lapply(age_labels, function(band) {
      one_band <- subset(domain, !is.na(age_band) & age_band == band)
      values <- summarize(one_band)
      data.frame(Year = year, Age_Group = band, as.list(round(values, 4)))
    })
    do.call(rbind, rows)
  }
  list(
    women = by_age(subset(valid, SEX_A == 2 & AGEP_A %in% 18:85), strength_summary),
    men = by_age(subset(valid, SEX_A == 1 & AGEP_A %in% 18:85), strength_summary),
    women_minus_men = by_age(valid, strength_gap)
  )
}

annual_results <- lapply(years, annual_age_tables)
tables <- lapply(names(annual_results[[1]]), function(key) {
  do.call(rbind, lapply(annual_results, "[[", key))
})
names(tables) <- names(annual_results[[1]])
stopifnot(all(vapply(tables, nrow, integer(1)) == 15L))

if (file.exists(output)) {
  differences <- all.equal(readRDS(output), tables, tolerance = 0)
  if (!isTRUE(differences)) {
    stop("Age tables differ from saved results: ", paste(differences, collapse = "\n"))
  }
  cat("PASS: all three rebuilt age tables match the saved results.\n")
} else {
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  saveRDS(tables, output)
  stopifnot(identical(readRDS(output), tables))
  cat("Created and verified:", output, "\n")
}
print(vapply(tables, nrow, integer(1)))
