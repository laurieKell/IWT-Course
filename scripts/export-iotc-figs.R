# Write session figures for the 2025 IOTC blue shark SS3 assessment.
#   Rscript scripts/export-iotc-figs.R
#
# The strategy matrix uses the published IOTC executive summary values.

suppressPackageStartupMessages({
  library(ggplot2)
  library(plyr)
  library(kobe)
  library(reshape2)
})

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(f))
    return(dirname(dirname(normalizePath(f, winslash = "/"))))
  if (dir.exists("figs")) return(normalizePath(".", winslash = "/"))
  if (dir.exists("../figs")) return(normalizePath("..", winslash = "/"))
  stop("Run from the project folder.")
})

stockId <- "bsh-iotc"
ss3Dir <- file.path(root, "data", stockId)
rdDir <- file.path(ss3Dir, "RData")
figDir <- file.path(root, "figs")
dir.create(figDir, recursive = TRUE, showWarnings = FALSE)

ph <- readRDS(file.path(rdDir, "kobePhase.rds"))
meta <- readRDS(file.path(rdDir, "metadata.rds"))
ey <- meta$endyr

ptsK <- data.frame(
  stock = ph$kobeCloud$stock,
  harvest = ph$kobeCloud$harvest,
  stringsAsFactors = FALSE)
ptsK <- ptsK[is.finite(ptsK$stock) & is.finite(ptsK$harvest), ]
trksK <- ph$kobe[ph$kobe$year >= meta$startyr & ph$kobe$year <= ey, ]

xlimK <- max(3, stats::quantile(ptsK$stock, 0.995, na.rm = TRUE) * 1.05)
ylimK <- max(2.5, stats::quantile(ptsK$harvest, 0.995, na.rm = TRUE) * 1.05)

pKpp <- kobePhaseMar2(
  ptsK, trks = trksK, mns = TRUE, size = 0.9,
  xlab = expression(B / B[MSY]),
  ylab = expression(F / F[MSY]),
  xlim = xlimK, ylim = ylimK,
  quadcol = c("red", "green", "yellow", "orange"),
  col = "steelblue")

ggsave(file.path(figDir, "kpp-bsh-iotc.png"), pKpp,
       width = 7, height = 6, dpi = 150, bg = "white")
message("Wrote ", file.path(figDir, "kpp-bsh-iotc.png"))

# IOTC-2025-SC28-ES17, Table 3. Probability (%) of violating the MSY reference points.
# 100% is the 2021-2023 average estimated catch, 25,877 t.
pcts <- seq(60, 140, by = 10)
catches <- c(15526, 18113, 20701, 23289, 25877, 28464, 31052, 33640, 36227)
yrF <- "2028"
yrL <- "2035"

tab <- data.frame(
  ref = c(
    sprintf("B%s < BMSY", yrF),
    sprintf("F%s > FMSY", yrF),
    sprintf("B%s < BMSY", yrL),
    sprintf("F%s > FMSY", yrL)),
  stringsAsFactors = FALSE)
viol <- rbind(
  c(0, 0, 0, 0, 0, 0, 0, 0, 0),
  c(0, 0, 0, 0, 0, 0, 0, 0, 1),
  c(0, 0, 0, 0, 0, 0, 0, 0, 1),
  c(0, 0, 0, 0, 0, 0, 2, 5, 12))
for (i in seq_along(catches)) {
  tab[[sprintf("%d%%\n(%s t)", pcts[i], format(catches[i], big.mark = ","))]] <- viol[, i]
}

long <- reshape2::melt(tab, id.vars = "ref", variable.name = "catch", value.name = "pct")
long$catch <- factor(long$catch, levels = names(tab)[-1])
long$ref <- factor(long$ref, levels = rev(tab$ref))

pKsm <- ggplot(long, aes(catch, ref, fill = pct)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = pct), size = 6) +
  scale_fill_gradient(low = "white", high = "#c62828", limits = c(0, 100)) +
  labs(
    title = "Kobe II Strategy Matrix: Probability (%) of violating MSY-based reference points",
    x = "Alternative TAC", y = NULL, fill = NULL) +
  theme_minimal(16) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1, size = 14),
    axis.text.y = element_text(size = 15),
    axis.title.x = element_text(size = 16),
    legend.text = element_text(size = 13),
    panel.grid = element_blank(),
    plot.title = element_text(size = 16, face = "bold"))

ggsave(file.path(figDir, "ksm-bsh-iotc.png"), pKsm,
       width = 11, height = 4.6, dpi = 150, bg = "white")
message("Wrote ", file.path(figDir, "ksm-bsh-iotc.png"))
message("Matrix years used: ", yrF, " and ", yrL,
        " (IOTC-2025-SC28-ES17, Table 3).")
