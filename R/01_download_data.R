for (p in c("haven","survey","ggplot2")) if (!requireNamespace(p, quietly=TRUE)) stop("Install R package: ",p)
source_url <- "https://gss.norc.org/content/dam/gss/get-the-data/documents/stata/GSS_stata.zip"
raw_file <- Sys.getenv("GSS_DATA_FILE", unset="data/raw/GSS_stata/gss7224_r3a.dta")
if (!file.exists(raw_file) && file.exists("data/raw/gss7224_r3a.dta"))
  raw_file <- "data/raw/gss7224_r3a.dta"
if (!file.exists(raw_file)) {
  zip_file <- "data/raw/GSS_stata.zip"
  download.file(source_url, zip_file, mode="wb", quiet=TRUE)
  unzip(zip_file, files="GSS_stata/gss7224_r3a.dta", exdir="data/raw")
  raw_file <- "data/raw/GSS_stata/gss7224_r3a.dta"
}
if (!file.exists(raw_file)) stop("Official data file unavailable; place gss7224_r3a.dta in data/raw or set GSS_DATA_FILE.")
writeLines(c(
  "Dataset: NORC General Social Survey 1972-2024 cumulative cross-sectional, Release 3a (July 2026)",
  paste("Source:", source_url),
  paste("Data file:", basename(raw_file)),
  paste("Analysis date:", Sys.Date()),
  paste("MD5:", unname(tools::md5sum(raw_file)))
), "diagnostics/data_provenance.txt")
