# Read and check a stock laid out as in mystock/README.md.
#
#   source("../methods/my-stock.R")
#   my = readMyStock("example")
#   checkMyStock(my)

readMyStock<-function(dir) {
  get<-function(file) {
    f = file.path(dir, file)
    if (!file.exists(f)) return(NULL)
    d = read.csv(f, stringsAsFactors = FALSE)
    names(d) = trimws(names(d))
    d = d[rowSums(!is.na(d) & d != "") > 0, , drop = FALSE]
    if (nrow(d)) d else NULL
  }
  if (!dir.exists(dir)) stop("No folder called ", dir, ". Copy mystock/example and rename it.")

  info = get("stock.csv")
  lhTab = get("lifehistory.csv")
  if (is.null(lhTab)) stop("lifehistory.csv is needed.")
  lhTab$value = as.numeric(lhTab$value)
  lhTab$cv = as.numeric(lhTab$cv)
  has = !is.na(lhTab$value)
  cv = setNames(lhTab$cv, lhTab$param)
  my = list(dir = dir, name = basename(dir), lhTab = lhTab,
            lh = setNames(lhTab$value[has], lhTab$param[has]), cv = cv[!is.na(cv)])
  if (!is.null(info)) my$name = info$value[info$item == "Stock"][1]

  my$catch = get("catch.csv")

  # Index columns are any name; a standard error is <name>_se
  ix = get("index.csv")
  if (!is.null(ix)) {
    nm = setdiff(names(ix)[!grepl("_se$", names(ix))], "year")
    my$index = ix[c("year", nm)]
    my$se = as.data.frame(c(list(year = ix$year), lapply(setNames(nm, nm), function(i) {
      se = ix[[paste0(i, "_se")]]
      if (is.null(se)) rep(NA_real_, nrow(ix)) else as.numeric(se)
    })), check.names = FALSE)
    if (all(is.na(my$se[-1]))) my$se = NULL
  }

  my$lengths = get("lengths.csv")
  if (!is.null(my$lengths)) {
    if (is.null(my$lengths$n)) my$lengths$n = 1                 # one row per fish
    if (is.null(my$lengths$fleet)) my$lengths$fleet = "Fishery"
  }
  my$can = c(jabba = !is.null(my$catch) && !is.null(my$index), flicc = !is.null(my$lengths))
  my
}

