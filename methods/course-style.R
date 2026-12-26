# Shared plot labels, colours, and theme for the course notebooks.
#
#   source("../methods/course-style.R")
#
# Needs ggplot2. Stock codes stay as folder names; labStock() turns them
# into ocean names for tables and facets.

stockLab=c(
  "bsh-iotc" = "Indian Ocean",
  "bsh-natl" = "North Atlantic",
  "bsh-satl" = "South Atlantic")

labStock<-function(x)
  ifelse(x %in% names(stockLab), unname(stockLab[x]), as.character(x))

pal=c(
  navy = "#1b4f72", rust = "#b03a2e",
  orange = "#d4762c", green = "#1a7a4c")

themeOm<-function() {
  theme_bw(base_size = 12) +
    theme(
      legend.position = "bottom",
      legend.title = element_blank(),
      strip.background = element_rect(fill = "grey95", colour = NA),
      panel.grid.minor = element_blank(),
      plot.title = element_text(face = "bold", size = 12))
}

# Lognormal SD from a CV: sd = sqrt(log(1 + cv^2)).
cv2lsd<-function(cv) sqrt(log(1 + cv^2))
