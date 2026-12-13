# Part 11.1 | Populate the hand-written interactive report. Run after scripts 01-09.
# Base R only. No raw files changed. HTML, CSS and JS live in docs/index.html.
local({
  page <- "docs/index.html"
  html <- readLines(page,encoding="UTF-8",warn=FALSE)
  tab <- function(n,folder="report_R",...) read.csv(
    file.path("output/tables",folder,paste0(n,".csv")),check.names=FALSE,fileEncoding="UTF-8",...)
  revised <- function(n) tab(n,"duration_update")
  d <- readRDS("data/processed/nhis_2020_2022_2024_combined.rds")
  a <- tab("women_age")
  f <- tab("women_activity")
  p <- tab("duration_pair_counts")
  cutoffs <- tab("duration_percentiles")
  q <- tab("probabilities_by_outcome")
  corr <- tab("correlations_2024",row.names=1)
  n <- tab("correlation_counts_2024",row.names=1)
  models <- revised("model_results")
  checks <- revised("three_prediction_checks")
  cases <- subset(revised("profile_predictions"),Year==2024)
  binary <- readRDS("output/tables/nhis_women_strength_classification.rds")
  b <- subset(binary$estimates,Year==2024)
  cm <- binary$checks[["2024"]]$counts
  w <- subset(d,SEX_A==2 & MODMIN_A %in% 1:720 & VIGMIN_A %in% 1:720 &
                VIGFREQW_A %in% c(0:28,94))
  stopifnot(!any(w$VIGFREQW_A==94),nrow(w)==13795L)
  g <- aggregate(list(N=rep(1L,nrow(w))),w[c("SRVY_YR","MODMIN_A","VIGMIN_A","VIGFREQW_A")],sum)
  # Weighted repetition exactly reproduces overlapping observations without identifiers.
  m <- models[match(g$SRVY_YR,models$Year),]
  yhat <- m$Intercept+m$Vigorous_minutes_slope*g$VIGMIN_A+m$Weekly_frequency_slope*g$VIGFREQW_A
  for (j in seq_len(nrow(models))) {
    use <- g$SRVY_YR==models$Year[j]
    stopifnot(sum(g$N[use])==models$N[j],
              abs(sqrt(weighted.mean((g$MODMIN_A[use]-yhat[use])^2,g$N[use]))-models$RMSE_minutes[j])<1e-7)
  }
  stopifnot(nrow(d)==91848, nrow(a)==15, sum(a$Valid_Responses)==47903,
            nrow(p)==1443,sum(p$Responses)==29769, nrow(g)==2731,
            identical(dim(corr),c(9L,9L)), identical(dim(n),dim(corr)),
            abs(corr[2,3]-.29949494535)<1e-8,n[2,3]==4955,
            sum(q$N)==b$N,cm[1,2]==sum(q$N[q$Outcome=="Met twice weekly" & q$Probability<.5]),
            all(abs(checks$By_equation-checks$By_R)<1e-7))
  # JSON primitives for this dataset of finite numeric values and short text labels.
  vec <- function(v) {
    if (is.numeric(v)) {
      stopifnot(all(is.finite(v)))
      return(sprintf("%.15g",v))
    }
    stopifnot(!anyNA(v), !any(grepl("<",v,fixed=TRUE)))
    encodeString(as.character(v),quote='"')
  }
  arr <- function(v) paste0("[",paste(v,collapse=","),"]")
  rows <- function(t) arr(paste0("[",do.call(paste,c(unname(lapply(t,vec)),list(sep=","))),"]"))
  data <- list(
    adults=nrow(d),ages=rows(a[c("Year","Age_Group","Valid_Responses","Weighted_Percent","CI_Lower","CI_Upper")]),
    activity=rows(f[c("Year","Weekly_Activity","Valid_Responses","Weighted_Percent")]),
    pairs=rows(p),tails=rows(cutoffs),labels=arr(vec(rownames(corr))),cor=rows(corr),counts=rows(n),
    women=sum(d$SEX_A==2 & d$SRVY_YR==2024,na.rm=TRUE),
    diagnostic=rows(g),models=rows(models),checks=rows(checks[c("Year","Vigorous","Frequency","By_R","Actual","Residual")]),
    cases=rows(cases[c("Case","Vigorous","Frequency","Predicted_moderate_minutes","Probability_strength_twice_weekly")]),
    groups=rows(q),confusion=rows(as.data.frame.matrix(cm)),binary=rows(b),
    outside=binary$checks[["2024"]]$summary[["Outside_0_1_N"]])
  json <- paste0("{",paste(paste0('"',names(data),'":',unlist(data)),collapse=",\n"),"}")
  dir.create("output/interactive",recursive=TRUE,showWarnings=FALSE)
  writeLines(enc2utf8(json),"output/interactive/data.json",useBytes=TRUE)
  insert <- function(x,id,value) {
    i <- which(x==paste0('<script id="',id,'" type="application/json">'))
    stopifnot(length(i)==1L)
    j <- min(which(x=="</script>" & seq_along(x)>i))
    c(x[seq_len(i)],value,x[j:length(x)])
  }
  html <- insert(html,"data",json)
  # Embed the matching PDF for offline download. Base64 is an attachment only.
  pdf <- "report/static/report.pdf"
  if (file.exists(pdf)) {
    bytes <- as.integer(readBin(pdf,"raw",n=file.size(pdf)))
    pad <- (3-length(bytes)%%3)%%3
    s <- matrix(c(bytes,rep(0,pad)),nrow=3)
    digits <- c(LETTERS,letters,0:9,"+","/")
    vals <- as.vector(rbind(s[1,]%/%4,(s[1,]%%4)*16+s[2,]%/%16,(s[2,]%%16)*4+s[3,]%/%64,s[3,]%%64))
    chars <- digits[vals+1L]
    if(pad>0) chars[length(chars)-seq_len(pad)+1L] <- "="
    html <- insert(html,"attachment",paste0('"',paste(chars,collapse=""),'"'))
  } else message("Keeping the existing PDF attachment. Supply report/static/report.pdf to refresh it.")
  writeLines(enc2utf8(html),page,useBytes=TRUE)
  print(data.frame(View=c("Age and explorer","Age trends","Activity","Aerobic pairs","Correlations",
                          "Prediction","Residual","Classification","Cases"),
                   Entries=c(15,15,nrow(f),nrow(p),length(as.matrix(corr)),nrow(g),nrow(g),nrow(q),nrow(cases))))
  print(a[(a$Year==2024 & a$Age_Group %in% c("55+",unique(a$Age_Group)[3])) |
            (a$Year==2020 & a$Age_Group=="55+"),c(1,2,3,6,8,9)],row.names=FALSE)
  message("PASS: 7 figures. ",file.size("output/interactive/data.json")," data bytes. ",file.size(page)," HTML bytes.")
})
