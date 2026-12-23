# Kobe phase, Majuro, and the objects written with them.
#
#   source("../methods/kobePhase.R")
#   maj = majuroTrack(production)
#   ph  = kobePhase(ssDir, production, metadata, nDraws = 800L, seed = 2026L)
#
# majuro.rds is a data frame: year, stock (SSB/B0), harvest (F/FMSY).
# static_b0 is stored as an attribute, the unfished SSB used as the divisor.
#
# kobePhase.rds is a list of data frames for the phase plots:
#   kobe        year, stock (B/BMSY), harvest (F/FMSY)
#   majuro      year, stock (SSB/B0), harvest (F/FMSY)
#   kobeCloud   terminal-year MVLN draws: iter, year, stock, harvest
#   majuroCloud terminal-year MVLN draws: iter, year, stock (SSB/B0), harvest
# static B0, the terminal year, the draw count and the seed are attributes.

majuroTrack = function(production) {
  k = production$kobe
  if (is.null(k) || !nrow(k))
    stop("production$kobe is missing")
  if (!all(c("year", "ssb_b0", "harvest") %in% names(k)))
    stop("production$kobe needs year, ssb_b0 and harvest")

  b0 = attr(k, "static_b0")
  if (is.null(b0) && "static_b0" %in% names(k))
    b0 = k$static_b0[1]
  if (!is.finite(b0) || b0 <= 0)
    stop("Static B0 is missing from production$kobe")

  out = data.frame(
    year = k$year,
    stock = k$ssb_b0,
    harvest = k$harvest,
    stringsAsFactors = FALSE)
  out = out[is.finite(out$year) & is.finite(out$stock) & is.finite(out$harvest), ]
  attr(out, "static_b0") = as.numeric(b0)
  out
}

kobePhase = function(ssDir, production, metadata, nDraws = 800L, seed = 2026L,
                     bLim = 0.2) {
  if (!requireNamespace("r4ss", quietly = TRUE))
    stop("Package r4ss is required")
  if (!requireNamespace("sstruth", quietly = TRUE) ||
      !exists("ss3mvln", where = asNamespace("sstruth"), inherits = FALSE))
    stop("sstruth::ss3mvln is required for the phase clouds")

  maj = majuroTrack(production)
  b0 = attr(maj, "static_b0")
  k = production$kobe
  trk = data.frame(
    year = k$year,
    stock = k$stock,
    harvest = k$harvest,
    stringsAsFactors = FALSE)
  trk = trk[is.finite(trk$year) & is.finite(trk$stock) & is.finite(trk$harvest), ]

  rep = r4ss::SS_output(
    ssDir, covar = TRUE, verbose = FALSE, printstats = FALSE,
    hidewarn = TRUE, NoCompOK = TRUE)
  if (is.null(rep$CoVar) || !nrow(rep$CoVar))
    stop("CoVar missing in ", ssDir, ". The phase cloud needs an SS3 run with covariance.")

  set.seed(seed)
  mv = sstruth::ss3mvln(rep, mc = nDraws, method = "joint", Fref = "MSY", fwd = FALSE)
  ey = metadata$endyr
  kb = mv$kb[mv$kb$year == ey, , drop = FALSE]
  if (!nrow(kb))
    stop("MVLN draws have no rows for the terminal year ", ey)

  kobeCloud = data.frame(
    iter = kb$iter,
    year = kb$year,
    stock = kb$stock,
    harvest = kb$harvest,
    stringsAsFactors = FALSE)
  kobeCloud = kobeCloud[is.finite(kobeCloud$stock) & is.finite(kobeCloud$harvest), ]

  majuroCloud = data.frame(
    iter = kb$iter,
    year = kb$year,
    stock = kb$SSB / b0,
    harvest = kb$harvest,
    stringsAsFactors = FALSE)
  majuroCloud = majuroCloud[is.finite(majuroCloud$stock) & is.finite(majuroCloud$harvest), ]

  out = list(
    kobe = trk,
    majuro = maj,
    kobeCloud = kobeCloud,
    majuroCloud = majuroCloud)
  attr(out, "stock") = basename(normalizePath(ssDir, winslash = "/", mustWork = FALSE))
  attr(out, "endyr") = ey
  attr(out, "static_b0") = b0
  attr(out, "bLim") = bLim
  attr(out, "nDraws") = as.integer(nDraws)
  attr(out, "seed") = as.integer(seed)
  out
}
