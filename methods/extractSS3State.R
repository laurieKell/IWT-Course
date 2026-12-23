# Extract current and historical Kobe state from SS3 folders.
#
#   source("../methods/extractSS3State.R")
#   one =extractSS3State("P:/zbook/datasets/ss3/bsh-io")
#   all =extractSS3State("P:/zbook/datasets/ss3")
#
# stock is B/Bmsy and harvest is F/Fmsy, the same names as the kobe package
# (kobeSS3) and the course kb extract. historical is the assessment-year series.
# current is the terminal assessment year.
#
# The MLE series is read from the Report.sso Kobe table. Forecast years are
# dropped unless forecast=TRUE. When derived_posteriors.sso holds more than one
# iteration, sims and pts carry the draws, scaled to the same ratios.
#
# probs=TRUE adds MVLN quadrant probabilities from FLRebuild. The installed
# package keeps kobeProbs() internal, so the extractor calls that function.
# Probabilities are computed on the same stock and harvest ratios as the Kobe
# table. A missing Hessian, a zero standard error, or a missing covariance
# leaves the probability columns as NA.

.ss3HasReport<-function(dir)
  file.exists(file.path(dir, "Report.sso"))

.ss3SkipDir<-function(nm)
  grepl("^(retrospectives?|hindcast.*|forward|backtests?|original|_batch|bin)$",
        nm, ignore.case = TRUE)

# A folder with Report.sso is one run. A parent folder is scanned for runs in
# its children and grandchildren. Diagnostic folders are left out.
findSS3Runs<-function(path) {
  path=normalizePath(path, winslash = "/", mustWork = TRUE)
  if (.ss3HasReport(path))
    return(path)

  out=character()
  kids=list.dirs(path, recursive = FALSE, full.names = TRUE)
  for (kid in kids) {
    if (.ss3SkipDir(basename(kid)))
      next
    if (.ss3HasReport(kid))
      out=c(out, kid)
    grands=list.dirs(kid, recursive = FALSE, full.names = TRUE)
    for (g in grands) {
      if (.ss3SkipDir(basename(g)))
        next
      if (.ss3HasReport(g))
        out=c(out, g)
    }
  }
  unique(normalizePath(out, winslash = "/", mustWork = FALSE))
}

.ss3Quadrant<-function(b, f) {
  ifelse(!is.finite(b) | !is.finite(f), "unknown",
  ifelse(b >= 1 & f <= 1, "green",
  ifelse(b >= 1 & f > 1, "subject to overfishing",
  ifelse(b < 1 & f <= 1, "overfished",
         "overfished and subject to overfishing"))))
}

.ss3Current<-function(historical) {
  if (is.null(historical) || !nrow(historical))
    return(historical)
  yy=max(historical$year[is.finite(historical$year)], na.rm = TRUE)
  cur=historical[historical$year == yy, , drop = FALSE]
  cur$quadrant=.ss3Quadrant(cur$stock, cur$harvest)
  cur$overfished=cur$stock < 1
  cur$overfishing=cur$harvest > 1
  rownames(cur)=NULL
  cur
}

.ss3ReadReport<-function(dir) {
  report=file.path(dir, "Report.sso")
  if (!file.exists(report))
    stop("Report.sso not found in: ", dir)
  readLines(report, warn = FALSE)
}

# Assessment years are the TIMESERIES rows marked TIME or MAIN.
.ss3AssessYears<-function(lines) {
  annual=grep("^[0-9]+ +(TIME|MAIN)( |$)", lines, value = TRUE)
  seasonal=grep("^[0-9]+ +[0-9]+ +(TIME|MAIN)( |$)", lines, value = TRUE)
  yrs=c(
    as.integer(sub("^([0-9]+).*", "\\1", annual)),
    as.integer(sub("^[0-9]+ +([0-9]+).*", "\\1", seasonal)))
  unique(yrs[is.finite(yrs)])
}

