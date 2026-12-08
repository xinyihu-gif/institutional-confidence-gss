# Data acquisition

The analysis uses NORC's public **GSS 1972–2024 cumulative cross-sectional Stata file, Release 3a (July 2026)**: [official download](https://gss.norc.org/get-the-data/stata.html).

`Rscript run_all.R` downloads and extracts the file when it is absent. If needed, manually place `gss7224_r3a.dta` in `data/raw/`, or set the `GSS_DATA_FILE` environment variable to its path. The raw file and respondent-level processed file are excluded from Git.

Read the [Release 3a codebook and release notes](https://gss.norc.org/get-documentation.html), particularly the missing-value codes, weights, and 2024 CONLABOR/CONLABORY wording experiment.
