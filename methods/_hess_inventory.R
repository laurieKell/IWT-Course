source("C:/work/courses/iwt/course/methods/extractSS3State.R")
runs <- findSS3Runs("P:/zbook/datasets/ss3")
rootExe <- "P:/zbook/datasets/ss3/ss3.exe"

info <- lapply(runs, function(dir) {
  lines <- readLines(file.path(dir, "Report.sso"), warn = FALSE, n = 30)
  hess <- grep("^Hessian:", lines, value = TRUE)
  hess <- if (length(hess)) sub("^Hessian:\\s*", "", hess[1]) else ""
  phase <- grep("^Final_phase:", lines, value = TRUE)
  phase <- if (length(phase)) sub("^Final_phase:\\s*", "", phase[1]) else NA_character_
  files <- list.files(dir)
  starter <- files[tolower(files) == "starter.ss"]
  par <- files[tolower(files) %in% c("ss3.par", "ss.par")]
  exe <- files[tolower(files) %in% c("ss3.exe", "ss.exe", "ss3")]
  data.frame(
    id = sub("^P:/zbook/datasets/ss3/", "", gsub("\\\\", "/", dir)),
    dir = dir,
    hess = hess,
    phase = phase,
    starter = if (length(starter)) starter[1] else "",
    par = paste(par, collapse = ","),
    exe = paste(exe, collapse = ","),
    stringsAsFactors = FALSE)
})
tab <- do.call(rbind, info)
need <- grepl("Not requested", tab$hess)
cat("runs", nrow(tab), " no hessian", sum(need), "\n")
cat("missing starter", sum(need & !nzchar(tab$starter)), "\n")
cat("missing par", sum(need & !nzchar(tab$par)), "\n")
cat("missing local exe", sum(need & !nzchar(tab$exe)), "\n")
cat("root exe", file.exists(rootExe), "\n")
print(table(tab$phase[need], useNA = "ifany"))
write.csv(tab[need, ], "C:/work/courses/iwt/course/methods/_hess_need.csv", row.names = FALSE)
cat("wrote inventory\n")
if (any(need & !nzchar(tab$par))) {
  cat("no par:\n")
  print(tab$id[need & !nzchar(tab$par)])
}
if (any(need & !nzchar(tab$exe))) {
  cat("no local exe:", sum(need & !nzchar(tab$exe)), "\n")
}