.ss3KobeTable<-function(lines) {
  toc=grepl("^[[:space:]]*[YNXynx][[:space:]].*Kobe_Plot", lines)
  sec=grep("Kobe_Plot", lines)
  sec=sec[!toc[sec]]
  if (!length(sec))
    return(NULL)
  i=sec[length(sec)]
  note=lines[i:min(length(lines), i + 6)]
  fNote=note[grepl("F_report_basis_is_not", note)]
  msy=note[grepl("MSY_basis", note)]

  hdr=NA_integer_
  last=min(length(lines), i + 12)
  if (i + 1 <= last) {
    for (j in (i + 1):last) {
      if (grepl("^[[:space:]]*(Yr|Year)[[:space:]]+B/B", lines[j], ignore.case = TRUE)) {
        hdr=j
        break
      }
    }
  }
  if (!is.finite(hdr))
    return(NULL)

  rows=list()
  if (hdr < length(lines)) {
    for (j in (hdr + 1):length(lines)) {
      ln=trimws(lines[j])
      if (!nzchar(ln) || grepl("^#", ln))
        break
      bits=strsplit(ln, "[[:space:]]+")[[1]]
      if (length(bits) < 3 || !grepl("^[0-9]+$", bits[1]))
        break
      rows[[length(rows) + 1]]=data.frame(
        year = as.integer(bits[1]),
        stock = suppressWarnings(as.numeric(bits[2])),
        harvest = suppressWarnings(as.numeric(bits[3])),
        stringsAsFactors = FALSE)
    }
  }
  if (!length(rows))
    return(NULL)

  list(
    historical = do.call(rbind, rows),
    msy_basis = if (length(msy)) sub("^[[:space:]]*MSY_basis:_*", "", msy[1]) else NA_character_,
    f_note = if (length(fNote)) trimws(fNote[1]) else NA_character_)
}

# Fallback when the report has no Kobe table: SSB/SSB_MSY and F on the MSY scale.
.ss3DerivedState<-function(lines) {
  start=grep("^[[:space:]]*DERIVED_QUANTITIES", lines)
  start=start[!grepl("^[[:space:]]*[YNXynx][[:space:]]", lines[start])]
  if (!length(start))
    return(NULL)
  i=start[length(start)]
  block=lines[i:min(length(lines), i + 4000)]
  stopAt=grep("^[[:space:]]*[A-Za-z].*report:", block)
  stopAt=stopAt[stopAt > 1]
  if (length(stopAt))
    block=block[seq_len(stopAt[1] - 1)]

  lab=sub("^[[:space:]]*([^[:space:]]+).*", "\\1", block)
  val=suppressWarnings(as.numeric(sub("^[[:space:]]*[^[:space:]]+[[:space:]]+([^[:space:]]+).*", "\\1", block)))
  names(val)=lab

  ssb=val[grepl("^SSB_[0-9]+$", names(val))]
  ff=val[grepl("^F_[0-9]+$", names(val))]
  if (!length(ssb) || !("SSB_MSY" %in% names(val)))
    return(NULL)

  years=as.integer(sub("^SSB_", "", names(ssb)))
  fyears=as.integer(sub("^F_", "", names(ff)))
  years=intersect(years, fyears)
  if (!length(years))
    return(NULL)

  bmsy=unname(val[["SSB_MSY"]])
  fmsy=if ("annF_MSY" %in% names(val)) unname(val[["annF_MSY"]]) else NA_real_
  stock=unname(ssb[paste0("SSB_", years)]) / bmsy
  harvest=unname(ff[paste0("F_", years)])

  basis=lines[grepl("F_report_basis:", lines)]
  ratio=length(basis) && grepl("Fmsy|F_MSY|Btgt", basis[length(basis)], ignore.case = TRUE)
  if (!ratio && is.finite(fmsy) && fmsy > 0)
    harvest=harvest / fmsy

  list(
    historical = data.frame(year = years, stock = stock, harvest = harvest,
                            stringsAsFactors = FALSE),
    msy_basis = "derived quantities",
    f_note = if (length(basis)) trimws(basis[length(basis)]) else NA_character_)
}

.ss3Near<-function(x, y, tol = 0.02) {
  is.finite(x) && is.finite(y) && abs(x - y) <= tol * max(1, abs(y))
}

