# Prior / Fmsy interval — companion to Rmd/03_bsh-prior.Rmd
# Species list comes from data/lhs.RData (FishLife means).
# A new stock: add a row to lhs.RData, or choose level = stock and type r / Fmsy.

library(shiny)
library(ggplot2)

# runApp() sets the working directory to this folder. Also accept the project root.
lhs_candidates <- unique(normalizePath(c(
  file.path("..", "..", "data", "lhs.RData"),
  file.path("..", "data", "lhs.RData"),
  file.path("data", "lhs.RData")
), winslash = "/", mustWork = FALSE))
lhs_path <- lhs_candidates[file.exists(lhs_candidates)][1]
if (is.na(lhs_path)) {
  stop(
    "data/lhs.RData not found. The prior app needs that table ",
    "(object lhs with Genus, Species, r and fmsy). ",
    "It is not in the course clone. See shiny/README.md."
  )
}
load(lhs_path)

lhs$label <- paste(lhs$Genus, lhs$Species)
lhs$fmsy_mean <- exp(lhs$fmsy)

cv2sigma <- function(cv) sqrt(log(1 + cv^2))

prior_of <- function(level, genus, species, cv, r_stock, fmsy_stock) {
  if (identical(level, "stock")) {
    r <- r_stock
    fmsy <- fmsy_stock
    used <- "typed values"
  } else if (identical(level, "species")) {
    row <- lhs[lhs$Genus == genus & lhs$Species == species, ]
    if (nrow(row) != 1) stop("Species not in table.")
    r <- row$r[1]
    fmsy <- row$fmsy_mean[1]
    used <- paste(genus, species)
  } else {
    rows <- lhs[lhs$Genus == genus, ]
    if (!nrow(rows)) stop("Genus not in table.")
    r <- mean(rows$r)
    fmsy <- exp(mean(rows$fmsy))
    used <- paste0(genus, " (", nrow(rows), " species)")
  }
  sigma <- cv2sigma(cv)
  list(
    used = used,
    r = r,
    fmsy = fmsy,
    schaefer = r / 2,
    cv = cv,
    f_lo = fmsy * exp(-1.96 * sigma),
    f_hi = fmsy * exp(1.96 * sigma)
  )
}

interval_plot <- function(p) {
  df <- data.frame(fmsy = p$fmsy, f_lo = p$f_lo, f_hi = p$f_hi, schaefer = p$schaefer)
  ggplot(df, aes(y = 1)) +
    geom_errorbar(aes(xmin = f_lo, xmax = f_hi), width = 0.15, linewidth = 0.9, orientation = "y") +
    geom_point(aes(x = fmsy), size = 3.5) +
    geom_vline(aes(xintercept = schaefer), linetype = 2) +
    scale_y_continuous(breaks = NULL) +
    labs(
      x = expression(F[MSY]),
      y = NULL,
      title = "FishLife median and the interval from the CV you set",
      subtitle = "Dashed line: Schaefer FMSY = r/2. This is a productivity benchmark, not a catch limit."
    ) +
    theme_bw(base_size = 14)
}

ui <- fluidPage(
  titlePanel("The prior — productivity benchmark"),
  sidebarLayout(
    sidebarPanel(
      radioButtons(
        "level", "Level",
        c("Species" = "species", "Genus" = "genus", "Typed stock values" = "stock"),
        selected = "species"
      ),
      selectInput("genus", "Genus", sort(unique(lhs$Genus)), selected = "Prionace"),
      conditionalPanel(
        condition = "input.level == 'species'",
        uiOutput("species_ui")
      ),
      sliderInput("cv", "CV for the FMSY interval", min = 0.05, max = 1, value = 0.2, step = 0.05),
      conditionalPanel(
        condition = "input.level == 'stock'",
        numericInput("r_stock", "r (typed)", value = 0.04, min = 0.001, max = 1, step = 0.001),
        numericInput("fmsy_stock", "FMSY (typed)", value = 0.03, min = 0.001, max = 1, step = 0.001)
      ),
      helpText(
        "Same logic as Rmd/03_bsh-prior.Rmd. Species/genus means come from data/lhs.RData. ",
        "Assessment FMSY for Indian Ocean blue shark (~0.18) is not this prior."
      )
    ),
    mainPanel(
      plotOutput("interval", height = "220px"),
      h4("Numbers"),
      tableOutput("table"),
      h4("What this supports"),
      textOutput("decision")
    )
  )
)

server <- function(input, output, session) {
  output$species_ui <- renderUI({
    spp <- sort(unique(lhs$Species[lhs$Genus == input$genus]))
    selectInput("species", "Species", spp, selected = if ("glauca" %in% spp) "glauca" else spp[1])
  })

  cur <- reactive({
    req(input$genus)
    sp <- if (identical(input$level, "species")) req(input$species) else NA_character_
    prior_of(
      level = input$level,
      genus = input$genus,
      species = sp,
      cv = input$cv,
      r_stock = input$r_stock,
      fmsy_stock = input$fmsy_stock
    )
  })

  output$interval <- renderPlot(interval_plot(cur()))

  output$table <- renderTable({
    p <- cur()
    data.frame(
      Item = c("Used", "r", "FishLife FMSY", "Schaefer r/2", "CV", "FMSY low", "FMSY high"),
      Value = c(
        p$used,
        sprintf("%.3f", p$r),
        sprintf("%.3f", p$fmsy),
        sprintf("%.3f", p$schaefer),
        sprintf("%.2f", p$cv),
        sprintf("%.3f", p$f_lo),
        sprintf("%.3f", p$f_hi)
      )
    )
  }, striped = TRUE)

  output$decision <- renderText({
    p <- cur()
    sprintf(
      paste(
        "Allowed decision: a productivity benchmark (r and FMSY prior).",
        "Not allowed: a catch limit from this screen alone.",
        "Median FMSY = %.3f; 95%% interval from your CV = [%.3f, %.3f].",
        "Schaefer FMSY = r/2 = %.3f (dashed)."
      ),
      p$fmsy, p$f_lo, p$f_hi, p$schaefer
    )
  })
}

shinyApp(ui, server)
