models <- list(); model_rows <- list(); margins <- list(); adjusted_contrasts <- list(); tests <- list()
target <- d[d$cov_ok,,drop=FALSE]
target$target_wt <- target$pooled_wt/sum(target$pooled_wt)
target_shares <- aggregate(target$target_wt,list(year=target$year),sum)
names(target_shares)[2] <- "target_weight_share"
write.csv(target_shares,"diagnostics/standardization_wave_shares.csv",row.names=FALSE)
for (inst in c("bus","labor")) {
  low <- paste0(inst,"_low"); ok <- paste0(inst,"_ok")
  sub <- subset(design,get(ok) & !is.na(class_group) & cov_ok)
  fit <- svyglm(reformulate(c("year*class_group","age","education","sex","labor_status"),response=low),
                design=sub,family=quasibinomial())
  if (!isTRUE(fit$converged)) warning(inst," model did not converge")
  models[[inst]] <- fit
  bb <- coef(fit); vv <- vcov(fit); ss <- sqrt(diag(vv))
  model_rows[[inst]] <- data.frame(institution=inst,term=names(bb),estimate=bb,se=ss,
    lwr=bb-1.96*ss,upr=bb+1.96*ss,p=2*pt(-abs(bb/ss),df=fit$df.residual),row.names=NULL)
  interaction_terms <- grep("year.*:class_group",names(bb))
  joint <- regTermTest(fit,~year:class_group)
  tests[[inst]] <- data.frame(institution=inst,n=sum(d[[ok]] & !is.na(d$class_group) & d$cov_ok),
    converged=fit$converged,interaction_F=unname(joint$Ftest),df1=unname(joint$df),
    df2=unname(joint$ddf),interaction_p=unname(joint$p))
  gradients <- list(); ests <- c()
  for (y in levels(d$year)) for (g in levels(d$class_group)) {
    new <- target[,c("age","education","sex","labor_status"),drop=FALSE]
    new$year <- factor(y,levels=levels(d$year))
    new$class_group <- factor(g,levels=levels(d$class_group))
    X <- model.matrix(delete.response(terms(fit)),new,contrasts.arg=fit$contrasts)
    X <- X[,names(bb),drop=FALSE]
    p <- plogis(drop(X%*%bb)); w <- target$target_wt
    e <- sum(w*p); grad <- colSums(X*as.numeric(w*p*(1-p)))
    key <- paste(y,g,sep="|"); gradients[[key]] <- grad; ests[key] <- e
    se <- sqrt(as.numeric(t(grad)%*%vv%*%grad))
    margins[[length(margins)+1]] <- data.frame(institution=inst,year=y,class_group=g,
      probability=e,se=se,lwr=max(0,e-1.96*se),upr=min(1,e+1.96*se))
  }
  adiff <- function(label,terms) {
    e <- sum(ests[names(terms)]*terms)
    grad <- Reduce("+",Map(function(name,a) gradients[[name]]*a,names(terms),terms))
    se <- sqrt(as.numeric(t(grad)%*%vv%*%grad))
    data.frame(institution=inst,contrast=label,estimate_pp=100*e,se_pp=100*se,
      lwr_pp=100*(e-1.96*se),upr_pp=100*(e+1.96*se),p=2*pnorm(-abs(e/se)))
  }
  for (y in levels(d$year)) adjusted_contrasts[[length(adjusted_contrasts)+1]] <- adiff(paste0("class_gap_",y),
    setNames(c(1,-1),paste(y,c("Lower/working","Middle/upper"),sep="|")))
  for (g in levels(d$class_group)) adjusted_contrasts[[length(adjusted_contrasts)+1]] <- adiff(paste(g,"2024-2018"),
    setNames(c(1,-1),paste(c("2024","2018"),g,sep="|")))
  adjusted_contrasts[[length(adjusted_contrasts)+1]] <- adiff("class_gap_change_2018_2024",
    setNames(c(1,-1,-1,1),paste(c("2024","2024","2018","2018"),
      c("Lower/working","Middle/upper","Lower/working","Middle/upper"),sep="|")))
}
model_rows <- do.call(rbind,model_rows)
margins <- do.call(rbind,margins)
adjusted_contrasts <- do.call(rbind,adjusted_contrasts)
tests <- do.call(rbind,tests)
stopifnot(all(margins$probability>=0 & margins$probability<=1))
write.csv(model_rows,"tables/regression_coefficients.csv",row.names=FALSE)
write.csv(margins,"tables/adjusted_probabilities.csv",row.names=FALSE)
write.csv(adjusted_contrasts,"tables/adjusted_contrasts.csv",row.names=FALSE)
write.csv(tests,"tables/model_diagnostics.csv",row.names=FALSE)
writeLines(c(
 "WTSSNRPS was normalized to equal total weight in each full wave before complete-case selection.",
 "Adjusted predictions use one fixed, common covariate distribution: core respondents in the three years with valid age, education, sex, and WRKSTAT.",
 "After excluding missing covariates, the target distribution's year shares need not be equal; see standardization_wave_shares.csv.",
 "Delta-method variance uses each model's full survey-design-adjusted coefficient covariance matrix and treats the target covariate distribution as fixed."
), "diagnostics/standardization.txt")