# derived_posteriors.sso repeats the header and often labels every draw Iter 0.
.ss3PostTable<-function(file) {
  lines=readLines(file, warn = FALSE)
  lines=lines[nzchar(trimws(lines))]
  if (length(lines) < 2)
    return(NULL)
  hdr=strsplit(trimws(lines[1]), "[[:space:]]+")[[1]]
  if (!length(hdr) || !identical(hdr[1], "Iter"))
    return(NULL)

  rows=vector("list", length(lines) - 1)
  n=0L
  for (ln in lines[-1]) {
    bits=strsplit(trimws(ln), "[[:space:]]+")[[1]]
    if (!length(bits) || identical(bits[1], hdr[1]))
      next
    if (!is.finite(suppressWarnings(as.numeric(bits[1]))))
      next
    if (length(bits) < length(hdr))
      bits=c(bits, rep(NA_character_, length(hdr) - length(bits)))
    n=n + 1L
    rows[[n]]=bits[seq_along(hdr)]
  }
  if (n < 2)
    return(NULL)

  mat=do.call(rbind, rows[seq_len(n)])
  dat=as.data.frame(mat, stringsAsFactors = FALSE)
  names(dat)=hdr
  for (nm in hdr)
    dat[[nm]]=suppressWarnings(as.numeric(dat[[nm]]))
  if (length(unique(dat$Iter)) < nrow(dat))
    dat$Iter=seq_len(nrow(dat))
  dat
}

.ss3ReadPosts<-function(dir, historical, endyr) {
  file=file.path(dir, "derived_posteriors.sso")
  if (!file.exists(file) || is.null(historical) || !nrow(historical))
    return(NULL)

  dat=tryCatch(.ss3PostTable(file), error = function(e) NULL)
  if (is.null(dat) || nrow(dat) < 2 || !("Iter" %in% names(dat)))
    return(NULL)

  years=historical$year
  ssbCols=paste0("SSB_", years)
  fCols=paste0("F_", years)
  brCols=paste0("Bratio_", years)
  if (!all(ssbCols %in% names(dat)) || !all(fCols %in% names(dat)))
    return(NULL)
  if (!("SSB_MSY" %in% names(dat)))
    return(NULL)

  ref=historical[historical$year == endyr, , drop = FALSE]
  i0=which.min(dat$Iter)
  bmsy0=as.numeric(dat$SSB_MSY[i0])
  ssb0=as.numeric(dat[[paste0("SSB_", endyr)]][i0])
  f0=as.numeric(dat[[paste0("F_", endyr)]][i0])
  br0=if (paste0("Bratio_", endyr) %in% names(dat))
    as.numeric(dat[[paste0("Bratio_", endyr)]][i0]) else NA_real_
  fmsy0=if ("annF_MSY" %in% names(dat)) as.numeric(dat$annF_MSY[i0]) else NA_real_

  useBratio=.ss3Near(br0, ref$stock) && !.ss3Near(ssb0 / bmsy0, ref$stock)
  if (.ss3Near(f0, ref$harvest)) {
    fDiv=1
  } else if (.ss3Near(f0 / fmsy0, ref$harvest)) {
    fDiv=NA_real_
  } else {
    fDiv=1
  }

  sims=do.call(rbind, lapply(seq_along(years), function(k) {
    bmsy=as.numeric(dat$SSB_MSY)
    stock=if (isTRUE(useBratio) && brCols[k] %in% names(dat)) {
      as.numeric(dat[[brCols[k]]])
    } else {
      as.numeric(dat[[ssbCols[k]]]) / bmsy
    }
    f=as.numeric(dat[[fCols[k]]])
    harvest=if (is.na(fDiv)) {
      fmsy=if ("annF_MSY" %in% names(dat)) as.numeric(dat$annF_MSY) else rep(NA_real_, nrow(dat))
      f / fmsy
    } else {
      f
    }
    data.frame(
      iter = dat$Iter,
      year = years[k],
      stock = stock,
      harvest = harvest,
      stringsAsFactors = FALSE)
  }))
  sims=sims[order(sims$iter, sims$year), ]
  rownames(sims)=NULL
  sims
}

.ss3ProbCols<-c("sigmaLogB", "sigmaLogF", "rhoLog",
                "pNotOverfished", "pNoOverfishing",
                "green", "red", "yellow", "orange")

.ss3EmptyProb<-function(years) {
  out=data.frame(year = years, stringsAsFactors = FALSE)
  for (nm in .ss3ProbCols)
    out[[nm]]=NA_real_
  out
}

.ss3BindProb<-function(historical, prob) {
  if (is.null(historical) || !nrow(historical))
    return(historical)
  if (is.null(prob) || !nrow(prob))
    prob=.ss3EmptyProb(historical$year)
  historical=merge(historical, prob[, c("year", .ss3ProbCols), drop = FALSE],
                   by = "year", all.x = TRUE, sort = FALSE)
  historical=historical[order(historical$year), , drop = FALSE]
  rownames(historical)=NULL
  historical
}

