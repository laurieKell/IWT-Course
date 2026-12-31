# Knit every course notebook from Rmd/ and report failures.
# Usage (project root): Rscript scripts/knit-all.R
# Optional args: one or more basenames, e.g. Rscript scripts/knit-all.R 04.0_jabba 05.0_flicc-sim

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("Rmd"))
    return(normalizePath(".", winslash = "/"))
  if (dir.exists("../Rmd"))
    return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder.")
})

# Prefer an existing pandoc; fall back to the RStudio-bundled binary on Windows.
if (!nzchar(Sys.which("pandoc")) && !rmarkdown::pandoc_available("2.8")) {
  candidates <- c(
    file.path(Sys.getenv("LOCALAPPDATA"),
              "Programs", "RStudio", "resources", "app", "bin", "quarto",
              "bin", "tools"),
    "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools",
    file.path(Sys.getenv("LOCALAPPDATA"), "Pandoc"),
    "C:/Program Files/Pandoc"
  )
  for (d in candidates) {
    exe <- file.path(d, if (.Platform$OS.type == "windows") "pandoc.exe" else "pandoc")
    if (file.exists(exe)) {
      Sys.setenv(RSTUDIO_PANDOC = d)
      break
    }
  }
}
if (!rmarkdown::pandoc_available("2.8"))
  stop("pandoc >= 2.8 is required. Install pandoc or RStudio, then re-run.")

rmd_dir <- file.path(root, "Rmd")
out_dir <- rmd_dir
summary_dir <- file.path(root, "Rmd", "knit-check")
dir.create(summary_dir, recursive = TRUE, showWarnings = FALSE)

want <- commandArgs(trailingOnly = TRUE)
all_rmd <- sort(list.files(rmd_dir, pattern = "[.]Rmd$", full.names = TRUE))
if (length(want)) {
  basenames <- sub("[.]Rmd$", "", basename(all_rmd))
  keep <- basenames %in% sub("[.]Rmd$", "", want)
  all_rmd <- all_rmd[keep]
  if (!length(all_rmd))
    stop("No matching Rmd among: ", paste(want, collapse = ", "))
}

# Course order: 07.0_advice before 07.1 ... 07.7, then 08.0.
# Parent notebooks use .0 so a plain filename sort matches this order.
course_key <- function(path) {
  bn <- sub("[.]Rmd$", "", basename(path))
  m <- regmatches(bn, regexec("^([0-9]+)(?:\\.([0-9]+))?", bn))[[1]]
  major <- if (length(m) >= 2) as.integer(m[2]) else 999L
  minor <- if (length(m) >= 3 && nzchar(m[3])) as.integer(m[3]) else 0L
  sprintf("%03d.%03d %s", major, minor, bn)
}
all_rmd <- all_rmd[order(vapply(all_rmd, course_key, character(1)))]
message("Knitting ", length(all_rmd), " notebooks into ", out_dir)

results <- data.frame(
  file = basename(all_rmd),
  ok = FALSE,
  seconds = NA_real_,
  error = NA_character_,
  stringsAsFactors = FALSE
)

old_wd <- getwd()
on.exit(setwd(old_wd), add = TRUE)
setwd(rmd_dir)

for (i in seq_along(all_rmd)) {
  f <- all_rmd[[i]]
  bn <- basename(f)
  message(sprintf("\n==== [%d/%d] %s ====", i, length(all_rmd), bn))
  t0 <- proc.time()[["elapsed"]]
  err <- tryCatch({
    rmarkdown::render(
      input = f,
      output_format = "html_document",
      output_dir = out_dir,
      quiet = TRUE,
      envir = new.env(parent = globalenv())
    )
    NULL
  }, error = function(e) conditionMessage(e))
  elapsed <- proc.time()[["elapsed"]] - t0
  results$seconds[i] <- round(elapsed, 1)
  if (is.null(err)) {
    results$ok[i] <- TRUE
    message(sprintf("OK (%.1fs)", elapsed))
  } else {
    results$error[i] <- err
    message(sprintf("FAIL (%.1fs): %s", elapsed, err))
  }
}

setwd(old_wd)
summary_path <- file.path(summary_dir, "knit-summary.csv")
utils::write.csv(results, summary_path, row.names = FALSE)
message("\n==== summary ====")
print(results[, c("file", "ok", "seconds", "error")], right = FALSE, row.names = FALSE)
message("Wrote ", summary_path)
# Inside RStudio, quit() would end the session, so only do it from Rscript.
if (any(!results$ok) && !interactive())
  quit(save = "no", status = 1)
