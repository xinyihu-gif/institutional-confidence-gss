library(haven)
vars <- c("year","id","conbus","conlabor","conlabory","class","age","educ","sex","wrkstat","wtssnrps","vstrat","vpsu","ballot","form","sample")
raw <- read_dta(raw_file, col_select=all_of(vars))
raw <- raw[as.numeric(raw$year) %in% c(2018,2022,2024),]
stopifnot(nrow(raw)==9201L)
tag_label <- function(z) ifelse(is.na(z), paste0(".",haven::na_tag(z)),as.character(as.numeric(z)))
freq <- do.call(rbind,lapply(c("conbus","conlabor","conlabory","class","age","educ","sex","wrkstat","wtssnrps"),function(nm) {
  val <- if (nm=="wtssnrps") ifelse(is.na(raw[[nm]]),"missing",ifelse(as.numeric(raw[[nm]])>0,"positive","nonpositive")) else tag_label(raw[[nm]])
  a <- as.data.frame(table(year=as.numeric(raw$year),code=val),stringsAsFactors=FALSE)
  a$variable <- nm
  a[a$Freq>0,c("year","variable","code","Freq")]
}))
names(freq)[4] <- "n"
write.csv(freq,"diagnostics/raw_code_frequencies.csv",row.names=FALSE)
definitions <- data.frame(variable=vars,label=vapply(vars,function(z) {a<-attr(raw[[z]],"label");if(is.null(a)) "" else a},character(1)))
write.csv(definitions,"diagnostics/variable_definitions.csv",row.names=FALSE)
num <- function(z) as.numeric(z)
d <- data.frame(
  year=factor(num(raw$year),levels=c(2018,2022,2024)),
  id=paste(num(raw$year),num(raw$id),sep="-"),
  bus=num(raw$conbus), labor=num(raw$conlabor), labory=num(raw$conlabory),
  class4=num(raw$class),age=num(raw$age),education=num(raw$educ),
  sex_raw=num(raw$sex),wrk_raw=num(raw$wrkstat),wt=num(raw$wtssnrps),
  vstrat=num(raw$vstrat),vpsu=num(raw$vpsu),ballot=num(raw$ballot),
  form=num(raw$form),sample=num(raw$sample),
  bus_missing=tag_label(raw$conbus), labor_missing=tag_label(raw$conlabor)
)
stopifnot(!anyDuplicated(d$id),all(d$bus[!is.na(d$bus)] %in% 1:3),
          all(d$labor[!is.na(d$labor)] %in% 1:3),
          all(d$class4[!is.na(d$class4)] %in% 1:4),
          all(d$age[!is.na(d$age)] %in% 18:89),
          all(d$education[!is.na(d$education)] %in% 0:20),
          all(d$sex_raw[!is.na(d$sex_raw)] %in% 1:2),
          all(d$wrk_raw[!is.na(d$wrk_raw)] %in% 1:8),
          all(d$wt>0 & is.finite(d$wt)),
          !anyNA(d$vstrat),!anyNA(d$vpsu))
d$class_group <- factor(ifelse(d$class4 %in% 1:2,"Lower/working",
                         ifelse(d$class4 %in% 3:4,"Middle/upper",NA)),
                        levels=c("Middle/upper","Lower/working"))
d$sex <- factor(d$sex_raw,levels=1:2,labels=c("Male","Female"))
d$labor_status <- factor(ifelse(d$wrk_raw %in% c(1,2,3),"Employed",
                         ifelse(d$wrk_raw==4,"Unemployed",
                         ifelse(d$wrk_raw==5,"Retired",
                         ifelse(d$wrk_raw==6,"In school",
                         ifelse(d$wrk_raw==7,"Keeping house",
                         ifelse(d$wrk_raw==8,"Other",NA)))))),
                         levels=c("Employed","Unemployed","Retired","In school","Keeping house","Other"))
d$cov_ok <- complete.cases(d[,c("age","education","sex","labor_status")])
d$bus_ok <- d$bus %in% 1:3
d$labor_ok <- d$labor %in% 1:3
d$bus_low <- as.integer(d$bus==3); d$bus_low[!d$bus_ok] <- NA
d$labor_low <- as.integer(d$labor==3); d$labor_low[!d$labor_ok] <- NA
d$pooled_wt <- d$wt / ave(d$wt,d$year,FUN=sum)
stopifnot(length(unique(d$vstrat))==sum(vapply(split(d$vstrat,d$year),function(x) length(unique(x)),integer(1))))
audit <- do.call(rbind,lapply(c("bus","labor"),function(inst) do.call(rbind,lapply(levels(d$year),function(y) {
  z <- d[d$year==y,]
  ok <- z[[paste0(inst,"_ok")]]
  miss <- z[[paste0(inst,"_missing")]]
  cg <- !is.na(z$class_group)
  data.frame(institution=inst,year=y,total_core=nrow(z),valid_outcome=sum(ok),
    not_asked_or_inapplicable=sum(miss==".i"),
    dont_know=sum(miss==".d"),no_answer=sum(miss==".n"),
    skipped_web=sum(miss==".s"),other_missing=sum(!ok & !(miss %in% c(".i",".d",".n",".s"))),
    valid_class_among_outcome=sum(ok & cg),
    descriptive_n=sum(ok & cg & is.finite(z$wt) & z$wt>0),
    regression_n=sum(ok & cg & z$cov_ok & is.finite(z$wt) & z$wt>0),
    excluded_outcome=sum(!ok),
    excluded_class_after_outcome=sum(ok & !cg),
    excluded_weight_after_class=sum(ok & cg & !(is.finite(z$wt) & z$wt>0)),
    excluded_covariates_after_descriptive=sum(ok & cg & !z$cov_ok))
}))))
write.csv(audit,"tables/sample_audit.csv",row.names=FALSE)
write.csv(d[,c("year","id","bus","labor","labory","class4","class_group","age","education","sex","labor_status","wt","pooled_wt","vstrat","vpsu","form","ballot")],"data/processed/analysis_data.csv",row.names=FALSE)
options(survey.lonely.psu="adjust",survey.adjust.domain.lonely=TRUE)
design <- survey::svydesign(ids=~vpsu,strata=~vstrat,weights=~pooled_wt,data=d,nest=TRUE)
writeLines(c("Core cross-sectional cases only; 2018, 2022, 2024.",
 "WTSSNRPS is used; weights normalized to equal total weight in each year for pooled models.",
 "VSTRAT values are disjoint across the three years; VPSU is nested within VSTRAT.",
 "survey.lonely.psu='adjust'; survey.adjust.domain.lonely=TRUE.",
 "Outcome-specific domains preserve the full survey design.",
 "AGE=18-89 (89 is top-coded), EDUC=0-20 (20 is top-coded).",
 "SEX is coded male/female as supplied; in recent web surveys it combines birth/self report rather than interviewer observation.",
 "WRKSTAT codes 1-3 employed, 4 unemployed, 5 retired, 6 in school, 7 keeping house, 8 other.",
 "2024 CONLABOR is the original 'organized labor' wording on FORM=1; CONLABORY is alternate 'labor unions' on FORM=2."
), "diagnostics/design_and_cleaning.txt")