# FLRebuild 0.2.2 documents kobeProbs but does not export it.
.ss3KobeProbs<-function() {
  if (!requireNamespace("FLRebuild", quietly = TRUE))
    stop("Package FLRebuild is required for MVLN probabilities")
  if ("kobeProbs" %in% getNamespaceExports("FLRebuild"))
    return(FLRebuild::kobeProbs)
  fn=get0("kobeProbs", envir = asNamespace("FLRebuild"), inherits = FALSE)
  if (is.null(fn))
    stop("FLRebuild has no kobeProbs")
  fn
}

.ss3RequireMvln<-function() {
  miss=c("r4ss", "FLRebuild", "mvtnorm")
  miss=miss[!vapply(miss, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss))
    stop("Install ", paste(miss, collapse = ", "),
         " for MVLN probabilities. Run source(\"scripts/pkgs.R\") from the project folder.")
  invisible(.ss3KobeProbs())
}

.ss3ReadSS<-function(dir) {
  ss=NULL
  invisible(utils::capture.output(
    ss <- suppressWarnings(suppressMessages(
      r4ss::SS_output(dir, verbose = FALSE, printstats = FALSE,
                      covar = TRUE, hidewarn = TRUE, NoCompOK = TRUE))),
    type = "output"))
  ss
}

.ss3DqCol<-function(dq, want) {
  hit=which(tolower(names(dq)) == want)
  if (!length(hit))
    return(NULL)
  dq[[hit[1]]]
}

.ss3DqHat<-function(dq, label) {
  lab=.ss3DqCol(dq, "label")
  val=.ss3DqCol(dq, "value")
  se=.ss3DqCol(dq, "stddev")
  if (is.null(lab) || is.null(val) || is.null(se))
    return(c(value = NA_real_, se = NA_real_))
  i=match(label, lab)
  if (is.na(i))
    return(c(value = NA_real_, se = NA_real_))
  c(value = as.numeric(val[i]), se = as.numeric(se[i]))
}

.ss3Corr<-function(covar, a, b) {
  if (identical(a, b))
    return(1)
  if (is.null(covar) || !nrow(covar))
    return(NA_real_)
  nm=tolower(names(covar))
  i=which(nm == "label.i")
  j=which(nm == "label.j")
  r=which(nm == "corr")
  if (!length(i) || !length(j) || !length(r))
    return(NA_real_)
  li=covar[[i[1]]]
  lj=covar[[j[1]]]
  hit=which((li == a & lj == b) | (li == b & lj == a))
  if (!length(hit))
    return(NA_real_)
  as.numeric(covar[[r[1]]][hit[1]])
}

.ss3Cov<-function(dq, covar, a, b) {
  ha=.ss3DqHat(dq, a)
  hb=.ss3DqHat(dq, b)
  rho=.ss3Corr(covar, a, b)
  if (!is.finite(ha["se"]) || !is.finite(hb["se"]) || !is.finite(rho))
    return(NA_real_)
  unname(rho * ha["se"] * hb["se"])
}

# Delta-method value and gradient of a ratio, or of the quantity itself.
.ss3Ratio<-function(dq, num, den = NULL) {
  hn=.ss3DqHat(dq, num)
  if (!is.finite(hn["value"]))
    return(NULL)
  if (is.null(den)) {
    return(list(
      value = unname(hn["value"]),
      labels = num,
      grad = 1))
  }
  hd=.ss3DqHat(dq, den)
  if (!is.finite(hd["value"]) || hd["value"] == 0)
    return(NULL)
  list(
    value = unname(hn["value"] / hd["value"]),
    labels = c(num, den),
    grad = c(1 / hd["value"], -hn["value"] / hd["value"]^2))
}

.ss3RatioSE<-function(dq, covar, ratio) {
  if (is.null(ratio))
    return(NA_real_)
  v=0
  labs=ratio$labels
  g=ratio$grad
  for (i in seq_along(labs)) {
    for (j in seq_along(labs)) {
      cij=.ss3Cov(dq, covar, labs[i], labs[j])
      if (!is.finite(cij))
        return(NA_real_)
      v=v + g[i] * g[j] * cij
    }
  }
  if (!is.finite(v) || v <= 0)
    return(NA_real_)
  sqrt(v)
}

