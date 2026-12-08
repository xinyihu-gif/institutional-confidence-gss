sens <- list()
for (inst in c("bus","labor")) {
  low <- paste0(inst,"_low")
  for (y in levels(d$year)) for (cl in 1:4) {
    q <- d[which(d$year==y & d$class4==cl & !is.na(d[[low]])),]
    sens[[length(sens)+1]] <- data.frame(analysis="four_class",institution=inst,year=y,
       group=c("Lower","Working","Middle","Upper")[cl],n=nrow(q),
       low_pct=100*weighted.mean(q[[low]],q$wt))
  }
}
q <- d[d$year=="2024" & d$labory %in% 1:3 & !is.na(d$class_group),]
for (g in levels(d$class_group)) {
  z <- q[q$class_group==g,]
  sens[[length(sens)+1]] <- data.frame(analysis="alternate_labor_wording",institution="labory",
    year="2024",group=g,n=nrow(z),low_pct=100*weighted.mean(z$labory==3,z$wt))
}
write.csv(do.call(rbind,sens),"tables/sensitivity_results.csv",row.names=FALSE)

# A proportional-odds model retains all three confidence levels as a
# supplementary check. Category 3 is the lowest confidence.
ordinal_rows <- list()
for (inst in c("bus","labor")) {
  sub <- subset(design,get(paste0(inst,"_ok")) & !is.na(class_group) & cov_ok)
  sub$variables$confidence_ordered <- ordered(sub$variables[[inst]],
    levels=1:3,labels=c("Great deal","Only some","Hardly any"))
  fit <- survey::svyolr(confidence_ordered ~ year*class_group +
    age+education+sex+labor_status,design=sub)
  b <- coef(fit); se <- sqrt(diag(vcov(fit)))
  ordinal_rows[[inst]] <- data.frame(institution=inst,term=names(b),
    estimate=b,se=se,lwr=b-1.96*se,upr=b+1.96*se,
    p=2*pnorm(-abs(b/se)),row.names=NULL)
}
write.csv(do.call(rbind,ordinal_rows),"tables/ordinal_sensitivity_coefficients.csv",row.names=FALSE)
