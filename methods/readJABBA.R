readJabba<-function(jb){
    
  ts=cbind(year=as.numeric(dimnames(bshNAtlJabba$timeseries)[[1]]),
           rbind(data.frame(bshNAtlJabba$timeseries[,"mu",],stat="mu"),
           data.frame(bshNAtlJabba$timeseries[,"mu",],stat="lci"),
           data.frame(bshNAtlJabba$timeseries[,"mu",],stat="uci")))
  
  dim(bshNAtlJabba$kobe)
  
  trj=bshNAtlJabba$kbtrj
  kb =bshNAtlJabba$kobe
  
  list(ts=ts,trj=trj,kb=kb)}

if (FALSE){
  jb  =readRDS("C:/work/studies/iccat/BSH-MSE-ATL/00_mine/jabba.rds")
  smry=readJabba(jb)
  
  ggplot(smry$ts)+geom_line(aes(year,BBmsy))
  }