.ss3RatioCorr<-function(dq, covar, a, b, seA, seB) {
  if (is.null(a) || is.null(b) || !is.finite(seA) || !is.finite(seB) ||
      seA <= 0 || seB <= 0)
    return(NA_real_)
  cv=0
  for (i in seq_along(a$labels)) {
    for (j in seq_along(b$labels)) {
      cij=.ss3Cov(dq, covar, a$labels[i], b$labels[j])
      if (!is.finite(cij))
        return(NA_real_)
      cv=cv + a$grad[i] * b$grad[j] * cij
    }
  }
  rho=cv / (seA * seB)
  if (!is.finite(rho))
    return(NA_real_)
  max(-1, min(1, rho))
}

.ss3StockRatio<-function(dq, year, stock) {
  labB=sprintf("Bratio_%d", year)
  br=.ss3Ratio(dq, labB)
  if (!is.null(br) && .ss3Near(br$value, stock))
    return(br)
  labS=sprintf("SSB_%d", year)
  alt=.ss3Ratio(dq, labS, "SSB_MSY")
  if (!is.null(alt) && .ss3Near(alt$value, stock))
    return(alt)
  NULL
}

.ss3HarvestRatio<-function(dq, year, harvest) {
  labF=sprintf("F_%d", year)
  ff=.ss3Ratio(dq, labF)
  if (!is.null(ff) && .ss3Near(ff$value, harvest))
    return(ff)
  alt=.ss3Ratio(dq, labF, "annF_MSY")
  if (!is.null(alt) && .ss3Near(alt$value, harvest))
    return(alt)
  NULL
}

.ss3ClampProb<-function(pr) {
  cols=c("pNotOverfished", "pNoOverfishing", "green", "red", "yellow", "orange")
  for (nm in cols) {
    x=pr[[nm]]
    x[is.finite(x) & x < 0 & x > -1e-8]=0
    x[is.finite(x) & x > 1 & x < 1 + 1e-8]=1
    pr[[nm]]=x
  }
  pr
}

.ss3ProbYear<-function(dq, covar, year, stock, harvest, kobeProbs) {
  empty=.ss3EmptyProb(year)
  labB=sprintf("Bratio_%d", year)
  labF=sprintf("F_%d", year)
  br=.ss3DqHat(dq, labB)
  ff=.ss3DqHat(dq, labF)

  # Direct FLRebuild call when the SS labels already are the Kobe ratios.
  if (.ss3Near(br["value"], stock) && .ss3Near(ff["value"], harvest)) {
    pr=tryCatch(kobeProbs(dq, covar, year), error = function(e) NULL)
    if (is.null(pr) || !nrow(pr))
      return(empty)
    pr=.ss3ClampProb(pr[1, .ss3ProbCols, drop = FALSE])
    return(cbind(year = year, pr, stringsAsFactors = FALSE))
  }

  b=.ss3StockRatio(dq, year, stock)
  f=.ss3HarvestRatio(dq, year, harvest)
  if (is.null(b) || is.null(f))
    return(empty)

  seB=.ss3RatioSE(dq, covar, b)
  seF=.ss3RatioSE(dq, covar, f)
  rho=.ss3RatioCorr(dq, covar, b, f, seB, seF)
  if (!is.finite(seB) || !is.finite(seF) || !is.finite(rho))
    return(empty)

  dq2=data.frame(
    Label = c(labB, labF),
    Value = c(stock, harvest),
    StdDev = c(seB, seF),
    stringsAsFactors = FALSE)
  cv2=data.frame(
    label.i = labB,
    label.j = labF,
    corr = rho,
    stringsAsFactors = FALSE)
  pr=tryCatch(kobeProbs(dq2, cv2, year), error = function(e) NULL)
  if (is.null(pr) || !nrow(pr))
    return(empty)
  pr=.ss3ClampProb(pr[1, .ss3ProbCols, drop = FALSE])
  cbind(year = year, pr, stringsAsFactors = FALSE)
}

.ss3PositiveSE<-function(x)
  is.finite(x) && x > 0

