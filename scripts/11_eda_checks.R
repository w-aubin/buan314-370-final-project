# Part 6. Run after run_nhis.R from the project root.
# Tested with R 4.5.0 and survey 4.4-2. Reuses the definitions in 02, 03 and 07.
suppressPackageStartupMessages(library(survey))
raw <- readRDS("data/processed/nhis_2020_2022_2024_combined.rds")
stopifnot(nrow(raw) == 91848L, !anyDuplicated(raw[c("SRVY_YR","HHX")]))
out <- "output/tables"
report <- function(file, row.names=NULL) {
  read.csv(file.path(out,"report_R",paste0(file,".csv")), row.names=row.names,
           check.names=FALSE, fileEncoding="UTF-8")
}
save_table <- function(i,x) {
  stopifnot(nrow(x)>0, !anyNA(x), "N" %in% names(x))
  x$Under_30 <- x$N < 30
  write.csv(x,file.path(out,sprintf("eda_%02d.csv",i)),row.names=FALSE,fileEncoding="UTF-8")
}
domain <- function(year) {
  d <- svydesign(ids=~PPSU,strata=~PSTRAT,weights=~WTFA_A,nest=TRUE,
                 data=subset(raw, SRVY_YR == year))
  d <- update(d, met=ifelse(STRFREQW_A %in% 2:28, 1,
                ifelse(STRFREQW_A %in% c(0,1,94),0,NA_real_)),
              valid_aerobic=MODFREQW_A %in% c(0:28,94) & VIGFREQW_A %in% c(0:28,94),
              m=MODFREQW_A %in% 1:28, v=VIGFREQW_A %in% 1:28)
  subset(d, SEX_A == 2)
}
rate <- function(d) {
  est <- svymean(~met,d)
  ci <- 100*confint(est,df=degf(d))
  data.frame(N=nrow(d$variables),Met=sum(d$variables$met),
             Weighted_pct=100*as.numeric(coef(est)),CI_low=ci[1],CI_high=ci[2])
}
w <- domain(2024)
s <- subset(w,!is.na(met))
q1 <- rate(s)
q1$Below <- q1$N-q1$Met
q1$Below_pct <- 100-q1$Weighted_pct
save_table(1,q1)
a <- subset(w$variables, AGEP_A %in% 18:85)
age <- a$AGEP_A
bands <- function(cuts,labels,kind) {
  counts <- table(cut(age,breaks=cuts,labels=labels,right=FALSE))
  data.frame(Grouping=kind,Band=names(counts),N=as.integer(counts),Total=length(age),
    Sample_pct=100*as.numeric(counts)/length(age),All_Q1=unname(quantile(age,.25)),
    All_median=median(age),All_Q3=unname(quantile(age,.75)))
}
q2 <- rbind(bands(c(18,25,35,45,55,86),c("18-24","25-34","35-44","45-54","55+"),"Main"),
            bands(c(18,25,35,45,55,65,75,85,86),c("18-24","25-34","35-44","45-54",
                  "55-64","65-74","75-84","85+"),"Detail"))
save_table(2,q2)
b <- subset(w,valid_aerobic)
tab <- svytable(~m+v,b)
nums <- as.integer(with(b$variables,table(m,v)))
labels <- c("Neither","Moderate only","Vigorous only","Both")
q3 <- data.frame(Activity=labels,N=nums,Total=sum(nums),Weighted_pct=100*as.numeric(prop.table(tab)))
q3 <- rbind(q3,data.frame(Activity=c("Any weekly among all","Moderate only among active"),
           N=c(sum(nums[-1]),nums[2]),Total=c(sum(nums),sum(nums[-1])),
           Weighted_pct=c(100*sum(tab[-1])/sum(tab),100*tab[2]/sum(tab[-1]))))
save_table(3,q3)
ag <- report("women_age")
ac <- report("women_activity")
ag$N <- ag$Valid_Responses
ac$N <- ac$Valid_Responses
ag$Valid_Responses <- ac$Valid_Responses <- NULL
save_table(4,subset(ag,Year==2024))
q5 <- subset(ag,Age_Group=="55+")
q5$Change_from_2020_pp <- q5$Weighted_Percent-q5$Weighted_Percent[q5$Year==2020]
save_table(5,q5)
ag$Rank_in_year <- ave(-ag$Weighted_Percent,ag$Year,FUN=rank)
save_table(6,ag)
save_table(7,subset(ac,Year==2024))
q8 <- subset(ac,Weekly_Activity %in% c("Neither","Both"))
gap <- function(y) {
  t <- subset(ac,Year==y)
  with(t,Weighted_Percent[Weekly_Activity=="Both"]-Weighted_Percent[Weekly_Activity=="Neither"])
}
q8$Both_minus_neither_pp <- vapply(q8$Year,gap,numeric(1))
save_table(8,q8)
joint <- subset(a,!is.na(met))
q9 <- do.call(rbind,lapply(0:1,function(k){
  v <- joint$AGEP_A[joint$met==k]
  data.frame(Strength=c("Below","Met")[k+1],N=length(v),Q1=unname(quantile(v,.25)),
             Median=median(v),Q3=unname(quantile(v,.75)),Top_code_85_plus=sum(v==85))
}))
save_table(9,q9)
r <- report("correlations_2024",1)
n <- report("correlation_counts_2024",1)
freq <- ifelse(joint$STRFREQW_A==94,0,joint$STRFREQW_A)
q10 <- data.frame(N=nrow(joint),Age_frequency_r=cor(joint$AGEP_A,freq),
                  Never=sum(joint$STRFREQW_A==94),Less_than_weekly=sum(joint$STRFREQW_A==0),
                  Coded_zero=sum(freq==0),Age_threshold_r=cor(joint$AGEP_A,joint$met))
save_table(10,q10)
q11 <- do.call(rbind,lapply(c(2020,2022,2024),function(y){
  dy <- domain(y)
  strength <- subset(dy,!is.na(met))
  full <- rate(strength)
  complete <- rate(subset(strength,valid_aerobic))
  missing <- rate(subset(strength,!valid_aerobic))
  stopifnot(full$N==complete$N+missing$N,full$Met==complete$Met+missing$Met,
            complete$N==sum(ac$N[ac$Year==y]))
  data.frame(Year=y,Sample=c("Valid strength","All three","Excluded for incomplete aerobic responses"),
             rbind(full,complete,missing),Complete_minus_full_pp=complete$Weighted_pct-full$Weighted_pct)
}))
save_table(11,q11)
drivers <- c("Age","Moderate minutes","Vigorous minutes","Moderate frequency",
             "Vigorous frequency","Moderate weekly","Vigorous weekly")
q12 <- data.frame(Measure=drivers,N=as.integer(n[drivers,"Strength 2+/week"]),
                  r=r[drivers,"Strength 2+/week"])
save_table(12,q12[order(-q12$r),])
stopifnot(q1$N==17050, length(age)==17609, sum(nums)==16911,
          sum(q9$N)==sum(ag$N[ag$Year==2024]),sum(ag$N)==47903,
          q9$N[2]==sum(ag$Met_Threshold[ag$Year==2024]),
          abs(q10$Age_frequency_r-r["Age","Strength frequency"])<1e-10,
          abs(q10$Age_threshold_r-q12$r[1])<1e-10,
          q12$N[1]==nrow(joint), q12$Measure[which.max(q12$r)]=="Vigorous weekly")
message("PASS: 12 exploration tables. Counts and correlations agree with the report outputs.")
