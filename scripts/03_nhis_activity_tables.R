# Rebuild the joint activity sample and annual all-adult and women's group tables.
# Reference environment: R 4.6.1 and survey 4.5. Run from the project root.
library(survey)

input <- "data/processed/nhis_2020_2022_2024_combined.rds"
output <- "output/tables/nhis_activity_groups_2020_2022_2024.rds"
people <- readRDS(input)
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

annual_activity_tables <- function(year) {
  annual <- people[people$SRVY_YR == year, ]
  design <- svydesign(ids = ~PPSU, strata = ~PSTRAT, weights = ~WTFA_A,
                      nest = TRUE, data = annual)
  design <- update(
    design,
    strength_twice_weekly = ifelse(STRFREQW_A %in% 2:28, 1,
                             ifelse(STRFREQW_A %in% c(0, 1, 94), 0, NA_real_)),
    both_valid = MODFREQW_A %in% c(0:28, 94) & VIGFREQW_A %in% c(0:28, 94),
    moderate_weekly = MODFREQW_A %in% 1:28,
    vigorous_weekly = VIGFREQW_A %in% 1:28
  )
  valid <- subset(design, !is.na(strength_twice_weekly))
  common <- subset(valid, both_valid)
  dat <- common$variables
  outcome <- dat$strength_twice_weekly

  joint <- data.frame(
    Year = year,
    Valid_Strength = nrow(valid$variables),
    Both_Predictors = length(outcome),
    Missing_One_Or_Both = sum(!valid$variables$both_valid),
    Below_Threshold = sum(outcome == 0),
    Met_Threshold = sum(outcome == 1)
  )

  counts <- aggregate(
    cbind(Respondents = rep(1L, nrow(dat)), Met_Threshold = outcome),
    by = list(Moderate_Weekly = dat$moderate_weekly,
              Vigorous_Weekly = dat$vigorous_weekly),
    FUN = sum
  )
  counts$Unweighted_Percent <- round(100 * counts$Met_Threshold / counts$Respondents, 2)
  adults <- data.frame(Year = year, counts)

  women <- subset(common, SEX_A == 2)
  domains <- list(
    "Neither"       = subset(women, !moderate_weekly & !vigorous_weekly),
    "Moderate only" = subset(women,  moderate_weekly & !vigorous_weekly),
    "Vigorous only" = subset(women, !moderate_weekly &  vigorous_weekly),
    "Both"          = subset(women,  moderate_weekly &  vigorous_weekly)
  )
  estimates <- do.call(rbind, lapply(domains, strength_summary))
  women_groups <- data.frame(Year = year, Weekly_Activity = names(domains),
                             round(estimates, 4), row.names = NULL)

  stopifnot(
    sum(adults$Respondents) == joint$Both_Predictors,
    sum(adults$Met_Threshold) == joint$Met_Threshold,
    sum(women_groups$Valid_Responses) == nrow(women$variables)
  )
  list(joint_sample = joint, all_adult_groups = adults, women_groups = women_groups)
}

annual_results <- lapply(years, annual_activity_tables)
tables <- lapply(names(annual_results[[1]]), function(key) {
  do.call(rbind, lapply(annual_results, "[[", key))
})
names(tables) <- names(annual_results[[1]])
stopifnot(identical(unname(vapply(tables, nrow, integer(1))), c(3L, 12L, 12L)))

if (file.exists(output)) {
  differences <- all.equal(readRDS(output), tables, tolerance = 0)
  if (!isTRUE(differences)) {
    stop("Activity tables differ from saved results: ", paste(differences, collapse = "\n"))
  }
  cat("PASS: all three rebuilt activity tables match the saved results.\n")
} else {
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  saveRDS(tables, output)
  stopifnot(identical(readRDS(output), tables))
  cat("Created and verified:", output, "\n")
}
print(vapply(tables, nrow, integer(1)))
