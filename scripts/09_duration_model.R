# BUAN 314 | Part 8.2 | Women's annual moderate-session duration models
# From the project root after documenting expectations for both slopes:
# source("scripts/09_duration_model.R")
# This script writes to separate duration_update folders only.
local({
  if (!requireNamespace("ggplot2", quietly=TRUE)) stop("ggplot2 is required.")
  library(ggplot2)
  input <- "data/processed/nhis_2020_2022_2024_combined.rds"
  if (!file.exists(input)) stop("Open the project root containing ",input)
  d <- readRDS(input)
  years <- c(2020L,2022L,2024L)
  stopifnot(nrow(d)==91848L, !anyDuplicated(d[c("SRVY_YR","HHX")]))
  table_dir <- "output/tables/duration_update"
  figure_dir <- "output/figures/duration_update"
  for (folder in c(table_dir,figure_dir)) dir.create(folder,recursive=TRUE,showWarnings=FALSE)
  save_table <- function(x,name) {
    write.csv(x,file.path(table_dir,paste0(name,".csv")),row.names=FALSE)
  }
  # Count exclusions in order so no record is counted twice.
  annual <- function(yr) {
    w <- subset(d, SRVY_YR==yr & SEX_A==2)
    m <- w$MODMIN_A %in% 1:720
    v <- w$VIGMIN_A %in% 1:720
    f <- w$VIGFREQW_A %in% c(0:28,94)
    keep <- m & v & f
    audit <- data.frame(Year=yr,Women=nrow(w),Invalid_moderate_minutes=sum(!m),
                        Then_invalid_vigorous_minutes=sum(m & !v),Valid_both_minutes=sum(m & v),
                        Then_invalid_vigorous_frequency=sum(m & v & !f),Included=sum(keep))
    stopifnot(nrow(w)==sum(!m)+sum(m & !v)+sum(m & v & !f)+sum(keep))
    # As in script 07, 0 denotes less than weekly and 94 denotes never.
    # Among women reporting both session lengths, no one was coded 94.
    z <- data.frame(Year=yr,Moderate=w$MODMIN_A[keep],Vigorous=w$VIGMIN_A[keep],
                    Frequency=ifelse(w$VIGFREQW_A[keep]==94,0,w$VIGFREQW_A[keep]))
    stopifnot(!anyNA(z), !any(w$VIGFREQW_A[keep]==94))
    fit <- lm(Moderate ~ Vigorous + Frequency, data=z, na.action=na.fail)
    b <- unname(coef(fit))
    z$Predicted <- as.numeric(predict(fit,newdata=z))
    z$Residual <- z$Moderate-z$Predicted
    hand <- b[1]+b[2]*z$Vigorous+b[3]*z$Frequency
    stopifnot(nobs(fit)==nrow(z), all(is.finite(b)),
              max(abs(hand-z$Predicted))<1e-7, abs(mean(z$Residual))<1e-7)
    stats <- data.frame(Year=yr,N=nrow(z),Intercept=b[1],Vigorous_minutes_slope=b[2],
                        Weekly_frequency_slope=b[3],R_squared=summary(fit)$r.squared,
                        RMSE_minutes=sqrt(mean(z$Residual^2)))
    estimates <- data.frame(Year=yr,Term=names(coef(fit)),summary(fit)$coefficients,
                            row.names=NULL,check.names=FALSE)
    # Use the first eligible observation in each year, matching script 05's rule.
    a <- z[1,]
    check <- data.frame(Year=yr,Vigorous=a$Vigorous,Frequency=a$Frequency,
                        Intercept=b[1],Minutes_term=b[2]*a$Vigorous,
                        Frequency_term=b[3]*a$Frequency,By_equation=hand[1],
                        By_R=a$Predicted,Actual=a$Moderate,Residual=a$Residual)
    eq <- sprintf("%d   predicted moderate minutes = %.8f %+.8f * vigorous minutes %+.8f * vigorous sessions per week",
                  yr,b[1],b[2],b[3])
    arithmetic <- sprintf("%d   %.6f + (%.6f x %g) + (%.6f x %g) = %.3f min | R %.3f | actual %g | residual %.3f",
                          yr,b[1],b[2],a$Vigorous,b[3],a$Frequency,hand[1],a$Predicted,a$Moderate,a$Residual)
    list(fit=fit,data=z,stats=stats,estimates=estimates,audit=audit,check=check,eq=eq,arithmetic=arithmetic)
  }
  runs <- lapply(years,annual)
  bind <- function(name) do.call(rbind,lapply(runs,"[[",name))
  diag_data <- bind("data")
  results <- bind("stats")
  audit <- bind("audit")
  checks <- bind("check")
  stopifnot(all(results$N==c(4690L,4176L,4929L)),sum(results$N)==13795L,
            all(audit$Then_invalid_vigorous_frequency==c(25,16,26)))
  save_table(results,"model_results")
  save_table(bind("estimates"),"coefficients")
  save_table(audit,"sample_counts")
  save_table(checks,"three_prediction_checks")
  formulae <- c("Annual models",vapply(runs,"[[",character(1),"eq"),
                "One observed example per year, rounded for display",
                vapply(runs,"[[",character(1),"arithmetic"))
  writeLines(formulae,file.path(table_dir,"equations.txt"))
  print(audit,row.names=FALSE)
  print(results,row.names=FALSE,digits=7)
  cat(paste(formulae,collapse="\n"),"\n")
  # Update the three existing cases using the chosen weekly count in B and C.
  # The participant in case A reports vigorous workouts less than once a week.
  shared_count <- 2L
  cases <- data.frame(Case=c("A","B","C"),Vigorous=c(30,30,60),
                      Frequency=c(0,shared_count,shared_count),Moderate_weekly=1L,
                      Vigorous_weekly=c(0L,1L,1L))
  path_b <- "output/tables/nhis_women_strength_classification.rds"
  if (!file.exists(path_b)) stop("Run script 05 first to supply ",path_b)
  binary <- readRDS(path_b)$estimates
  case_table <- do.call(rbind,lapply(seq_along(years),function(i) {
    yr <- years[i]
    z <- runs[[i]]$data
    b <- runs[[i]]$stats
    s <- subset(binary,Year==yr)
    stopifnot(nrow(s)==1L)
    minutes <- b$Intercept+b$Vigorous_minutes_slope*cases$Vigorous+
               b$Weekly_frequency_slope*cases$Frequency
    probability <- s$Intercept+s$Moderate_Weekly*cases$Moderate_weekly+
                   s$Vigorous_Weekly*cases$Vigorous_weekly
    observed <- vapply(seq_len(nrow(cases)), function(j)
      sum(z$Vigorous==cases$Vigorous[j] & z$Frequency==cases$Frequency[j]),integer(1))
    outside <- cases$Vigorous<min(z$Vigorous) | cases$Vigorous>max(z$Vigorous) |
               cases$Frequency<min(z$Frequency) | cases$Frequency>max(z$Frequency) |
               !(cases$Moderate_weekly %in% 0:1) | !(cases$Vigorous_weekly %in% 0:1)
    check_cases <- as.numeric(predict(runs[[i]]$fit,newdata=cases))
    stopifnot(max(abs(minutes-check_cases))<1e-7, all(observed>0), !any(outside))
    data.frame(Year=yr,cases,Predicted_moderate_minutes=minutes,
               Probability_strength_twice_weekly=probability,
               Observations_with_duration_inputs=observed,Outside_observed_range=outside)
  }))
  save_table(case_table,"profile_predictions")
  print(subset(case_table,Year==2024),row.names=FALSE,digits=5)
  count <- function(n) format(n, big.mark = ",", scientific = FALSE, trim = TRUE)
  ink <- "#173545"
  gray <- "#465D69"
  blue <- "#36648B"
  style <- theme_minimal(base_size = 9, base_family = "sans") +
    theme(text = element_text(colour=ink), panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour="#DAE4E7", linewidth=.24),
          axis.text = element_text(size=8.5, colour=ink),
          axis.title = element_text(size=9, colour=gray),
          axis.title.x = element_text(margin=margin(t=5)),
          axis.title.y = element_text(margin=margin(r=4)),
          strip.text = element_text(face="bold",size=9.5,colour=ink),
          panel.spacing = grid::unit(8,"pt"),
          plot.title.position="plot", plot.caption.position="plot",
          plot.title = element_text(size=11.2,face="bold",margin=margin(b=5)),
          plot.subtitle = element_text(size=9,colour=gray,margin=margin(b=7)),
          plot.caption = element_text(size=8,colour=gray,hjust=0,margin=margin(t=8)),
          plot.margin=margin(4,7,4,5), legend.position="top",
          legend.title=element_blank(),legend.text=element_text(size=8.5),
          legend.margin=margin(0,0,2,0),legend.key.height=grid::unit(10,"pt"))
  save_plot <- function(plot, name, height) {
    for (ext in c("pdf","png")) {
      path <- file.path(figure_dir, paste0(name, ".", ext))
      if (ext == "pdf") {
        if (capabilities("cairo")) {
          grDevices::cairo_pdf(path, width=6.5, height=height, family="sans")
        } else {
          grDevices::pdf(path, width=6.5, height=height, useDingbats=FALSE)
        }
      } else {
        grDevices::png(path, width=6.5, height=height, units="in", res=300, bg="white")
      }
      tryCatch(print(plot), finally = grDevices::dev.off())
      stopifnot(file.size(path) > 1000)
    }
    message("Saved ", name, " (PDF and PNG)")
  }

  minutes_axes <- list(scale_x_continuous(breaks=seq(0,600,200)),
                       scale_y_continuous(breaks=seq(0,600,200)),
                       coord_fixed(xlim=c(0,720),ylim=c(0,720)))
  diag_caption <- paste0("NHIS 2020, 2022 and 2024  |  ", count(nrow(diag_data)),
                         " women  |  Separate annual regressions, evaluated in sample.")
  p5 <- ggplot(diag_data, aes(Moderate,Predicted)) +
    geom_abline(slope=1,intercept=0,linetype="dashed",colour=ink,linewidth=.38) +
    geom_point(colour=blue,alpha=.24,size=.85,stroke=0) +
    minutes_axes + facet_wrap(~Year,nrow=1) +
    labs(title="The model underestimated the longest moderate sessions",
         subtitle="A point on the dashed line is an exact prediction.",
         x="Reported moderate activity (minutes per session)", y="Predicted moderate minutes",
         caption=diag_caption) + style
  p6 <- ggplot(diag_data, aes(Predicted,Residual)) +
    geom_hline(yintercept=0,linetype="dashed",colour=ink,linewidth=.38) +
    geom_point(colour=blue,alpha=.24,size=.85,stroke=0) + facet_wrap(~Year,nrow=1) +
    scale_x_continuous(breaks=c(50,150,250,350),limits=range(c(0,365,diag_data$Predicted))) +
    scale_y_continuous(breaks=c(-250,0,250,500),limits=range(c(-360,720,diag_data$Residual))) +
    labs(title="Session lengths varied widely even at similar predictions",
         subtitle="Positive residuals mean reported minutes exceeded the prediction.",
         x="Predicted moderate activity (minutes per session)", y="Residual (minutes)",
         caption=diag_caption) + style

  save_plot(p5,"duration-predictions",3.22)
  save_plot(p6,"duration-residuals",3.22)
  writeLines(capture.output(sessionInfo()),file.path(table_dir,"R_session.txt"))
  message("PASS: 13,795 fitted values match the equations across three years.")
  message("PASS: Figures 5 and 6 saved in ",figure_dir," as PDF and PNG.")
})
