# NHIS annual women's numeric and binary models. Reference: base R 4.6.1.
# Run from the project root in a separate R process.
nhis_combined <- readRDS("data/processed/nhis_2020_2022_2024_combined.rds")

women_duration_pairs <- subset(
  nhis_combined,
  SEX_A == 2 & MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720
)

duration_models <- lapply(
  split(women_duration_pairs, women_duration_pairs$SRVY_YR),
  function(dat) lm(MODMIN_A ~ VIGMIN_A, data = dat)
)

duration_model_results <- do.call(rbind, lapply(names(duration_models), function(year) {
  fit <- duration_models[[year]]

  data.frame(
    Year = as.integer(year),
    Paired_N = nobs(fit),
    Intercept = unname(coef(fit)[1]),
    Slope = unname(coef(fit)[2]),
    R_Squared = summary(fit)$r.squared,
    In_Sample_RMSE_Minutes = sqrt(mean(residuals(fit)^2))
  )
}))

check_prediction <- function(year) {
  fit <- duration_models[[year]]
  person <- model.frame(fit)[1, , drop = FALSE]

  intercept <- unname(coef(fit)[1])
  slope <- unname(coef(fit)[2])
  contribution <- slope * person$VIGMIN_A
  by_equation <- intercept + contribution
  by_r <- as.numeric(predict(fit, newdata = person))

  stopifnot(isTRUE(all.equal(by_equation, by_r)))

  data.frame(
    Year = as.integer(year),
    Vigorous_Minutes = person$VIGMIN_A,
    Intercept = intercept,
    Slope_x_Vigorous = contribution,
    Predicted_By_Equation = by_equation,
    Predicted_By_R = by_r,
    Actual_Moderate = person$MODMIN_A,
    Residual = person$MODMIN_A - by_r
  )
}

prediction_check <- do.call(rbind, lapply(names(duration_models), check_prediction))

# Definition A for strength and both at-least-weekly aerobic predictors.
# Subsetting preserves the original record order within each annual model.
strength_data <- subset(
  nhis_combined,
  SEX_A == 2 & STRFREQW_A %in% c(0:28, 94) &
    MODFREQW_A %in% c(0:28, 94) & VIGFREQW_A %in% c(0:28, 94)
)
strength_data$strength_twice_weekly <- as.numeric(strength_data$STRFREQW_A %in% 2:28)
strength_data$moderate_weekly <- as.integer(strength_data$MODFREQW_A %in% 1:28)
strength_data$vigorous_weekly <- as.integer(strength_data$VIGFREQW_A %in% 1:28)
strength_models <- lapply(
  split(strength_data, strength_data$SRVY_YR),
  function(dat) lm(strength_twice_weekly ~ moderate_weekly + vigorous_weekly, data = dat)
)

strength_model_results <- do.call(rbind, lapply(names(strength_models), function(year) {
  fit <- strength_models[[year]]
  b <- coef(fit)
  actual <- model.response(model.frame(fit))

  data.frame(
    Year = as.integer(year),
    N = nobs(fit),
    Intercept = unname(b["(Intercept)"]),
    Moderate_Weekly = unname(b["moderate_weekly"]),
    Vigorous_Weekly = unname(b["vigorous_weekly"]),
    R_Squared = summary(fit)$r.squared,
    Observed_Percent = 100 * mean(actual),
    Mean_Predicted_Percent = 100 * mean(fitted(fit))
  )
}))

check_classification <- function(fit) {
  actual <- model.response(model.frame(fit))
  probability <- fitted(fit)
  predicted <- as.integer(probability >= 0.50)
  outside <- probability < 0 | probability > 1

  labels <- c("Below", "Met")
  counts <- table(
    Predicted = factor(predicted, levels = 0:1, labels = labels),
    Actual = factor(actual, levels = 0:1, labels = labels)
  )

  summary <- c(
    Min_Probability = min(probability),
    Max_Probability = max(probability),
    Outside_0_1_N = sum(outside),
    Outside_0_1_Percent = 100 * mean(outside),
    Accuracy_Percent = 100 * mean(predicted == actual),
    Majority_Baseline_Percent = 100 * max(mean(actual), 1 - mean(actual))
  )

  list(counts = counts, summary = summary)
}

classification_checks <- lapply(strength_models, check_classification)

cases <- data.frame(
  Case = c("A", "B", "C"),
  moderate_weekly = c(1L, 1L, 1L),
  vigorous_weekly = c(0L, 1L, 1L),
  VIGMIN_A = c(30, 30, 60)
)

predict_cases <- function(year) {
  duration_fit <- duration_models[[year]]
  strength_fit <- strength_models[[year]]

  duration_range <- range(model.frame(duration_fit)$VIGMIN_A)
  strength_data <- model.frame(strength_fit)

  data.frame(
    Year = as.integer(year),
    cases,
    Predicted_Moderate_Minutes = predict(duration_fit, newdata = cases),
    Probability_Met_Strength = predict(strength_fit, newdata = cases),
    Outside_Observed_Range =
      cases$VIGMIN_A < duration_range[1] |
      cases$VIGMIN_A > duration_range[2] |
      !(cases$moderate_weekly %in% strength_data$moderate_weekly) |
      !(cases$vigorous_weekly %in% strength_data$vigorous_weekly)
  )
}

case_predictions <- do.call(rbind, lapply(names(duration_models), predict_cases))

results <- list(
  nhis_women_duration_models = duration_model_results,
  nhis_women_duration_prediction_checks = prediction_check,
  nhis_women_strength_classification = list(
    estimates = strength_model_results, checks = classification_checks
  ),
  nhis_women_case_predictions = case_predictions
)

stopifnot(identical(names(duration_models), c("2020", "2022", "2024")),
          identical(names(duration_models), names(strength_models)),
          nrow(case_predictions) == 9L)
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
for (key in names(results)) {
  path <- file.path("output/tables", paste0(key, ".rds"))
  if (file.exists(path)) {
    differences <- all.equal(readRDS(path), results[[key]], tolerance = 0)
    if (!isTRUE(differences)) stop(key, ": ", paste(differences, collapse = "; "))
    cat("MATCH:", key, "\n")
  } else {
    saveRDS(results[[key]], path)
    stopifnot(identical(readRDS(path), results[[key]]))
    cat("CREATED:", key, "\n")
  }
}
