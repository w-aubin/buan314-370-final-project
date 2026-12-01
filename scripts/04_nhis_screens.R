# NHIS screening tables. Reference: R 4.6.1, survey 4.5.
make_annual_design <- function(year) {
  annual_data <- nhis_combined[nhis_combined$SRVY_YR == year, ]

  survey::svydesign(
    ids = ~PPSU,
    strata = ~PSTRAT,
    weights = ~WTFA_A,
    nest = TRUE,
    data = annual_data
  )
}

add_strength_a <- function(design) {
  design <- update(
    design,
    strength_twice_weekly = ifelse(
      STRFREQW_A %in% 2:28, 1,
      ifelse(STRFREQW_A %in% c(0, 1, 94), 0, NA_real_)
    )
  )
  subset(design, !is.na(strength_twice_weekly))
}

screen_weekly_activity <- function(design, year) {
  dat <- design$variables
  strength <- dat$strength_twice_weekly

  check_predictor <- function(frequency, label) {
    # Code 0 = less than weekly, 94 = never, and 1–28 = at least weekly.
    valid <- !is.na(strength) & frequency %in% c(0:28, 94)
    weekly <- as.integer(frequency[valid] %in% 1:28)

    data.frame(
      Year = year,
      Predictor = label,
      Paired_N = sum(valid),
      Pearson_r = round(cor(weekly, strength[valid]), 7)
    )
  }

  rbind(
    check_predictor(dat$MODFREQW_A, "Moderate activity at least weekly"),
    check_predictor(dat$VIGFREQW_A, "Vigorous activity at least weekly")
  )
}

screen_duration <- function(year) {
  dat <- subset(nhis_combined, SRVY_YR == year)
  paired <- subset(dat, MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720)

  data.frame(
    Year = year,
    Paired_N = nrow(paired),
    Pearson_r = round(cor(paired$MODMIN_A, paired$VIGMIN_A), 7)
  )
}

check_duration_tail <- function(year) {
  paired <- subset(
    nhis_combined,
    SRVY_YR == year & MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720
  )

  mod_cutoff <- quantile(paired$MODMIN_A, 0.99, names = FALSE)
  vig_cutoff <- quantile(paired$VIGMIN_A, 0.99, names = FALSE)
  retained <- subset(paired, MODMIN_A <= mod_cutoff & VIGMIN_A <= vig_cutoff)

  full_r <- cor(paired$MODMIN_A, paired$VIGMIN_A)
  retained_r <- cor(retained$MODMIN_A, retained$VIGMIN_A)

  data.frame(
    Year = year,
    Moderate_P99_Minutes = mod_cutoff,
    Vigorous_P99_Minutes = vig_cutoff,
    Full_N = nrow(paired),
    Retained_N = nrow(retained),
    Full_r = round(full_r, 4),
    Retained_r = round(retained_r, 4),
    Change_in_r = round(retained_r - full_r, 4)
  )
}

check_women_duration <- function(year) {
  women <- subset(nhis_combined, SRVY_YR == year & SEX_A == 2)

  mod_valid <- women$MODMIN_A %in% 1:720
  vig_valid <- women$VIGMIN_A %in% 1:720
  paired <- mod_valid & vig_valid

  data.frame(
    Year = year,
    Women_Total = nrow(women),
    Valid_Moderate = sum(mod_valid),
    Valid_Vigorous = sum(vig_valid),
    Paired_N = sum(paired),
    Paired_Percent = round(100 * mean(paired), 2),
    Pearson_r = round(cor(women$MODMIN_A[paired],
                          women$VIGMIN_A[paired]), 7)
  )
}

check_women_duration_tail <- function(year) {
  paired <- subset(
    nhis_combined,
    SRVY_YR == year & SEX_A == 2 &
      MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720
  )

  mod_cutoff <- quantile(paired$MODMIN_A, 0.99, names = FALSE)
  vig_cutoff <- quantile(paired$VIGMIN_A, 0.99, names = FALSE)
  retained <- subset(paired, MODMIN_A <= mod_cutoff & VIGMIN_A <= vig_cutoff)

  full_r <- cor(paired$MODMIN_A, paired$VIGMIN_A)
  retained_r <- cor(retained$MODMIN_A, retained$VIGMIN_A)

  data.frame(
    Year = year,
    Moderate_P99_Minutes = mod_cutoff,
    Vigorous_P99_Minutes = vig_cutoff,
    Full_N = nrow(paired),
    Retained_N = nrow(retained),
    Full_r = round(full_r, 4),
    Retained_r = round(retained_r, 4),
    Change_in_r = round(retained_r - full_r, 4)
  )
}

screen_age_duration <- function(year) {
  women <- subset(nhis_combined, SRVY_YR == year & SEX_A == 2)

  check_duration <- function(minutes, activity) {
    valid <- women$AGEP_A %in% 18:85 & minutes %in% 1:720

    data.frame(
      Year = year,
      Activity = activity,
      Valid_Age_And_Duration = sum(valid),
      Pearson_r = round(cor(women$AGEP_A[valid], minutes[valid]), 4)
    )
  }

  rbind(
    check_duration(women$MODMIN_A, "Moderate"),
    check_duration(women$VIGMIN_A, "Vigorous")
  )
}

library(survey)
nhis_combined <- readRDS("data/processed/nhis_2020_2022_2024_combined.rds")

by_year <- function(fun) {
  do.call(rbind, lapply(c(2020, 2022, 2024), fun))
}

weekly <- by_year(function(year) {
  screen_weekly_activity(add_strength_a(make_annual_design(year)), year)
})

results <- list(
  nhis_predictor_screens = list(
    weekly_activity = weekly,
    paired_duration = by_year(screen_duration),
    duration_sensitivity = by_year(check_duration_tail)
  ),
  nhis_women_duration_2020_2022_2024 = list(
    paired_duration = by_year(check_women_duration),
    duration_sensitivity = by_year(check_women_duration_tail)
  ),
  nhis_women_age_duration_2020_2022_2024 = by_year(screen_age_duration)
)

dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
for (key in names(results)) {
  path <- file.path("output/tables", paste0(key, ".rds"))
  if (file.exists(path)) {
    diff <- all.equal(readRDS(path), results[[key]], tolerance = 0)
    if (!isTRUE(diff)) stop(key, ": ", paste(diff, collapse = "; "))
    cat("MATCH:", key, "\n")
  } else {
    saveRDS(results[[key]], path)
    stopifnot(identical(readRDS(path), results[[key]]))
    cat("CREATED:", key, "\n")
  }
}
