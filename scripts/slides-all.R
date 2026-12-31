# Render every slide deck in sessions/slides and report failures.
# Usage (project root): Rscript scripts/slides-all.R
#                       source("scripts/slides-all.R")       from RStudio
# Optional args: part of a folder or file name, e.g.
#   Rscript scripts/slides-all.R managers
#   Rscript scripts/slides-all.R S1_01 S2_02
# Run scripts/knit-all.R, then scripts/run-iotc-fwd.R, first: some scientist decks
# read data they write.
# Each .html is saved next to its .Rmd. The logs and slides-summary.csv are in
# run-all-log/.

root <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f)) return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("sessions/slides")) return(normalizePath(".", winslash = "/"))
  if (dir.exists("../sessions/slides")) return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder.")
})

# RStudio carries Quarto; use it when quarto is not on the path.
quarto <- c(
  unname(Sys.which("quarto")),
  file.path(Sys.getenv("ProgramFiles"), "RStudio/resources/app/bin/quarto/bin/quarto.exe"),
  file.path(Sys.getenv("LOCALAPPDATA"), "Programs/RStudio/resources/app/bin/quarto/bin/quarto.exe"))
quarto <- quarto[nzchar(quarto) & file.exists(quarto)][1]
if (is.na(quarto))
  stop("Quarto not found. Install RStudio or Quarto, then re-run.")
Sys.setenv(QUARTO_R = R.home("bin"))

old_wd <- setwd(root)
decks <- sort(list.files("sessions/slides", "[.]Rmd$", recursive = TRUE, full.names = TRUE))
want <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
if (length(want)) {
  keep <- Reduce(`|`, lapply(want, grepl, x = decks, fixed = TRUE))
  decks <- decks[keep]
  if (!length(decks)) stop("No matching deck among: ", paste(want, collapse = ", "))
}

log_dir <- "run-all-log"
dir.create(log_dir, showWarnings = FALSE)
message("Rendering ", length(decks), " decks")
results <- data.frame(deck = sub("[.]Rmd$", "", basename(decks)), ok = FALSE, seconds = NA_real_)

for (i in seq_along(decks)) {
  message(sprintf("\n==== [%d/%d] %s ====", i, length(decks), results$deck[i]))
  log <- file.path(log_dir, paste0("slides-", results$deck[i], ".log"))
  t0 <- proc.time()[["elapsed"]]
  st <- suppressWarnings(system2(quarto, c("render", shQuote(decks[i])), stdout = log, stderr = log))
  results$seconds[i] <- round(proc.time()[["elapsed"]] - t0, 1)
  results$ok[i] <- st == 0
  message(if (st == 0) "OK" else paste("FAIL, see", log), sprintf(" (%.1fs)", results$seconds[i]))
}

summary_path <- file.path(log_dir, "slides-summary.csv")
write.csv(results, summary_path, row.names = FALSE)
message("\n==== summary ====")
print(results, right = FALSE, row.names = FALSE)
message("Wrote ", summary_path)
setwd(old_wd)

# Inside RStudio, quit() would end the session, so only do it from Rscript.
if (any(!results$ok) && !interactive())
  quit(save = "no", status = 1)
