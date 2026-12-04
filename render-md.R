# Render all course Markdown notes to HTML (same folder, same basename).
# From R / RStudio:  source("render-md.R")
# From shell:        Rscript render-md.R

root <- if (requireNamespace("rprojroot", quietly = TRUE)) {
  tryCatch(rprojroot::find_root(rprojroot::is_rstudio_project),
           error = function(e) getwd())
} else {
  getwd()
}
setwd(root)

md <- list.files(root, pattern = "\\.md$", full.names = TRUE)
md <- md[!basename(md) %in% c("README.md")]

invisible(lapply(md, function(f) {
  message("Rendering ", basename(f))
  rmarkdown::render(f, output_format = "html_document", quiet = TRUE)
}))
message("Done: ", length(md), " file(s)")
