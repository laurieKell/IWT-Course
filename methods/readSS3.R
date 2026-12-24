# Read one or more SS3 folders into a named list of extracted objects.
#
#   source("../methods/readSS3.R")
#   one =readSS3("../data/bsh-iotc")
#   many=readSS3(c(bsh = "../data/bsh-iotc", sma = "../data/sma-natl"))
#
# Each stock is grouped as inputs, the SS3 report, data.frame tables, the
# production function, and FLR objects:
#   inputs$metadata, inputs$lenComp
#   report
#   tables$cpue, tables$kobe
#   production
#   flr$flstock, flr$flsr, flr$lenObs, flr$lenFit
# Missing optional pieces are NULL with a message (hard fail only if Report.sso absent).

# Length compositions as FLQuants: one FLQuant per fleet, with dimensions
# length (quant "len") x year x unit (sex: unsexed, female, male), holding the
# observed ("Obs") or fitted ("Exp") proportions of the SS3 length database
# (the `db` of sstruth::ssLen, i.e. r4ss `lendbase`).
lfdFLQ<-function(db, what = c("Obs", "Exp"), fleets = NULL) {
  what=match.arg(what)
  if (!requireNamespace("FLCore", quietly = TRUE))
    stop("Package FLCore is required")
  db=db[db$Kind == "LEN", , drop = FALSE]
  unitLab=c("unsexed", "female", "male")
  flqs=lapply(split(db, list(db$Fleet, db$Part), drop = TRUE), function(d) {
    q=FLCore::as.FLQuant(data.frame(
      quant  = d$Bin,
      year   = d$Yr,
      unit   = unitLab[d$sex + 1],
      season = d$Seas,
      area   = d$Area,
      data   = d[[what]]))
    FLCore::quant(q)="len"
    q})
  nm=vapply(split(db, list(db$Fleet, db$Part), drop = TRUE), function(d) {
    f=d$Fleet[1]
    n=if (!is.null(fleets) && f <= length(fleets)) fleets[f] else paste0("F", f)
    if (d$Part[1] != 0) paste0(n, "_part", d$Part[1]) else n}, character(1))
  names(flqs)=unname(nm)
  FLCore::FLQuants(flqs)
}

