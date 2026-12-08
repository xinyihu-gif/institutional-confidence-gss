# Recompute selected estimates independently from the raw Stata columns.
check <- haven::read_dta(raw_file,col_select=all_of(c("year","conbus","conlabor","class","wtssnrps")))
y <- as.numeric(check$year); cl <- as.numeric(check$class); w <- as.numeric(check$wtssnrps)
base_pct <- function(inst,yr,classes) {
  v <- as.numeric(check[[inst]])
  i <- which(y==yr & cl %in% classes & v %in% 1:3 & is.finite(w) & w>0)
  100*sum(w[i]*(v[i]==3))/sum(w[i])
}
out <- read.csv("tables/weighted_descriptive.csv")
for (inst in c("bus","labor")) for (yr in c(2018,2022,2024))
  for (g in c("Middle/upper","Lower/working")) {
    raw_inst <- if (inst=="bus") "conbus" else "conlabor"
    classes <- if (g=="Middle/upper") 3:4 else 1:2
    expected <- out$hardly_any[out$institution==inst & out$year==yr & out$class_group==g]
    stopifnot(length(expected)==1,abs(base_pct(raw_inst,yr,classes)-expected)<1e-8)
  }
audit_check <- read.csv("tables/sample_audit.csv")
stopifnot(all(audit_check$total_core==audit_check$valid_outcome+audit_check$excluded_outcome),
  all(audit_check$valid_outcome==audit_check$valid_class_among_outcome+audit_check$excluded_class_after_outcome),
  all(audit_check$descriptive_n==audit_check$regression_n+audit_check$excluded_covariates_after_descriptive))
stopifnot(all(abs(rowSums(out[,c("great_deal","only_some","hardly_any")])-100)<1e-6))
mm <- read.csv("tables/adjusted_probabilities.csv")
stopifnot(all(mm$probability>=0 & mm$probability<=1))
writeLines(c("The 12 low-confidence percentages match a direct recomputation from the raw Stata values and weights.",
 "Sample-audit counts reconcile at each exclusion step (outcome, class, covariates).",
 "The three weighted response categories sum to 100% in every group.",
 "All adjusted predicted probabilities lie between 0 and 1."),
 "diagnostics/independent_validation.txt")
