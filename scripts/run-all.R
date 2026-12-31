# Create every data set and render everything, in order.
#
#   Rscript scripts/run-all.R                 every step
#   Rscript scripts/run-all.R notebooks       only the named steps
#   source("scripts/run-all.R")               from RStudio
#
# Steps:
#   ss3        scripts/run-ss3.R       North Atlantic SS3 runs (skipped if done)
#   notebooks  scripts/knit-all.R      writes data/<stock>/RData/ and om/
#   iotc       scripts/run-iotc-fwd.R  SS3 forecasts and kobe2iotc.rds
#   examples   every notebook in examples/
#   mystock    mystock/assessment.Rmd, on the example stock
#   slides     every deck in sessions/slides, with Quarto
#   apps       starts each Shiny app for a few seconds, then stops it
#
# A step that fails does not stop the others. The logs and summary.csv are in
# run-all-log/.

root <- local({
  f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(f)) return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("Rmd")) return(normalizePath(".", winslash = "/"))
  if (dir.exists("../Rmd")) return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder.")
})
old <- setwd(root)

known <- c("ss3", "notebooks", "iotc", "examples", "mystock", "slides", "apps")
want <- if (interactive()) character() else commandArgs(TRUE)
if (!length(want)) want <- known
if (length(setdiff(want, known)))
  stop("Unknown step: ", paste(setdiff(want, known), collapse = ", "))

logDir <- file.path(root, "run-all-log")
dir.create(logDir, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
results <- data.frame()

runOne <- function(step, name, cmd, args) {
  message("==== ", step, ": ", name)
  log <- file.path(logDir, paste0(step, "-", name, ".log"))
  t0 <- Sys.time()
  st <- suppressWarnings(system2(cmd, args, stdout = log, stderr = log))
  mins <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
  message(if (st == 0) "OK" else paste("FAILED, see", log), " (", mins, " min)")
  results <<- rbind(results, data.frame(step = step, item = name, ok = st == 0, minutes = mins))
}
runScript <- function(step, file)
  runOne(step, sub("[.]R$", "", file), rscript, shQuote(file.path("scripts", file)))

# RStudio carries Quarto and pandoc; use them when they are not on the path.
quarto <- c(
  unname(Sys.which("quarto")),
  file.path(Sys.getenv("ProgramFiles"), "RStudio/resources/app/bin/quarto/bin/quarto.exe"),
  file.path(Sys.getenv("LOCALAPPDATA"), "Programs/RStudio/resources/app/bin/quarto/bin/quarto.exe"))
quarto <- quarto[nzchar(quarto) & file.exists(quarto)][1]
tools <- file.path(dirname(quarto), "tools")
if (!nzchar(Sys.which("pandoc")) && !nzchar(Sys.getenv("RSTUDIO_PANDOC")) &&
    file.exists(file.path(tools, "pandoc.exe")))
  Sys.setenv(RSTUDIO_PANDOC = tools)

if ("ss3" %in% want) runScript("ss3", "run-ss3.R")
if ("notebooks" %in% want) runScript("notebooks", "knit-all.R")
if ("iotc" %in% want) runScript("iotc", "run-iotc-fwd.R")

if ("examples" %in% want)
  for (f in list.files("examples", "[.]Rmd$", full.names = TRUE))
    runOne("examples", sub("[.]Rmd$", "", basename(f)), rscript,
           c("-e", shQuote(sprintf("rmarkdown::render('%s', quiet = TRUE)", f))))

if ("mystock" %in% want)
  runOne("mystock", "assessment", rscript,
         c("-e", shQuote("rmarkdown::render('mystock/assessment.Rmd', quiet = TRUE)")))

if ("slides" %in% want) {
  if (is.na(quarto)) {
    message("Quarto not found, so the slides are not rendered. Install RStudio.")
    results <- rbind(results, data.frame(step = "slides", item = "quarto", ok = FALSE, minutes = 0))
  } else {
    Sys.setenv(QUARTO_R = R.home("bin"))
    decks <- list.files("sessions/slides", "[.]Rmd$", recursive = TRUE, full.names = TRUE)
    for (d in decks)
      runOne("slides", sub("[.]Rmd$", "", basename(d)), quarto, c("render", shQuote(d)))
  }
}

# This checks that an app starts. To use them, close each window to open the next:
#   for (a in list.dirs("shiny", recursive = FALSE)) shiny::runApp(a)
if ("apps" %in% want)
  for (a in list.dirs("shiny", recursive = FALSE))
    runOne("apps", basename(a), rscript,
           c("-e", shQuote(sprintf(
             "later::later(shiny::stopApp, 3); shiny::runApp('%s', launch.browser = FALSE)", a))))

write.csv(results, file.path(logDir, "summary.csv"), row.names = FALSE)
print(results, row.names = FALSE)
setwd(old)
if (!all(results$ok)) {
  message("Failed: ", paste(results$item[!results$ok], collapse = ", "))
  if (!interactive()) quit(save = "no", status = 1)
}
