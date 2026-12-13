# BUAN 314 | Part 8.1 | Comparing candidates before the revised regression
# Run from your project root with source("scripts/08_duration_screen.R").
# Base R only. No model is fitted. The data and scripts 01-07 are unchanged.
local({
  path <- "data/processed/nhis_2020_2022_2024_combined.rds"
  if (!file.exists(path)) stop("Open your BUAN project first. Cannot find ",path)
  d <- readRDS(path)
  years <- c(2020, 2022, 2024)
  stopifnot(nrow(d) == 91848L, !anyDuplicated(d[c("SRVY_YR","HHX")]))
  # Match script 07. Code 0 means less than once a week and 94 means never.
  # Both are zero for this numeric measure. Other special codes stay missing.
  freq <- function(x) ifelse(x %in% 94, 0, ifelse(x %in% 0:28,x,NA_real_))
  one_year <- function(yr) {
    w <- subset(d, SRVY_YR == yr & SEX_A == 2)
    # Original duration sample used in script 05.
    z <- subset(w, MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720)
    v <- freq(z$VIGFREQW_A)
    candidates <- list(
      "Vigorous sessions per week" = v,
      "Age in years" = ifelse(z$AGEP_A %in% 18:85,z$AGEP_A,NA_real_),
      "Vigorous activity at least weekly" = as.numeric(v >= 1),
      "Moderate sessions per week" = freq(z$MODFREQW_A),
      "Strength sessions per week" = freq(z$STRFREQW_A)
    )
    # Each row screens just one possible addition to vigorous minutes.
    rows <- lapply(names(candidates), function(label) {
      x <- candidates[[label]]
      ok <- !is.na(x)
      r1 <- cor(x[ok],z$MODMIN_A[ok])
      r2 <- cor(x[ok],z$VIGMIN_A[ok])
      data.frame(Year=yr, Candidate=label, Original_N=nrow(z),
                 Usable_N=sum(ok), Additional_exclusions=sum(!ok),
                 r_moderate_minutes=r1, r_vigorous_minutes=r2,
                 Above_080_with_vigorous_minutes=abs(r2) > 0.80)
    })
    # Compare against the heat map sample, which does not require vigorous minutes.
    f <- freq(w$VIGFREQW_A)
    both <- w$MODMIN_A %in% 1:720 & !is.na(f)
    sample_check <- data.frame(
      Year=yr, Women=nrow(w), Heatmap_pair_N=sum(both),
      Pair_r=cor(w$MODMIN_A[both],f[both]),
      Original_duration_N=nrow(z),
      Original_duration_r=cor(z$MODMIN_A,z$VIGMIN_A),
      With_frequency_N=sum(!is.na(v)),
      With_frequency_r=cor(z$MODMIN_A,v,use="complete.obs"))
    list(screen=do.call(rbind,rows),samples=sample_check)
  }
  results <- lapply(years,one_year)
  screens <- do.call(rbind,lapply(results,"[[","screen"))
  samples <- do.call(rbind,lapply(results,"[[","samples"))
  stopifnot(all(samples$Original_duration_N == c(4715,4192,4955)),
            all(samples$With_frequency_N == c(4690,4176,4929)),
            samples$Heatmap_pair_N[3]==11941,
            round(samples$Pair_r[3],3)==0.106,
            round(samples$With_frequency_r[3],4)==0.1003,
            all(screens$Usable_N + screens$Additional_exclusions == screens$Original_N))
  folder <- "output/tables/duration_screen"
  dir.create(folder,recursive=TRUE,showWarnings=FALSE)
  write.csv(screens,file.path(folder,"candidates.csv"),row.names=FALSE)
  write.csv(samples,file.path(folder,"samples.csv"),row.names=FALSE)
  print(samples, row.names=FALSE, digits=4)
  print(subset(screens,Year==2024,select=c(Candidate,Usable_N,Additional_exclusions,
        r_moderate_minutes,r_vigorous_minutes)),row.names=FALSE,digits=4)
  message("PASS: candidate correlations checked for three years. No regression fitted.")
})