# One row per check: "ok", "look" (read it before going on) or "fix"
checkMyStock<-function(my) {
  res = data.frame()
  add<-function(file, check, status, detail = "")
    res <<- rbind(res, data.frame(File = file, Check = check, Status = status, Detail = detail))
  test<-function(file, check, bad, detail = "", level = "fix")
    add(file, check, if (isTRUE(bad)) level else "ok", if (isTRUE(bad)) detail else "")
  list2<-function(x) paste(head(x, 8), collapse = ", ")

  need = c("linf", "k", "M", "L50", "L95", "a", "b", "s", "amax")
  lost = setdiff(need, names(my$lh))
  test("lifehistory", "All values given", length(lost) > 0, paste("Missing:", list2(lost)))
  # A value that is missing gives NA, and its check is then left out
  lh = setNames(as.list(my$lh[need]), need)
  known<-function(...) !any(is.na(unlist(lh[c(...)])))
  if (known("L50", "L95", "linf"))
    test("lifehistory", "L50 < L95 < Linf", lh$L50 >= lh$L95 || lh$L95 >= lh$linf, "Check the lengths and their units")
  if (known("a", "b", "linf")) {
    w = lh$a * lh$linf^lh$b
    test("lifehistory", "Weight at Linf is plausible", w < 0.05 || w > 5000, paste(signif(w, 3), "kg: a and b may be for g, mm or another length type"), "look")
  }
  if (known("M", "k"))
    test("lifehistory", "M/k between 0.5 and 3", lh$M / lh$k < 0.5 || lh$M / lh$k > 3, paste("M/k is", round(lh$M / lh$k, 2)), "look")
  if (known("s"))
    test("lifehistory", "Steepness between 0.2 and 1", lh$s <= 0.2 || lh$s >= 1, "Steepness must lie between 0.2 and 1")

  if (is.null(my$catch)) add("catch", "File has data", "look", "No catch: JABBA is skipped") else {
    y = my$catch$year
    gap = setdiff(seq(min(y), max(y)), y[!is.na(my$catch$catch)])
    test("catch", "No missing years", length(gap) > 0, paste("Missing:", list2(gap)))
    test("catch", "One row per year", anyDuplicated(y) > 0, "Sum the fleets first")
    test("catch", "No zero or negative catch", any(my$catch$catch <= 0, na.rm = TRUE), "Is zero a true zero, or not recorded?", "look")
    r = my$catch$catch[-1] / head(my$catch$catch, -1)
    test("catch", "No jump above threefold", any(r > 3 | r < 1 / 3, na.rm = TRUE), paste("In:", list2(y[-1][which(r > 3 | r < 1 / 3)]), "- fishery, or recording?"), "look")
  }

  if (is.null(my$index)) add("index", "File has data", "look", "No index: JABBA is skipped") else {
    for (i in names(my$index)[-1]) {
      v = my$index[[i]]
      yi = my$index$year[!is.na(v)]
      test("index", paste0(i, ": above zero"), any(v <= 0, na.rm = TRUE), "The model takes logs")
      test("index", paste0(i, ": at least 10 years"), length(yi) < 10, paste(length(yi), "years: status will lean on the priors"), "look")
      if (!is.null(my$catch))
        test("index", paste0(i, ": inside the catch years"), any(!yi %in% my$catch$year), "Years with no catch are not used", "look")
    }
  }

  if (is.null(my$lengths)) add("lengths", "File has data", "look", "No lengths: FLicc is skipped") else {
    L = my$lengths
    if ("linf" %in% names(my$lh)) {
      over = sum(L$n[L$len > 1.2 * my$lh[["linf"]]]) / sum(L$n)
      test("lengths", "Few fish above 1.2 Linf", over > 0.01, paste0(round(100 * over, 1), "%: check units, length type and Linf"))
      test("lengths", "Largest fish above 0.6 Linf", max(L$len) < 0.6 * my$lh[["linf"]], "Large fish are missing: a dome, or Linf too high?", "look")
    }
    n = tapply(L$n, L$year, sum)
    test("lengths", "At least 100 fish a year", any(n < 100), paste("Fewer in:", list2(names(n)[n < 100])), "look")
    test("lengths", "At least 2 years", length(n) < 2, "No prediction test is possible", "look")
    test("lengths", "One fleet", length(unique(L$fleet)) > 1, "The steps pool the fleets. Keep the main one, or fit them separately", "look")
  }
  res
}

# Stop with a plain message if a step has no data
needData<-function(my, what)
  if (!my$can[[what]])
    stop("This step needs ", c(jabba = "catch.csv and index.csv", flicc = "lengths.csv")[[what]],
         " in mystock/", my$dir, ". Skip it.", call. = FALSE)

# Each step saves what the next one reads
saveStep<-function(x, my, step) {
  dir.create(file.path(my$dir, "results"), showWarnings = FALSE)
  saveRDS(x, file.path(my$dir, "results", paste0(step, ".rds")))
}
readStep<-function(my, step, from) {
  f = file.path(my$dir, "results", paste0(step, ".rds"))
  if (!file.exists(f)) stop("Run ", from, " first.", call. = FALSE)
  readRDS(f)
}

#' Status and the catch at Fmsy in the last year, one row per posterior draw
#'
#' Uses the draws stored with the fit, so a catch-only fit keeps its NUTS sample.
#' jb3_draws() would replace it with a normal approximation.
#' @param fit a `jabba3()` fit made with `ndraws` above zero, or by NUTS
catchAtFmsy = function(fit) {
  d = fit$draws
  if (is.null(d)) stop("This fit has no posterior draws. Refit with ndraws = 1000.")
  y = ncol(d$B)
  data.frame(BBmsy = d[["B/Bmsy"]][, y], cmsy = d$B[, y] * d$F[, y] / d[["F/Fmsy"]][, y])
}
