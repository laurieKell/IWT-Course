root <- "P:/zbook/datasets/ss3"
source("C:/work/courses/iwt/course/methods/extractSS3State.R")

runs <- findSS3Runs(root)
runs <- runs[!grepl("/(_batch|retrospectives?|hindcast|forward|backtests?|original|bin)(/|$)",
                     runs, ignore.case = TRUE)]

hessLine <- function(dir) {
  rep <- file.path(dir, "Report.sso")
  if (!file.exists(rep)) return(NA_character_)
  l <- readLines(rep, n = 30, warn = FALSE)
  h <- l[grepl("^Hessian:", l)]
  if (!length(h)) return(NA_character_)
  h[[1]]
}

rows <- lapply(runs, function(dir) {
  id <- sub(paste0("^", gsub("\\\\", "/", root), "/?"), "", gsub("\\\\", "/", dir))
  h <- hessLine(dir)
  data.frame(
    id = id,
    hess = h,
    has_ln = grepl("ln\\(determinant\\)", h),
    npd = grepl("not positive definite", h, fixed = TRUE),
    stringsAsFactors = FALSE
  )
})
tab <- do.call(rbind, rows)
rownames(tab) <- NULL

outCsv <- "C:/work/courses/iwt/course/methods/_hess_audit.csv"
write.csv(tab, outCsv, row.names = FALSE)

cat("runs:", nrow(tab), "\n")
cat("with Hessian ln:", sum(tab$has_ln, na.rm = TRUE), "\n")
cat("positive definite-ish:", sum(tab$has_ln & !tab$npd, na.rm = TRUE), "\n")
cat("not positive definite:", sum(tab$npd, na.rm = TRUE), "\n")
cat("not requested / missing:", sum(!tab$has_ln, na.rm = TRUE), "\n\n")

cat("probs extract (may take several minutes)...\n")
st <- extractSS3State(root, forecast = FALSE, posts = FALSE, probs = TRUE)
meta <- st$meta
cat("extract rows:", nrow(meta), "\n")
if ("probs" %in% names(meta)) {
  print(table(meta$probs, useNA = "ifany"))
}
write.csv(meta, "C:/work/courses/iwt/course/methods/_hess_probs_meta.csv", row.names = FALSE)