readSS3Fn<-function(ss3Dir,covar          = FALSE,
                           simplify_stock = TRUE,
                           quiet          = TRUE) {
  ss3Dir=normalizePath(ss3Dir, winslash="/", mustWork=FALSE)
  report=file.path(ss3Dir, "Report.sso")
  if (!file.exists(report))
    stop("Report.sso not found in: ", ss3Dir)

  need=c("r4ss")
  miss=need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss))
    stop("Install ", paste(miss, collapse = ", "),
         ". Run source(\"scripts/pkgs.R\") from the project folder.")

  if (!requireNamespace("r4ss", quietly = TRUE))
    stop("Package r4ss is required")

  ssOut=r4ss::SS_output(
    ss3Dir,
    verbose = !quiet,
    printstats = FALSE,
    covar = covar,
    hidewarn = TRUE,
    NoCompOK = TRUE
  )

  # Equilibrium / dynamic pieces (optional)
  prdfn=NULL
  if (requireNamespace("FLRebuild", quietly = TRUE) &&
      exists("curveSS", where = asNamespace("FLRebuild"), inherits = FALSE)) {
    prdfn=tryCatch(
      FLRebuild::curveSS(ss3Dir),
      error = function(e) {
        message("curveSS skipped: ", conditionMessage(e))
        NULL
      }
    )
  } else {
    message("FLRebuild::curveSS not available — production = NULL")
  }

  # CPUE residual table (optional)
  u=NULL
  if (requireNamespace("diags", quietly = TRUE)) {
    u=tryCatch(
      diags::diagUss(ss3Dir),
      error = function(e) {
        message("diagUss skipped: ", conditionMessage(e))
        NULL
      }
    )
  }
  if (is.null(u) && !is.null(ssOut$cpue) && nrow(ssOut$cpue)) {
    u=tryCatch({
      cp=ssOut$cpue
      # best-effort residual column names across r4ss versions
      yr=if ("Yr" %in% names(cp)) cp$Yr else cp$year
      nm=if ("Fleet_name" %in% names(cp)) cp$Fleet_name else
            if ("Name" %in% names(cp)) cp$Name else as.character(cp$Fleet)
      obs=if ("Obs" %in% names(cp)) cp$Obs else cp$obs
      exp=if ("Exp" %in% names(cp)) cp$Exp else cp$exp
      data.frame(
        year = yr,
        name = nm,
        obs = obs,
        exp = exp,
        residual = log(pmax(obs, .Machine$double.eps)) -
          log(pmax(exp, .Machine$double.eps)),
        stringsAsFactors = FALSE
      )
    }, error = function(e) {
      message("CPUE table from ssOut$cpue skipped: ", conditionMessage(e))
      NULL
    })
  }

  # Kobe track
  kb=NULL
  if (!is.null(ssOut$Kobe) && is.data.frame(ssOut$Kobe) && nrow(ssOut$Kobe)) {
    kb=ssOut$Kobe
    if (ncol(kb) >= 3)
      names(kb)[1:3]=c("year", "stock", "harvest")
  } else if (!is.null(ssOut$derived_quants)) {
    kb=tryCatch({
      dq=ssOut$derived_quants
      br=dq[grepl("^Bratio_", dq$Label), ]
      fr=dq[grepl("^F_", dq$Label) & grepl("_", dq$Label), ]
      # Prefer Spawner_report-style if Bratio present
      years=as.integer(sub("^Bratio_", "", br$Label))
      data.frame(
        year = years,
        stock = br$Value,
        harvest = NA_real_,
        stringsAsFactors = FALSE
      )
    }, error = function(e) {
      message("Kobe from derived_quants skipped: ", conditionMessage(e))
      NULL
    })
  }

  # Length comps (optional)
  lfd=NULL
  if (requireNamespace("sstruth", quietly = TRUE) &&
      exists("ssLen", where = asNamespace("sstruth"), inherits = FALSE)) {
    lfd=tryCatch(
      sstruth::ssLen(ss3Dir),
      error = function(e) {
        message("ssLen skipped: ", conditionMessage(e))
        NULL
      }
    )
  } else {
    message("sstruth::ssLen not available — lenComp = NULL")
  }
  # Observed and fitted proportions at length as FLQuants, by fleet (lenComp$flq$obs, lenComp$flq$fit)
  if (!is.null(lfd) && !is.null(lfd$db)) {
    lfd$flq=tryCatch(
      list(obs = lfdFLQ(lfd$db, "Obs", ssOut$FleetNames),
           fit = lfdFLQ(lfd$db, "Exp", ssOut$FleetNames)),
      error = function(e) {
        message("length FLQuants skipped: ", conditionMessage(e))
        NULL
      })
  }

  # FLStock (optional)
  stk=NULL
  if (requireNamespace("ss3om", quietly = TRUE) &&
      exists("readFLSss3", where = asNamespace("ss3om"), inherits = FALSE)) {
    stk=tryCatch({
      s=ss3om::readFLSss3(ss3Dir)
      if (isTRUE(simplify_stock) && requireNamespace("FLCore", quietly = TRUE)) {
        s=tryCatch(FLCore::simplify(s), error = function(e) s)
      }
      s
    }, error = function(e) {
      message("readFLSss3 skipped: ", conditionMessage(e))
      NULL
    })
  } else {
    message("ss3om::readFLSss3 not available — flstock = NULL")
  }

  # FLSR (optional)
  srr=NULL
  if (requireNamespace("ss3om", quietly = TRUE) &&
      exists("readFLSRss3", where = asNamespace("ss3om"), inherits = FALSE)) {
    srr=tryCatch({
      s=ss3om::readFLSRss3(ss3Dir)
      s
    }, error = function(e) {
      message("readFLSRss3 skipped: ", conditionMessage(e))
      NULL
    })
  } else {
    message("ss3om::readFLSRss3 not available — flsr = NULL")
  }

  metadata=list(
    dir      = ss3Dir,
    startyr  = ssOut$startyr,
    endyr    = ssOut$endyr,
    fleets   = ssOut$FleetNames,
    n_fleets = length(ssOut$FleetNames),
    covar    = covar)

  lenObs=NULL
  lenFit=NULL
  if (!is.null(lfd) && !is.null(lfd$flq)) {
    lenObs=lfd$flq$obs
    lenFit=lfd$flq$fit
  }

  # inputs, report, data.frame tables, production, FLR objects
  list(
    inputs = list(
      metadata = metadata,
      lenComp  = lfd),
    report = ssOut,
    tables = list(
      cpue = u,
      kobe = kb),
    production = prdfn,
    flr = list(
      flstock = stk,
      flsr    = srr,
      lenObs  = lenObs,
      lenFit  = lenFit))
}

