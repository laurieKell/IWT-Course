# Standalone setup for another stock's productivity prior
# Same logic as Rmd/04_prior.Rmd — edit the SETTINGS block only.

## SETTINGS -----------------------------------------------------------------
genus      <- "Isurus"
species    <- "oxyrinchus"
level      <- "species"   # "species" | "genus" | "stock"
cv         <- 0.3

r_stock    <- 0.06        # used only if level == "stock"
fmsy_stock <- 0.03

lhs_path <- c(
  "data/lhs.RData",
  "../data/lhs.RData",
  "C:/work/courses/iwt/mine/data/lhs.RData",
  "C:/work/courses/iwt/course/data/lhs.RData"
)
lhs_path <- lhs_path[file.exists(lhs_path)][1]
## --------------------------------------------------------------------------

if (is.na(lhs_path)) stop("lhs.RData not found")
load(lhs_path)

if (level == "stock") {
  r <- r_stock
  fmsy <- fmsy_stock
  used <- "typed values"
} else if (level == "species") {
  row <- lhs[lhs$Genus == genus & lhs$Species == species, ]
  if (nrow(row) != 1) stop("Species not in lhs.RData — use level = 'stock'")
  r <- row$r
  fmsy <- exp(row$fmsy)
  used <- paste(genus, species)
} else if (level == "genus") {
  rows <- lhs[lhs$Genus == genus, ]
  if (!nrow(rows)) stop("Genus not in lhs.RData")
  r <- mean(rows$r)
  fmsy <- exp(mean(rows$fmsy))
  used <- sprintf("%s (%d species)", genus, nrow(rows))
} else {
  stop("level must be species, genus, or stock")
}

schaefer <- r / 2
sigma <- sqrt(log(1 + cv^2))
f_lo <- fmsy * exp(-1.96 * sigma)
f_hi <- fmsy * exp(1.96 * sigma)

out <- data.frame(
  used = used,
  level = level,
  r = r,
  fmsy_fishlife = fmsy,
  fmsy_schaefer = schaefer,
  cv = cv,
  fmsy_lo = f_lo,
  fmsy_hi = f_hi
)
print(out)

# Optional plot
if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  print(
    ggplot(data.frame(fmsy, f_lo, f_hi), aes(y = 1)) +
      geom_errorbar(aes(xmin = f_lo, xmax = f_hi), width = 0.2, orientation = "y") +
      geom_point(aes(x = fmsy), size = 3) +
      geom_vline(xintercept = schaefer, linetype = 2) +
      scale_y_continuous(breaks = NULL) +
      labs(x = "FMSY", y = NULL, title = paste("Prior:", used),
           subtitle = "Dashed: Schaefer r/2") +
      theme_bw(13)
  )
}

# Hand-off values for JABBA3 jb3_priors(r = c(median, logsd), ...)
logsd <- sigma
message(sprintf(
  "JABBA3-style r prior suggestion: c(%.4f, %.4f)  # median, log-sd from CV",
  r, logsd
))
