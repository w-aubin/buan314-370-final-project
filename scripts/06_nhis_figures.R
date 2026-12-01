# Rebuild the three NHIS figures from the project root after script 04.
library(ggplot2)
cat(R.version.string, "| ggplot2", as.character(packageVersion("ggplot2")), "\n")
nhis_combined <- readRDS("data/processed/nhis_2020_2022_2024_combined.rds")
screens <- readRDS("output/tables/nhis_predictor_screens.rds")
duration_sensitivity <- screens$duration_sensitivity

duration_pairs <- subset(
  nhis_combined,
  MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720,
  select = c(SRVY_YR, MODMIN_A, VIGMIN_A)
)

duration_pairs$Year <- duration_pairs$SRVY_YR

duration_plot <- ggplot(duration_pairs, aes(x = MODMIN_A, y = VIGMIN_A)) +
  geom_count(colour = "steelblue4", alpha = 0.6) +
  geom_vline(
    data = duration_sensitivity,
    aes(xintercept = Moderate_P99_Minutes),
    linetype = "dashed"
  ) +
  geom_hline(
    data = duration_sensitivity,
    aes(yintercept = Vigorous_P99_Minutes),
    linetype = "dashed"
  ) +
  facet_wrap(~ Year, nrow = 1) +
  coord_equal() +
  scale_size_continuous(name = "Respondents", range = c(1, 7)) +
  labs(
    x = "Moderate activity (minutes per session)",
    y = "Vigorous activity (minutes per session)"
  ) +
  theme_minimal()

women_duration_pairs <- subset(
  nhis_combined,
  SEX_A == 2 & MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720
)

duration_models <- lapply(
  split(women_duration_pairs, women_duration_pairs$SRVY_YR),
  function(dat) lm(MODMIN_A ~ VIGMIN_A, data = dat)
)

diagnostics <- do.call(rbind, lapply(names(duration_models), function(year) {
  fit <- duration_models[[year]]
  data.frame(
    Year = year,
    Actual = model.response(model.frame(fit)),
    Predicted = as.numeric(fitted(fit)),
    Residual = as.numeric(residuals(fit))
  )
}))

actual_plot <- ggplot(diagnostics, aes(x = Actual, y = Predicted)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  geom_point(alpha = 0.2, size = 1, colour = "steelblue4") +
  facet_wrap(~ Year, nrow = 1) +
  coord_fixed(xlim = c(0, 720), ylim = c(0, 720)) +
  labs(
    x = "Actual moderate minutes per session",
    y = "Predicted moderate minutes per session"
  ) +
  theme_minimal()

residual_plot <- ggplot(diagnostics, aes(x = Predicted, y = Residual)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_point(alpha = 0.2, size = 1, colour = "steelblue4") +
  facet_wrap(~ Year, nrow = 1) +
  labs(
    x = "Predicted moderate minutes per session",
    y = "Residual (actual minus predicted minutes)"
  ) +
  theme_minimal()

stopifnot(
  identical(as.integer(table(duration_pairs$Year)), c(10120L, 8962L, 10687L)),
  identical(as.integer(table(diagnostics$Year)), c(4715L, 4192L, 4955L))
)

plots <- list(
  nhis_duration_pairs_by_year = duration_plot,
  nhis_women_duration_predicted_vs_actual = actual_plot,
  nhis_women_duration_residuals = residual_plot
)
figure_dir <- "output/figures"
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
different <- character()
for (name in names(plots)) {
  target <- file.path(figure_dir, paste0(name, ".png"))
  rebuilt <- tempfile(fileext = ".png")
  ggsave(rebuilt, plot = plots[[name]], width = 12, height = 5,
         units = "in", dpi = 300, bg = "white")
  stopifnot(file.size(rebuilt) > 0)
  if (!file.exists(target)) {
    stopifnot(file.copy(rebuilt, target))
    cat("CREATED:", basename(target), "\n")
  } else if (unname(tools::md5sum(rebuilt)) == unname(tools::md5sum(target))) {
    cat("MATCH:", basename(target), "\n")
  } else {
    cat("PNG bytes differ:", basename(target), "\n")
    different <- c(different, name)
  }
}
if (length(different)) stop("Check rendering differences for: ", paste(different, collapse = ", "))