# One object per file written by 01.0_ss-out.Rmd.
ss3Leaves<-function(ss) {
  list(
    metadata   = ss$inputs$metadata,
    lenComp    = ss$inputs$lenComp,
    report     = ss$report,
    cpue       = ss$tables$cpue,
    kobe       = ss$tables$kobe,
    production = ss$production,
    flstock    = ss$flr$flstock,
    flsr       = ss$flr$flsr,
    lenObs     = ss$flr$lenObs,
    lenFit     = ss$flr$lenFit)
}

#' Read SS3 folder(s) into list(s) of extracted objects
#'
#' @param ss3Dirs Character vector of SS3 directories. May be named;
#'   names become list element names. Unnamed dirs use the folder basename.
#' @param covar Passed to r4ss::SS_output (needed for MVLN later).
#' @param simplify_stock Attempt FLCore::simplify on the FLStock.
#' @param quiet Less r4ss console noise.
#' @param save_to Optional directory; writes <name>.RData per stock
#'   (objects: metadata, lenComp, report, cpue, kobe, production,
#'   flstock, flsr, lenObs, lenFit).
#' @return If length(ss3Dirs)==1 and `simplify_one=TRUE`, a single stock list;
#'   otherwise a named list of stock lists.
readSS3<-function(ss3Dirs,covar          = FALSE,
                           simplify_stock = TRUE,
                           quiet          = TRUE,
                           save_to        = NULL,
                           simplify_one   = TRUE) {
  if (!length(ss3Dirs))
    stop("ss3Dirs is empty")

  nms=names(ss3Dirs)
  if (is.null(nms)) nms=rep("", length(ss3Dirs))
  nms=ifelse(nzchar(nms), nms, basename(normalizePath(ss3Dirs, winslash = "/", mustWork = FALSE)))
  # unique names if duplicated basenames
  if (anyDuplicated(nms))
    nms=make.unique(nms, sep = "_")
  names(ss3Dirs)=nms

  out=lapply(ss3Dirs, function(d) {
    suppressWarnings(readSS3Fn(
      ss3Dir = d,
      covar = covar,
      simplify_stock = simplify_stock,
      quiet = quiet
    ))})
  
  names(out)=nms

  if (!is.null(save_to)) {
    if (!dir.exists(save_to))
      dir.create(save_to, recursive = TRUE)
    for (nm in names(out)) {
      e=ss3Leaves(out[[nm]])
      file=file.path(save_to, paste0(nm, ".RData"))
      save(list = names(e), file = file, envir = list2env(e, parent = emptyenv()))
      message("Wrote ", normalizePath(file, winslash = "/"))
    }
  }

  if (isTRUE(simplify_one) && length(out) == 1L)
    return(out[[1L]])
  out}
