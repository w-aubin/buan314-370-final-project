# Optional first step for a fresh project copy. Run from the project root.
# R 4.5 or later supplies tools::sha256sum. Existing raw files stay untouched.
local({
  if (!file.exists("run_nhis.R")) stop("Run this script from the project root.")
  if (!("sha256sum" %in% getNamespaceExports("tools"))) {
    stop("Use R 4.5 or later for SHA-256 verification, or follow the manual download instructions.")
  }
  target <- file.path("data", "raw", "nhis")
  dir.create(target, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(target)) stop("Cannot create ", target)
  expected <- c(
    "2020" = "a517a49fa93285bef61ff4e849a0d4b5aa6fa99a1998c6caa716bfc9b5d984fe",
    "2022" = "25083298173acfff35c6635be0fbcaa3ff26b985e0a48fc5e7d9788761864dba",
    "2024" = "5f926b2ec0af508fa84ebc791c83bfefa6f020724754aab599004706981abdaf"
  )
  base <- "https://ftp.cdc.gov/pub/Health_Statistics/NCHS/Datasets/NHIS"
  check_archive <- function(path, year) {
    if (!identical(unname(tools::sha256sum(path)), expected[[year]])) {
      stop("SHA-256 mismatch for ", year, ". Check the CDC source and documentation/data_provenance.md.")
    }
  }
  fetch_archive <- function(year) {
    name <- paste0("adult", substring(year, 3L), "csv.zip")
    dest <- file.path(target, name)
    if (file.exists(dest)) {
      check_archive(dest, year)
      message("Verified existing archive: ", name)
      return(invisible(NULL))
    }
    tmp <- tempfile(fileext = ".zip")
    on.exit(unlink(tmp), add = TRUE)
    url <- paste(base, year, name, sep = "/")
    status <- utils::download.file(url, tmp, mode = "wb", quiet = TRUE)
    if (status != 0L) stop("Download failed for ", url)
    check_archive(tmp, year)
    if (!file.copy(tmp, dest, overwrite = FALSE)) stop("Could not save ", dest)
    check_archive(dest, year)
    message("Downloaded and verified: ", name)
  }
  for (year in names(expected)) fetch_archive(year)
})
