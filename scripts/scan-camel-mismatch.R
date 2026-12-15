# Find snake_case $accessors that conflict with camelCase assignments in the same Rmd.
rmds <- list.files("Rmd", pattern = "[.]Rmd$", full.names = TRUE)
to_camel <- function(s) {
  parts <- strsplit(s, "_", fixed = TRUE)[[1]]
  paste0(parts[[1]], paste0(toupper(substr(parts[-1], 1, 1)), substring(parts[-1], 2), collapse = ""))
}
any_hit <- FALSE
for (f in rmds) {
  txt <- paste(readLines(f, warn = FALSE), collapse = "\n")
  assigned <- unique(regmatches(txt, gregexpr("[A-Za-z][A-Za-z0-9]*[A-Z][A-Za-z0-9]*\\s*=", txt))[[1]])
  assigned <- sub("\\s*=$", "", assigned)
  accessed <- unique(regmatches(txt, gregexpr("\\$[a-z][a-z0-9]*(?:_[a-z0-9]+)+", txt))[[1]])
  accessed <- sub("^\\$", "", accessed)
  hits <- character()
  for (a in accessed) {
    cam <- to_camel(a)
    if (cam %in% assigned)
      hits <- c(hits, sprintf("%s used but %s assigned", a, cam))
  }
  if (length(hits)) {
    any_hit <- TRUE
    cat(basename(f), ":\n")
    cat(paste0("  - ", hits, "\n"), sep = "")
  }
}
if (!any_hit) cat("No snake_case vs camelCase mismatches found.\n")
