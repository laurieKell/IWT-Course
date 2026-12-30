# JABBA3 inputs from the SS3 extracts, data/<stock>/RData/.
#
#   source("../methods/course-style.R")
#   source("../methods/jabba-cpue.R")
#
# Needs FLCore and JABBA3. Used by examples/11_jabba_bsh_iotc.Rmd and 07.1,
# so both fit the same data.

# Catch and the chosen indices. Years before firstYear are left out, or kept
# with a larger SE when seEarly = c(catch = , index = ) is given.
cpueData<-function(rdDir, id, indices, firstYear = NULL, seEarly = NULL) {
  meta=readRDS(file.path(rdDir, "metadata.rds"))
  stk=readRDS(file.path(rdDir, "flstock.rds"))
  u=readRDS(file.path(rdDir, "cpue.rds"))
  missing=setdiff(indices, unique(as.character(u$name)))
  if (length(missing))
    stop("Index not in cpue.rds: ", paste(missing, collapse = ", "))

  cq=as.data.frame(unitSums(catch(stk)))
  catch=data.frame(year = cq$year, catch = cq$data)
  catch=catch[catch$year >= meta$startyr & catch$year <= meta$endyr, ]
  years=sort(unique(u$year[u$name %in% indices]))
  cpue=data.frame(year = years)
  for (nm in indices) {
    d=u[u$name == nm, ]
    cpue[[nm]]=d$obs[match(years, d$year)]
  }

  if (is.null(firstYear))
    return(jb3_data(catch, cpue, stock = id))
  if (is.null(seEarly))
    return(jb3_data(catch[catch$year >= firstYear, ],
                    cpue[cpue$year >= firstYear, ], stock = id))

  se=cpue
  se[indices]=ifelse(se$year < firstYear, seEarly[["index"]], 0.2)
  catchSe=data.frame(
    year = catch$year,
    se = ifelse(catch$year < firstYear, seEarly[["catch"]], 0.1))
  jb3_data(catch, cpue, se, catch.se = catchSe, stock = id)
}
