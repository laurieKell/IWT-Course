# One stock, from data to advice. Run from the project folder:
#
#   stock = "silky_wio"                     # your folder in mystock/
#   source("mystock/casestudy.R", chdir = TRUE)
#
# Each step is a notebook in this folder with its own block to change. This script
# writes its R code to mystock/, runs it, and saves the results in <stock>/results/.

stockDir = if (exists("stock", inherits = FALSE) && is.character(stock)) stock else "example"
source("../methods/my-stock.R")
can = readMyStock(stockDir)$can

steps = c("01_data",                       # are the data ready?
          "02_prior",                      # productivity from life history
          if (can[["jabba"]]) "03_jabba",  # status from catch and an index
          if (can[["flicc"]]) "04_flicc",  # SPR from lengths
          if (can[["jabba"]]) "05_selftest",   # would the method work on this stock?
          "06_advice",                     # status, catch options and advice
          if (can[["jabba"]]) "07_information", # what better data are worth
          "08_rebuild")                    # the biomass that still rebuilds in time

dir.create(file.path(stockDir, "results"), showWarnings = FALSE)
pdf(file.path(stockDir, "results", "figures.pdf"), width = 8, height = 5)
for (i in steps) {
  message("Step ", i)
  knitr::purl(paste0(i, ".Rmd"), output = paste0(i, ".R"), quiet = TRUE)
  source(paste0(i, ".R"), print.eval = TRUE)
}
dev.off()

# The same steps as one page to read:
# rmarkdown::render("mystock/assessment.Rmd", params = list(stock = "silky_wio"), output_file = "silky_wio.html")
# From one stock to a study with known truth: mystock/study.R
