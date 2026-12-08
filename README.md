# Business or Labor? Social Class Differences in Institutional Confidence, 2018–2024

An individual empirical research project using three waves of the General Social Survey (GSS) to examine whether public confidence in **major companies** and **organized labor** changed between 2018 and 2024, and whether those changes differed by self-identified social class. The analysis is implemented in R with design-based survey estimation throughout.

<p align="center">
  <img src="figures/readme/adjusted_probabilities_white.png" alt="Adjusted probability of low confidence in major companies and organized labor by survey year and self-identified class, with 95% confidence intervals" width="860">
</p>

*Standardized probability of reporting “hardly any” confidence, by year and class, from survey-weighted logistic models. Error bars are design-based 95% confidence intervals.*

## Research question

Major companies and organized labor sit on opposite sides of the employment relationship, and public confidence in the two need not move together. The project asks:

1. How did the share of adults with low confidence in each institution change across 2018, 2022, and 2024?
2. Did those changes differ between respondents who identify as lower/working class and those who identify as middle/upper class, before and after adjusting for demographic and labor-market characteristics?

## Data and analytical sample

**Source.** NORC General Social Survey 1972–2024 cumulative cross-sectional file, Release 3a (Stata format). The analysis uses the core cross-sectional respondents from the 2018, 2022, and 2024 waves.

**Outcome.** For each institution, low confidence is coded 1 for “hardly any” and 0 for “only some” or “a great deal” (`CONBUS`, `CONLABOR`). Don’t-know, no-answer, skipped, and not-asked responses are excluded.

**Social class.** Self-identified class (`CLASS`), grouped as lower/working versus middle/upper.

**Covariates.** Age, years of education, sex, and labor-force status (employed, unemployed, retired, in school, keeping house, other).

The confidence items are asked of a subset of respondents in each wave, so the two institutions have different analytical samples. The 9,201 core respondents are the starting population; neither regression uses all of them.

| | 2018 | 2022 | 2024 | Total |
|---|---:|---:|---:|---:|
| Core respondents | 2,348 | 3,544 | 3,309 | 9,201 |
| Major companies: valid response | 1,528 | 2,318 | 2,139 | 5,985 |
| Major companies: regression sample | 1,513 | 2,149 | 2,054 | **5,716** |
| Organized labor: valid response | 1,488 | 2,276 | 1,060 | 4,824 |
| Organized labor: regression sample | 1,474 | 2,111 | 1,023 | **4,608** |