# One pass over the report. Repeated greps are too slow on the large files.
.ss3ReportSE<-function(lines) {
  hit=grep("^[[:space:]]*(Bratio_|SSB_|F_)[^[:space:]]*[[:space:]]+[-+0-9.eE]+[[:space:]]+[-+0-9.eE]+",
           lines, value = TRUE)
  if (!length(hit))
    return(stats::setNames(numeric(), character()))
  bits=strsplit(trimws(hit), "[[:space:]]+")
  lab=vapply(bits, `[`, character(1), 1)
  se=vapply(bits, function(z) suppressWarnings(as.numeric(z[3])), numeric(1))
  keep=!duplicated(lab, fromLast = TRUE)
  stats::setNames(se[keep], lab[keep])
}

# A Hessian is worth reading only when the report already carries a usable SE.
.ss3CanMvln<-function(lines, historical) {
  se=.ss3ReportSE(lines)
  if (!length(se))
    return(FALSE)
  bmsy=unname(se["SSB_MSY"])
  for (yy in historical$year) {
    br=unname(se[sprintf("Bratio_%d", yy)])
    ssb=unname(se[sprintf("SSB_%d", yy)])
    ff=unname(se[sprintf("F_%d", yy)])
    stockSE=.ss3PositiveSE(br) ||
      (.ss3PositiveSE(ssb) && .ss3PositiveSE(bmsy))
    if (stockSE && .ss3PositiveSE(ff))
      return(TRUE)
  }
  FALSE
}

.ss3MvlnProbs<-function(dir, historical, lines) {
  note="no covar.sso"
  if (!nrow(historical))
    return(list(historical = historical, note = note))
  if (!file.exists(file.path(dir, "covar.sso")))
    return(list(historical = .ss3BindProb(historical, NULL), note = note))
  if (!.ss3CanMvln(lines, historical))
    return(list(historical = .ss3BindProb(historical, NULL), note = "no usable Hessian"))

  ss=tryCatch(.ss3ReadSS(dir), error = function(e) e)
  if (inherits(ss, "error") || is.null(ss)) {
    note=if (inherits(ss, "error")) conditionMessage(ss) else "SS_output failed"
    return(list(historical = .ss3BindProb(historical, NULL), note = note))
  }
  if (is.null(ss$derived_quants) || is.null(ss$CoVar) || !nrow(ss$CoVar))
    return(list(historical = .ss3BindProb(historical, NULL), note = "CoVar missing"))

  kobeProbs=.ss3KobeProbs()
  rows=lapply(seq_len(nrow(historical)), function(i) {
    .ss3ProbYear(ss$derived_quants, ss$CoVar, historical$year[i],
                 historical$stock[i], historical$harvest[i], kobeProbs)
  })
  prob=do.call(rbind, rows)
  rownames(prob)=NULL
  historical=.ss3BindProb(historical, prob)

  endyr=max(historical$year)
  cur=historical$green[historical$year == endyr]
  note=if (length(cur) && any(is.finite(cur))) "mvln" else "no usable Hessian"
  list(historical = historical, note = note)
}

.ss3StateOne<-function(dir, forecast = FALSE, posts = TRUE, probs = TRUE) {
  dir=normalizePath(dir, winslash = "/", mustWork = TRUE)
  lines=.ss3ReadReport(dir)
  src=.ss3KobeTable(lines)
  source="Kobe_Plot"
  if (is.null(src)) {
    src=.ss3DerivedState(lines)
    source="derived_quantities"
  }
  if (is.null(src) || !nrow(src$historical))
    stop("no Kobe state in Report.sso: ", dir)

  historical=src$historical
  historical=historical[is.finite(historical$year) &
                          is.finite(historical$stock) &
                          is.finite(historical$harvest), , drop = FALSE]
  historical=historical[order(historical$year), , drop = FALSE]
  rownames(historical)=NULL

  assess=.ss3AssessYears(lines)
  endyr=if (length(assess)) max(assess) else max(historical$year)
  startyr=if (length(assess)) min(assess) else min(historical$year)
  if (!isTRUE(forecast) && length(assess))
    historical=historical[historical$year %in% assess, , drop = FALSE]
  if (!nrow(historical))
    stop("Kobe years do not overlap the assessment years: ", dir)

  probNote="off"
  if (isTRUE(probs)) {
    pr=tryCatch(.ss3MvlnProbs(dir, historical, lines), error = function(e) e)
    if (inherits(pr, "error")) {
      historical=.ss3BindProb(historical, NULL)
      probNote=conditionMessage(pr)
    } else {
      historical=pr$historical
      probNote=pr$note
    }
  }

  sims=NULL
  pts=NULL
  if (isTRUE(posts)) {
    sims=tryCatch(.ss3ReadPosts(dir, historical, endyr), error = function(e) NULL)
    if (!is.null(sims) && nrow(sims)) {
      pts=sims[sims$year == endyr, , drop = FALSE]
      rownames(pts)=NULL
    }
  }

  meta=list(
    dir = dir,
    startyr = startyr,
    endyr = endyr,
    source = source,
    msy_basis = src$msy_basis,
    f_note = src$f_note,
    n_years = nrow(historical),
    n_iter = if (is.null(sims)) 1L else length(unique(sims$iter)),
    post_match = if (is.null(pts) || !nrow(pts)) NA else {
      ref=.ss3Current(historical)
      .ss3Near(pts$stock[1], ref$stock) && .ss3Near(pts$harvest[1], ref$harvest)
    },
    probs = probNote)

  list(
    meta = meta,
    historical = historical,
    current = .ss3Current(historical),
    sims = sims,
    pts = pts)
}

