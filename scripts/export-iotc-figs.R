# Write session figures for the 2025 IOTC blue shark SS3 assessment.
#   Rscript scripts/export-iotc-figs.R
#
# Needs slide-grid forecasts from scripts/run-iotc-fwd.R (60–140% of mean catch).

suppressPackageStartupMessages({
  library(ggplot2)
  library(plyr)
  library(kobe)
  library(r4ss)
  library(sstruth)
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

rep <- readRDS(file.path(rdDir, "report.rds"))
ct <- rep$catch[rep$catch$Yr %in% (ey - 2):ey, ]
catchMean <- mean(tapply(ct$dead_bio, ct$Yr, sum))
pcts <- seq(60, 140, by = 10)
catches <- round(catchMean * pcts / 100)
fwdDir <- file.path(ss3Dir, "fwd")
dirs <- file.path(fwdDir, sprintf("C%05d", catches))
missing <- dirs[!file.exists(file.path(dirs, "covar.sso"))]
if (length(missing)) {
  stop("Missing forecasts: ", paste(basename(missing), collapse = ", "),
       ". Run scripts/run-iotc-fwd.R first.")
}

reps <- lapply(dirs, function(d)
  SS_output(d, covar = TRUE, verbose = FALSE, printstats = FALSE,
            hidewarn = TRUE, NoCompOK = TRUE))
names(reps) <- as.character(catches)
fs <- ss3_fwd(reps, output = "iters", iters = 400, Fref = "MSY")
k2 <- ss3_k2sm(fs, "iccat")

Bok <- as.data.frame(k2[["SSB>=SSBtgt"]], check.names = FALSE)
Fok <- as.data.frame(k2[["F<=Ftgt"]], check.names = FALSE)
metaCols <- c("scenario", grep("^catch", names(Fok), value = TRUE))
Bviol <- Bok
Fviol <- Fok
for (nm in setdiff(names(Fok), metaCols)) {
  Bviol[[nm]] <- round(100 - as.numeric(Bok[[nm]]))
  Fviol[[nm]] <- round(100 - as.numeric(Fok[[nm]]))
}

catchCol <- grep("^catch", names(Fok), value = TRUE)[1]
yrs <- setdiff(names(Fok), metaCols)
yrF <- if ("2028" %in% yrs) "2028" else yrs[min(5, length(yrs))]
yrL <- if ("2035" %in% yrs) "2035" else yrs[length(yrs)]

tab <- data.frame(
  ref = c(
    sprintf("B%s < BMSY", yrF),
    sprintf("F%s > FMSY", yrF),
    sprintf("B%s < BMSY", yrL),
    sprintf("F%s > FMSY", yrL)),
  stringsAsFactors = FALSE)
for (i in seq_len(nrow(Fviol))) {
  catchT <- Fviol[[catchCol]][i]
  pctLab <- pcts[match(catchT, catches)]
  if (is.na(pctLab))
    next
  tab[[sprintf("%d%%\n(%s t)", pctLab, format(catchT, big.mark = ","))]] <- c(
    Bviol[i, yrF],
    Fviol[i, yrF],
    Bviol[i, yrL],
    Fviol[i, yrL])
}
tab <- tab[, c("ref", vapply(catches, function(ct) {
  p <- pcts[match(ct, catches)]
  sprintf("%d%%\n(%s t)", p, format(ct, big.mark = ","))
}, character(1))), drop = FALSE]

long <- reshape2::melt(tab, id.vars = "ref", variable.name = "catch", value.name = "pct")
long$catch <- factor(long$catch, levels = names(tab)[-1])
long$ref <- factor(long$ref, levels = rev(tab$ref))

pKsm <- ggplot(long, aes(catch, ref, fill = pct)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = pct), size = 3.2) +
  scale_fill_gradient(low = "white", high = "#c62828", limits = c(0, 100)) +
  labs(
    title = "Kobe II Strategy Matrix: Probability (%) of violating MSY-based reference points",
    x = "Alternative TAC", y = NULL, fill = NULL) +
  theme_minimal(11) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid = element_blank(),
    plot.title = element_text(size = 11, face = "bold"))

ggsave(file.path(figDir, "ksm-bsh-iotc.png"), pKsm,
       width = 10, height = 3.8, dpi = 150, bg = "white")
message("Wrote ", file.path(figDir, "ksm-bsh-iotc.png"))
message("Matrix years used: ", yrF, " and ", yrL,
        " (10-year forecasts end ", max(yrs), ").")