The regression samples additionally require a valid class identification and complete covariates. The smaller 2024 organized-labor sample reflects a questionnaire wording experiment: the original “organized labor” item was asked on one of two questionnaire forms (see [Sensitivity analysis](#sensitivity-analysis)). Exclusions at each step are recorded in [`tables/sample_audit.csv`](tables/sample_audit.csv).

## Empirical methodology

**Survey design.** All estimates use the `WTSSNRPS` person weight together with the GSS variance strata (`VSTRAT`) and primary sampling units (`VPSU`), with PSUs nested within strata (`survey` package). For pooled models, weights are normalized to the same total in each wave before complete-case selection, so that each wave has equal total weight before sample restrictions.

**Descriptive estimates.** Weighted percentages of low confidence by year and class, with design-based standard errors. Year-to-year changes, class gaps, and the 2018–2024 change in the class gap are estimated as linear contrasts with 95% confidence intervals.

**Regression model.** For each institution, a separate survey-weighted logistic regression of low confidence on categorical survey year, class, their interaction, and the four covariates:

```text
low_confidence ~ year × class + age + education + sex + labor-force status
```

The two year-by-class interaction terms are tested jointly with a design-based Wald F test.

**Standardized predicted probabilities.** Coefficients are translated into adjusted probabilities by predicting each year-by-class cell over one common weighted covariate distribution: all core respondents in the three waves with complete covariates. Both institutions use the same target distribution, so adjusted comparisons across years and classes hold the covariate distribution fixed. Confidence intervals for the probabilities and their contrasts use the delta method with each model’s survey-design-adjusted coefficient covariance matrix, treating the target distribution as fixed.

**Supplementary analyses.** Four-category class comparisons, the alternative 2024 “labor unions” wording, and a survey-weighted proportional-odds model that retains all three response categories.

## Main results

### Unadjusted prevalence of low confidence

Weighted percentage reporting “hardly any” confidence. Class gap = lower/working minus middle/upper; changes and gaps are in percentage points.

| Institution | Group | 2018 | 2022 | 2024 | Change, 2018–2024 |
|---|---|---:|---:|---:|---:|
| Major companies | Lower/working | 17.9 | 24.1 | 30.2 | +12.3 |
| | Middle/upper | 10.5 | 17.8 | 18.3 | +7.8 |
| | Class gap | +7.4 | +6.3 | +11.9 | +4.5 (95% CI −1.4 to 10.4) |
| Organized labor | Lower/working | 21.7 | 24.7 | 25.1 | +3.4 |
| | Middle/upper | 19.9 | 25.6 | 22.0 | +2.0 |
| | Class gap | +1.7 | −0.8 | +3.1 | +1.4 (95% CI −6.9 to 9.6) |

### Adjusted changes, 2018 to 2024

Standardized probabilities from the survey-weighted logistic models. Changes are computed from unrounded estimates.

| Institution | Social class | 2018 (%) | 2024 (%) | Change (pp) | 95% CI |
|---|---|---:|---:|---:|---|
| Major companies | Lower/working | 17.3 | 28.4 | +11.1 | 6.2 to 16.0 |
| Major companies | Middle/upper | 10.9 | 19.3 | +8.3 | 3.8 to 12.8 |
| Organized labor | Lower/working | 23.0 | 25.4 | +2.3 | −4.1 to 8.8 |
| Organized labor | Middle/upper | 18.9 | 20.9 | +2.0 | −4.2 to 8.2 |

| Institution | Adjusted change in class gap, 2018–2024 (pp) | 95% CI | Joint year × class test |
|---|---:|---|---|
| Major companies | +2.8 | −3.3 to 8.9 | F(2, 198) = 1.00, p = 0.370 |
| Organized labor | +0.3 | −7.9 to 8.5 | F(2, 198) = 0.56, p = 0.575 |

**Summary.**

- Low confidence in major companies rose in both class groups between 2018 and 2024, by about 11 percentage points among lower/working-class respondents and 8 points among middle/upper-class respondents after adjustment. Both intervals exclude zero.
- Changes in low confidence in organized labor were smaller, about 2 points in each group, and their intervals include zero.
- Lower/working-class respondents reported low confidence in major companies more often than middle/upper-class respondents in every wave. The increase was larger for the lower/working group in point-estimate terms, but the change in the class gap is imprecisely estimated in both the unadjusted and adjusted analyses, and the joint year-by-class tests are not statistically significant. The data therefore do not establish that the class gap widened.

Full estimates, standard errors, and p-values are in [`tables/`](tables/): weighted distributions ([`weighted_descriptive.csv`](tables/weighted_descriptive.csv)), descriptive contrasts ([`descriptive_contrasts.csv`](tables/descriptive_contrasts.csv)), model coefficients ([`regression_coefficients.csv`](tables/regression_coefficients.csv)), adjusted probabilities and contrasts ([`adjusted_probabilities.csv`](tables/adjusted_probabilities.csv), [`adjusted_contrasts.csv`](tables/adjusted_contrasts.csv)), and joint tests ([`model_diagnostics.csv`](tables/model_diagnostics.csv)).

<details>
<summary><b>Full three-category response distributions</b></summary>
<br>
<p align="center">
  <img src="figures/readme/three_category_distributions_white.png" alt="Weighted distribution of great deal, only some, and hardly any confidence by institution, class, and survey year" width="760">
</p>

*Weighted shares of “a great deal”, “only some”, and “hardly any” confidence by institution, class group, and year.*
</details>

## Sensitivity analysis

**Four-category class.** Weighted low-confidence percentages for the separate lower, working, middle, and upper categories ([`tables/sensitivity_results.csv`](tables/sensitivity_results.csv)) show a monotone class gradient for major companies in every wave; in 2024 the shares were 40.3% (lower), 27.6% (working), 19.2% (middle), and 11.3% (upper). The upper-class cells are small, particularly for organized labor (42 respondents in 2024), so the four-category labor estimates are imprecise.

**Alternative 2024 labor wording.** In 2024 the GSS split the organized-labor item across questionnaire forms: Form 1 retained the original “organized labor” wording used for the trend analysis, and Form 2 asked about “labor unions” (`CONLABORY`). The alternative item was analyzed separately and not combined with the trend outcome. Under the “labor unions” wording, low confidence was 24.7% among lower/working-class and 30.5% among middle/upper-class respondents, compared with 25.1% and 22.0% under the original wording. The middle/upper estimate in particular differs across the two wordings.

**Ordinal model.** A survey-weighted proportional-odds model with the same specification retains all three response categories ([`tables/ordinal_sensitivity_coefficients.csv`](tables/ordinal_sensitivity_coefficients.csv)). It indicates a shift toward lower confidence in major companies in 2024 relative to 2018 (log-odds 0.49, 95% CI 0.21 to 0.78, for the middle/upper reference group; interaction with lower/working class 0.06, CI −0.28 to 0.39), with little evidence of a comparable shift for organized labor (−0.13, CI −0.45 to 0.19). The proportional-odds assumption was not formally tested, so these results are supplementary.

## Interpretation and scope

- The GSS is a repeated cross-section. The estimates describe changes in population-level associations and do not follow individuals over time or identify causal effects of class position.
- The evidence shows rising low confidence in major companies in both class groups but does not clearly establish that the class gap widened.
- The 2024 organized-labor trend relies on the original wording, which was asked on only one of the two 2024 questionnaire forms because of the wording experiment.
- Comparisons between major companies and organized labor are descriptive; the analysis does not formally test cross-institution differences ([`tables/cross_institution_estimate_differences.csv`](tables/cross_institution_estimate_differences.csv) reports the point differences only).
- Class is self-identified, and survey mode and coverage changed across these waves. Results are based on complete cases.

## Repository structure

```text
run_all.R                 Runs the full pipeline in order and records session information
R/
  01_download_data.R      Locates or downloads the official GSS Release 3a Stata file; records provenance
  02_clean_data.R         Selects waves and variables, codes outcomes and covariates, builds the survey design, sample audit
  03_descriptive_analysis.R  Weighted distributions, class gaps, and year-to-year contrasts
  04_regression_analysis.R   Survey-weighted logistic models, joint tests, standardized probabilities (delta method)
  05_sensitivity_analysis.R  Four-category class, alternative labor wording, proportional-odds models
  06_generate_outputs.R   Figures
  07_verify_results.R     Independent recomputation and consistency checks
tables/                   Aggregate result tables (CSV)
figures/                  Original research figures (PNG and PDF)
figures/readme/           White-background PNG copies used for display in this README
diagnostics/              Data provenance, variable definitions, raw code frequencies,
                          design and cleaning notes, standardization weights, validation record
data/README.md            Data acquisition instructions
session_info.txt          R session information from the recorded run
```

`R/07_verify_results.R` recomputes the twelve low-confidence percentages directly from the raw Stata values and weights, reconciles the sample-audit counts at each exclusion step, and checks that the response distributions sum to 100% and that predicted probabilities lie in [0, 1]. The outcome is recorded in [`diagnostics/independent_validation.txt`](diagnostics/independent_validation.txt).

## Running the analysis

**Requirements.** R (the recorded run used R 4.5.1; see [`session_info.txt`](session_info.txt)) with the packages `haven`, `survey`, and `ggplot2`.

**Data.** The GSS microdata are not redistributed here. `R/01_download_data.R` downloads the official NORC cumulative Stata archive and extracts `gss7224_r3a.dta` into `data/raw/` if the file is not already present. Alternatively, place `gss7224_r3a.dta` in `data/raw/` manually or set the `GSS_DATA_FILE` environment variable to its location. See [`data/README.md`](data/README.md). The MD5 checksum of the file used for the recorded results is in [`diagnostics/data_provenance.txt`](diagnostics/data_provenance.txt).

**Run.** From the repository root:

```bash
Rscript run_all.R
```

This runs scripts `01`–`07` in order and rewrites the contents of `tables/`, `figures/`, `diagnostics/`, and `session_info.txt`. A respondent-level analysis file is written to `data/processed/` and is excluded from version control. The cleaning script checks that the three waves contain 9,201 core respondents, so a different GSS release may stop the pipeline at that step.

## Data source and references

Davern, M., Bautista, R., Freese, J., Herd, P., & Morgan, S. L. *General Social Survey 1972–2024* [Machine-readable data file], Release 3a; 2024 Release 3a codebook. NORC at the University of Chicago, 2026. [Data](https://gss.norc.org/get-the-data/stata.html) · [Documentation](https://gss.norc.org/get-documentation.html)

Lumley, T. *survey: Analysis of Complex Survey Samples*. R package.

---

Xinyi Hu · Individual final project for STATS 506, University of Michigan, Fall 2026.