.bindState<-function(xs, field) {
  rows=lapply(names(xs), function(id) {
    x=xs[[id]][[field]]
    if (is.null(x) || !nrow(x))
      return(NULL)
    cbind(id = id, x, stringsAsFactors = FALSE)
  })
  rows=rows[!vapply(rows, is.null, logical(1))]
  if (!length(rows))
    return(NULL)
  out=do.call(rbind, rows)
  rownames(out)=NULL
  out
}

#' Extract current and historical Kobe state from SS3 runs
#'
#' @param path One SS3 run folder, or a folder of runs.
#' @param forecast Keep forecast years from the Kobe table.
#' @param posts Read derived_posteriors.sso when it has more than one iteration.
#' @param probs Add FLRebuild MVLN quadrant probabilities.
#' @return A list with historical and current state. A parent folder also
#'   returns stacked tables, run metadata, and any folders that could not be read.
extractSS3State<-function(path, forecast = FALSE, posts = TRUE, probs = TRUE) {
  runs=findSS3Runs(path)
  if (!length(runs))
    stop("no SS3 Report.sso found under: ", path)
  if (isTRUE(probs))
    .ss3RequireMvln()

  root=normalizePath(path, winslash = "/", mustWork = TRUE)
  ids=if (length(runs) == 1 && identical(runs, root)) {
    basename(runs)
  } else {
    rel=substring(runs, nchar(root) + 2)
    rel[!nzchar(rel)]=basename(runs[!nzchar(rel)])
    gsub("\\\\", "/", rel)
  }
  names(runs)=ids

  got=list()
  failed=list()
  for (id in ids) {
    ans=tryCatch(
      .ss3StateOne(runs[[id]], forecast = forecast, posts = posts, probs = probs),
      error = function(e) e)
    if (inherits(ans, "error")) {
      failed[[length(failed) + 1]]=data.frame(
        id = id, dir = runs[[id]], error = conditionMessage(ans),
        stringsAsFactors = FALSE)
    } else {
      got[[id]]=ans
    }
  }

  if (!length(got) && length(runs) == 1)
    stop(failed[[1]]$error)

  if (length(runs) == 1 && length(got) == 1)
    return(got[[1]])

  meta=do.call(rbind, lapply(names(got), function(id) {
    m=got[[id]]$meta
    data.frame(
      id = id,
      dir = m$dir,
      startyr = m$startyr,
      endyr = m$endyr,
      source = m$source,
      msy_basis = m$msy_basis,
      f_note = m$f_note,
      n_years = m$n_years,
      n_iter = m$n_iter,
      post_match = m$post_match,
      probs = m$probs,
      stringsAsFactors = FALSE)
  }))

  list(
    historical = .bindState(got, "historical"),
    current = .bindState(got, "current"),
    sims = .bindState(got, "sims"),
    pts = .bindState(got, "pts"),
    meta = meta,
    failed = if (length(failed)) do.call(rbind, failed) else NULL,
    runs = got)
}

if (FALSE) {
  source("methods/extractSS3State.R")
  bsh=extractSS3State("P:/zbook/datasets/ss3/bsh-io")
  bsh$current
  ss3=extractSS3State("P:/zbook/datasets/ss3")
  ss3$current
  ss3$meta[, c("id", "probs")]
}
