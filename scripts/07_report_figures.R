# BUAN 314 | Seven report figures. Run from the project root after scripts 01-05.
# All computations and graphics use R. This script reads the saved survey and
# model results without changing the processed data or the earlier outputs.
local({
  if (!requireNamespace("ggplot2", quietly = TRUE)) stop("ggplot2 is required.")
  library(ggplot2)
  input <- "data/processed/nhis_2020_2022_2024_combined.rds"
  if (!file.exists(input)) stop("Open the project root containing ", input, " first.")
  read_table <- function(name) {
    path <- file.path("output", "tables", paste0(name, ".rds"))
    if (!file.exists(path)) stop("Missing ", path, ". Run scripts 02-05 first.")
    readRDS(path)
  }
  d <- readRDS(input)
  age <- read_table("nhis_age_results_2020_2022_2024")$women
  activity <- read_table("nhis_activity_groups_2020_2022_2024")$women_groups
  tails <- read_table("nhis_predictor_screens")$duration_sensitivity
  duration <- read_table("nhis_women_duration_models")
  classification <- read_table("nhis_women_strength_classification")
  cases <- read_table("nhis_women_case_predictions")
  stopifnot(nrow(d) == 91848L, !anyDuplicated(d[c("SRVY_YR", "HHX")]),
            identical(as.integer(table(d$SRVY_YR)), c(31568L,27651L,32629L)))

  figure_dir <- file.path("output","figures","report_R")
  table_dir <- file.path("output","tables","report_R")
  for (path in c(figure_dir, table_dir)) dir.create(path, recursive = TRUE, showWarnings = FALSE)
  csv <- function(x, name, rows = FALSE) {
    write.csv(x, file.path(table_dir, paste0(name, ".csv")), row.names = rows,
              fileEncoding = "UTF-8")
  }
  check <- function(observed, expected, tolerance = 1e-7) {
    stopifnot(length(observed) == length(expected), all(is.finite(observed)),
              all(abs(as.numeric(observed) - as.numeric(expected)) < tolerance))
  }
  years <- c(2020L,2022L,2024L)
  count <- function(n) format(n, big.mark = ",", scientific = FALSE, trim = TRUE)
  pct <- function(x) sprintf("%.1f%%", x)
  ticks <- function(x) paste0(x, "%")
  ink <- "#173545"
  gray <- "#465D69"
  blue <- "#36648B"
  teal <- "#00776E"
  orange <- "#A34416"
  csv(data.frame(role=c("text","secondary","reference or below twice weekly","55+","met"),
                 color=c(ink,gray,blue,teal,orange)), "palette")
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

  # 1-2. Keep the survey design estimates and intervals from script 02.
  age <- age[order(age$Year, age$Age_Group), ]
  age$Age_Group <- factor(age$Age_Group, levels=unique(age$Age_Group))
  age$Highlight <- age$Age_Group == "55+"
  for (yr in years) {
    sample <- subset(d, SRVY_YR == yr & SEX_A == 2 & AGEP_A %in% 18:85 &
                       STRFREQW_A %in% c(0:28,94))
    band <- cut(sample$AGEP_A, breaks=c(18,25,35,45,55,86), right=FALSE)
    current <- subset(age, Year == yr)
    check(table(band), current$Valid_Responses)
    proportions <- vapply(split(sample, band), function(x)
      100 * weighted.mean(x$STRFREQW_A >= 2 & x$STRFREQW_A <= 28, x$WTFA_A), numeric(1))
    check(proportions, current$Weighted_Percent, .000051)
  }
  csv(age, "women_age")
  print(age[c("Year","Age_Group","Valid_Responses","Weighted_Percent","CI_Lower","CI_Upper")],
        row.names=FALSE)
  recent <- subset(age, Year == 2024)
  tones <- c("FALSE"=blue, "TRUE"=teal)
  p1 <- ggplot(recent, aes(Age_Group, Weighted_Percent)) +
    geom_col(aes(fill=Highlight), width=.61, show.legend=FALSE) +
    geom_errorbar(aes(ymin=CI_Lower, ymax=CI_Upper), width=.19, linewidth=.42, colour=ink) +
    geom_text(aes(y=Weighted_Percent*.52,label=pct(Weighted_Percent)),
              colour="white",fontface="bold",size=3.5) +
    scale_fill_manual(values=tones) +
    scale_y_continuous(limits=c(0,40),breaks=seq(0,40,10),labels=ticks,expand=c(0,0)) +
    labs(title="Women 55 and older had the lowest participation rate",
         subtitle="U.S. women reporting strength training at least twice a week, 2024",
         x="Age group (years)",y="Share of women",
         caption=paste0("NHIS 2024  |  ",count(sum(recent$Valid_Responses)),
                        " women  |  Survey-weighted estimates with 95% confidence intervals.")) +
    style + theme(panel.grid.major.x=element_blank())
  p2 <- ggplot(age, aes(Year,Weighted_Percent,colour=Highlight,group=Age_Group)) +
    geom_line(linewidth=.78) + geom_point(size=1.8) +
    geom_text(aes(label=sprintf("%.1f",Weighted_Percent)), nudge_y=2.4,
              colour=ink, size=2.7, fontface="bold") +
    facet_wrap(~Age_Group,nrow=1) +
    scale_colour_manual(values=tones,guide="none") +
    scale_x_continuous(breaks=years,labels=c("'20","'22","'24"),expand=expansion(add=.88)) +
    scale_y_continuous(limits=c(15,43),breaks=c(20,30,40),labels=ticks) +
    labs(title="Twice-weekly training rose in both the 45-54 and 55+ groups",
         subtitle="Share of women strength training at least twice weekly, by age in years",
         x="Survey year",y="Share of women",
         caption=paste0("NHIS 2020, 2022 and 2024  |  ",count(sum(age$Valid_Responses)),
                        " women  |  Each year uses its own survey weights.")) +
    style + theme(panel.grid.major.x=element_blank())

  # 3. Group repeated pairs of identical session lengths to show their frequency.
  pairs <- subset(d, MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720,
                  select=c(SRVY_YR, SEX_A, MODMIN_A, VIGMIN_A))
  names(pairs) <- c("Year","Sex","Moderate","Vigorous")
  check(table(pairs$Year), tails$Full_N)
  bubbles <- aggregate(list(Responses=rep(1L,nrow(pairs))),
                       pairs[c("Year","Moderate","Vigorous")],sum)
  csv(bubbles,"duration_pair_counts")
  csv(tails,"duration_percentiles")
  print(tails, row.names=FALSE)
  for (yr in years) {
    both <- subset(pairs,Year == yr)
    ref <- subset(tails,Year == yr)
    check(cor(both$Moderate,both$Vigorous), ref$Full_r, .000051)
    check(quantile(both$Moderate,.99), ref$Moderate_P99_Minutes)
    check(quantile(both$Vigorous,.99), ref$Vigorous_P99_Minutes)
  }
  minutes_axes <- list(scale_x_continuous(breaks=seq(0,600,200)),
                       scale_y_continuous(breaks=seq(0,600,200)),
                       coord_fixed(xlim=c(0,720),ylim=c(0,720)))
  p3 <- ggplot(bubbles,aes(Moderate,Vigorous)) +
    geom_point(aes(size=Responses),alpha=.62,colour=blue,stroke=0) +
    scale_size_continuous(range=c(.62,5.5),guide="none") +
    geom_vline(data=tails,aes(xintercept=Moderate_P99_Minutes),
               colour=ink,linetype="dashed",linewidth=.34) +
    geom_hline(data=tails,aes(yintercept=Vigorous_P99_Minutes),
               colour=ink,linetype="dashed",linewidth=.34) +
    minutes_axes + facet_wrap(~Year,nrow=1) +
    labs(title="Longer moderate sessions tended to accompany longer vigorous ones",
         subtitle="Larger circles indicate more adults. Dashed lines mark the 99th percentiles.",
         x="Moderate activity (minutes per session)",y="Vigorous minutes per session",
         caption=paste0("NHIS 2020, 2022 and 2024  |  ",count(nrow(pairs)),
                        " adults reporting both durations.")) + style

  # 4. Each correlation uses responses valid for those two measures.
  w <- subset(d, SRVY_YR == 2024 & SEX_A == 2)
  valid <- function(x, codes) ifelse(x %in% codes, x, NA_real_)
  frequency <- function(x) ifelse(x %in% 94, 0, valid(x,0:28))
  metrics <- data.frame(
    age=valid(w$AGEP_A,18:85), moderate=valid(w$MODMIN_A,1:720),
    vigorous=valid(w$VIGMIN_A,1:720), mod_freq=frequency(w$MODFREQW_A),
    vig_freq=frequency(w$VIGFREQW_A), strength_freq=frequency(w$STRFREQW_A))
  metrics$mod_week <- as.integer(metrics$mod_freq >= 1)
  metrics$vig_week <- as.integer(metrics$vig_freq >= 1)
  metrics$strength_twice <- as.integer(metrics$strength_freq >= 2)
  corr <- cor(metrics,use="pairwise.complete.obs")
  n <- crossprod(!is.na(as.matrix(metrics)))
  labels <- c("Age","Moderate minutes","Vigorous minutes","Moderate frequency",
              "Vigorous frequency","Strength frequency","Moderate weekly",
              "Vigorous weekly","Strength 2+/week")
  dimnames(corr) <- dimnames(n) <- list(labels,labels)
  stopifnot(nrow(w)==17639, all(is.finite(corr)),isSymmetric(corr))
  check(n[1:2,3], c(5179,4955))
  check(round(corr[2,3],7),.2994949)
  csv(corr,"correlations_2024",TRUE)
  csv(n,"correlation_counts_2024",TRUE)
  # These lower triangles supply the report's Table 6 and Appendix Table A2.
  tex_rows <- function(mat, format_one, filename) {
    names_tex <- c(labels[1:8],"Strength twice weekly")
    lines <- vapply(seq_along(names_tex), function(i) {
      entries <- rep("", ncol(mat))
      entries[seq_len(i)] <- vapply(mat[i,seq_len(i)], format_one, character(1))
      paste0(i,". ",names_tex[i]," & ",paste(entries,collapse=" & ")," \\\\")
    }, character(1))
    writeLines(lines, file.path(table_dir,filename))
  }
  tex_rows(corr,function(x) sprintf("$%.3f$",x),"correlation_rows.tex")
  tex_rows(n,count,"correlation_count_rows.tex")
  print(round(corr,3))
  print(n)
  cells <- expand.grid(row=seq_along(labels), col=seq_along(labels))
  cells$r <- as.vector(corr)
  cells$N <- as.vector(n)
  strong <- subset(cells,row<col & abs(r)>=.2)
  strong <- strong[order(-abs(strong$r)),]
  ranked <- data.frame(First=labels[strong$row],Second=labels[strong$col],r=strong$r,N=strong$N)
  csv(ranked,"correlations_at_least_020")
  print(ranked,row.names=FALSE)
  short <- c("Age","Mod.\nmin","Vig.\nmin","Mod.\nfreq.","Vig.\nfreq.","Str.\nfreq.",
             "Mod.\nweekly","Vig.\nweekly","Str.\n2+/wk")
  cells$display <- sprintf("%.2f",ifelse(abs(cells$r)<.005,0,cells$r))
  p4 <- ggplot(cells,aes(col,10-row)) +
    geom_tile(aes(fill=r),colour="white",linewidth=.35) +
    geom_text(aes(label=display,colour=abs(r)>.65),fontface="bold",size=2.9) +
    scale_colour_manual(values=c("TRUE"="white","FALSE"=ink),guide="none") +
    scale_fill_gradient2(low="#983C11",mid="#FCFDFD",high="#145C83",midpoint=0,
                         limits=c(-1,1),breaks=c(-1,0,1),labels=c("-1  Negative","0","Positive  +1"),
                         guide=guide_colourbar(theme=theme(legend.key.width=grid::unit(2.8,"in"),
                                               legend.key.height=grid::unit(.10,"in")))) +
    scale_x_continuous(breaks=1:9,labels=short,position="top",expand=c(0,0)) +
    scale_y_continuous(breaks=1:9,labels=rev(labels),expand=c(0,0)) +
    labs(title="Age had little linear association with aerobic session length",
         subtitle="Unweighted Pearson correlations among women in 2024",x=NULL,y=NULL,
         caption=sprintf("NHIS 2024  |  %s women before exclusions  |  %s to %s valid responses per pair.",
                         count(nrow(w)), count(min(n)),count(max(n[upper.tri(n)])))) +
    style + theme(legend.position="bottom",panel.grid=element_blank(),axis.text.x=element_text(size=7.8))

  # 5-6. Use the annual coefficients from script 05 at their saved precision.
  diag_data <- subset(pairs, Sex == 2)
  model_rows <- duration[match(diag_data$Year,duration$Year),]
  diag_data$Predicted <- model_rows$Intercept + model_rows$Slope * diag_data$Vigorous
  diag_data$Residual <- diag_data$Moderate - diag_data$Predicted
  for (yr in years) {
    records <- subset(diag_data, Year == yr)
    model <- subset(duration, Year == yr)
    check(nrow(records),model$Paired_N)
    check(sqrt(mean(records$Residual^2)),model$In_Sample_RMSE_Minutes)
    check(1-sum(records$Residual^2)/sum((records$Moderate-mean(records$Moderate))^2),model$R_Squared)
  }
  csv(duration,"report_duration_models")
  duration_checks <- read_table("nhis_women_duration_prediction_checks")
  csv(duration_checks,"report_duration_checks")
  print(duration_checks,row.names=FALSE)
  csv(cases,"report_case_predictions")
  print(duration,row.names=FALSE)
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
    scale_x_continuous(breaks=c(50,150,250,350),limits=c(0,365)) +
    scale_y_continuous(breaks=c(-250,0,250,500),limits=c(-360,720)) +
    labs(title="Session lengths varied widely even at similar predictions",
         subtitle="Residual = reported minutes minus predicted minutes. Positive values indicate underprediction.",
         x="Predicted moderate activity (minutes per session)", y="Residual (minutes)",
         caption=diag_caption) + style

  # 7. Group predicted probabilities by the actual outcome, with each outcome
  # as its own denominator. Verify every group against scripts 03 and 05.
  binary <- na.omit(metrics[c("mod_week","vig_week","strength_twice")])
  b <- subset(classification$estimates, Year==2024)
  probs <- with(binary, b$Intercept + b$Moderate_Weekly*mod_week + b$Vigorous_Weekly*vig_week)
  actual <- binary$strength_twice
  cm <- table(factor(probs>=.5,levels=c(FALSE,TRUE)),factor(actual,levels=0:1))
  check(cm,classification$checks[["2024"]]$counts)
  check(mean(probs),mean(actual))
  check(sum(probs<0 | probs>1),0)
  q <- subset(activity,Year==2024)
  names4 <- c("Neither","Moderate only","Vigorous only","Both")
  q <- q[match(names4,q$Weekly_Activity),]
  code <- 1 + binary$mod_week + 2*binary$vig_week
  check(tabulate(code,4),q$Valid_Responses)
  check(tabulate(code[actual==1],4),q$Met_Threshold)
  fitted_by_group <- as.numeric(tapply(probs,code,mean))
  outcomes <- c("Below twice weekly","Met twice weekly")
  by_group <- data.frame(Activity=rep(names4,2),Probability=rep(fitted_by_group,2),
                         Outcome=factor(rep(outcomes,each=4),levels=outcomes),
                         N=c(q$Valid_Responses-q$Met_Threshold,q$Met_Threshold))
  by_group$Percent <- with(by_group,100*N/ave(N,Outcome,FUN=sum))
  check(tapply(by_group$Percent,by_group$Outcome,sum),c(100,100))
  csv(by_group,"probabilities_by_outcome")
  csv(activity,"women_activity")
  print(by_group,row.names=FALSE)
  missed <- 100 * cm[1,2]/sum(cm[,2])
  position <- position_dodge(width=.76)
  p7 <- ggplot(by_group,aes(factor(Activity,levels=names4),Percent,fill=Outcome)) +
    geom_col(position=position,width=.70) +
    geom_text(aes(label=pct(Percent),colour=Outcome),position=position,
              vjust=-.45,size=2.8,fontface="bold",show.legend=FALSE) +
    scale_fill_manual(values=c(blue,orange)) +
    scale_colour_manual(values=c(blue,orange), guide="none") +
    scale_y_continuous(breaks=seq(0,60,20),labels=ticks,limits=c(0,63),expand=c(0,0)) +
    scale_x_discrete(labels=paste0(pct(100*fitted_by_group),"\n",names4)) +
    labs(title=paste("The model missed",pct(missed),"of women who trained twice weekly or more"),
         subtitle="Share within each reported strength-training group",
         x="Predicted probability and weekly aerobic activity",y="Share within group",
         caption=sprintf("NHIS 2024  |  %s women below the threshold and %s who met it  |  Unweighted.",
                         count(sum(actual==0)),count(sum(actual==1)))) +
    style + theme(panel.grid.major.x=element_blank())

  save_plot(p1,"age-2024",3.05)
  save_plot(p2,"age-trend",3.12)
  save_plot(p3,"aerobic-sessions",3.22)
  save_plot(p4,"correlations",5.70)
  save_plot(p5,"duration-predictions",3.22)
  save_plot(p6,"duration-residuals",3.22)
  save_plot(p7,"classification",3.45)
  writeLines(capture.output(sessionInfo()),file.path(table_dir,"R_session.txt"))
  message("PASS: 7 figures saved as PDF and PNG in ", figure_dir)
  message("PASS: 2024 strength model missed ", count(cm[1,2]), " of ", count(sum(cm[,2])),
          " women meeting the threshold (", pct(missed), ").")
})
