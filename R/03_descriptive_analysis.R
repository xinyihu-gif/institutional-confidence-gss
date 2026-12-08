library(survey)
descriptive <- list(); contrasts <- list()
for (inst in c("bus","labor")) {
  ok <- paste0(inst,"_ok"); low <- paste0(inst,"_low")
  sub <- subset(design, get(ok) & !is.na(class_group))
  z <- sub$variables
  z$cell <- factor(paste(z$year,z$class_group,sep="|"),
                   levels=as.vector(outer(c("2018","2022","2024"),c("Middle/upper","Lower/working"),paste,sep="|")))
  sub$variables$cell <- z$cell
  f <- reformulate(paste0("0+cell"),response=low)
  fit <- svyglm(f,design=sub,family=gaussian())
  b <- coef(fit); V <- vcov(fit); names(b) <- gsub("^cell","",names(b))
  rownames(V) <- colnames(V) <- names(b)
  for (y in levels(d$year)) for (g in levels(d$class_group)) {
    cell <- paste(y,g,sep="|"); q <- z[z$year==y & z$class_group==g,]
    w <- q$wt; resp <- q[[inst]]
    est <- b[cell]; se <- sqrt(V[cell,cell])
    descriptive[[length(descriptive)+1]] <- data.frame(institution=inst,year=y,class_group=g,n=nrow(q),
      great_deal=100*weighted.mean(resp==1,w),only_some=100*weighted.mean(resp==2,w),
      hardly_any=100*est,low_se=100*se,low_lwr=100*(est-1.96*se),low_upr=100*(est+1.96*se))
  }
  diff_est <- function(label, terms) {
    a <- setNames(rep(0,length(b)),names(b)); a[names(terms)] <- terms
    e <- sum(a*b); s <- sqrt(as.numeric(t(a)%*%V%*%a))
    data.frame(institution=inst,contrast=label,estimate_pp=100*e,se_pp=100*s,
               lwr_pp=100*(e-1.96*s),upr_pp=100*(e+1.96*s),p=2*pnorm(-abs(e/s)))
  }
  for (y in levels(d$year)) contrasts[[length(contrasts)+1]] <- diff_est(paste0("class_gap_",y),
    setNames(c(1,-1),paste(y,c("Lower/working","Middle/upper"),sep="|")))
  for (g in levels(d$class_group)) for (pair in list(c("2018","2022"),c("2022","2024"),c("2018","2024")))
    contrasts[[length(contrasts)+1]] <- diff_est(paste(g,pair[2],"-",pair[1]),
      setNames(c(1,-1),paste(c(pair[2],pair[1]),g,sep="|")))
  contrasts[[length(contrasts)+1]] <- diff_est("class_gap_change_2018_2024",
    setNames(c(1,-1,-1,1),paste(c("2024","2024","2018","2018"),
      c("Lower/working","Middle/upper","Lower/working","Middle/upper"),sep="|")))
}
descriptive <- do.call(rbind,descriptive); contrasts <- do.call(rbind,contrasts)
stopifnot(all(abs(rowSums(descriptive[,c("great_deal","only_some","hardly_any")])-100)<1e-7))
write.csv(descriptive,"tables/weighted_descriptive.csv",row.names=FALSE)
write.csv(contrasts,"tables/descriptive_contrasts.csv",row.names=FALSE)
cross_inst <- reshape(descriptive[,c("year","class_group","institution","hardly_any")],idvar=c("year","class_group"),
 timevar="institution",direction="wide")
cross_inst$companies_minus_labor_pp <- cross_inst$hardly_any.bus-cross_inst$hardly_any.labor
write.csv(cross_inst,"tables/cross_institution_estimate_differences.csv",row.names=FALSE)
