# Manager session 3. What if a measure lowers susceptibility?
# P, S and V follow Patrick et al. (2009), as in the ERA/PSA slides.
# The scores are entered by the group. They are not taken from the 2018 IOTC ERA.

library(shiny)
library(ggplot2)

vuln <- function(P, S) sqrt((P - 3)^2 + (S - 1)^2)

s_labels <- c(
  overlap = "Overlap of fishery and stock",
  select = "Chance the gear catches it",
  release = "Death after capture and release"
)

score_input <- function(id, label, value) {
  sliderInput(id, label, min = 1, max = 3, value = value, step = 0.5)
}

ui <- fluidPage(
  titlePanel("What if a measure lowers susceptibility?"),
  sidebarLayout(
    sidebarPanel(
      textInput("name", "Stock", "Our stock"),
      sliderInput("P", "Productivity P (1 low, 3 high)", min = 1, max = 3, value = 1.5, step = 0.1),
      h4("Susceptibility now"),
      helpText("1 is low, 3 is high."),
      score_input("overlap0", s_labels[["overlap"]], 3),
      score_input("select0", s_labels[["select"]], 2.5),
      score_input("release0", s_labels[["release"]], 3),
      h4("Susceptibility with the measure"),
      selectInput("measure", "Measure", c(
        "Set the scores myself" = "own",
        "Closed area or season (overlap down 1)" = "overlap",
        "Gear change (gear catch down 1)" = "select",
        "Handling and release rule (death down 1)" = "release"
      ), selected = "release"),
      score_input("overlap1", s_labels[["overlap"]], 3),
      score_input("select1", s_labels[["select"]], 2.5),
      score_input("release1", s_labels[["release"]], 2)
    ),
    mainPanel(
      h4("Answer"),
      textOutput("answer"),
      br(),
      plotOutput("ps", height = "460px"),
      h4("What to look for"),
      p("A measure moves the point down. It cannot move it sideways, because productivity is biology."),
      p("The three susceptibility scores have equal weight. The starting scores and the size of each step are examples for discussion. A full analysis scores more attributes."),
      p("This is a rank. It is not a Kobe quadrant or a catch limit. In the 2018 IOTC assessment, blue shark was the most productive shark, and still ranked tenth for longline because its susceptibility was the second highest. Shortfin mako ranked first (IOTC-2025-SC28-ES17 and ES20).")
    )
  )
)

server <- function(input, output, session) {
  observeEvent(list(input$measure, input$overlap0, input$select0, input$release0), {
    if (identical(input$measure, "own")) return()
    for (k in names(s_labels)) {
      now <- input[[paste0(k, "0")]]
      updateSliderInput(session, paste0(k, "1"), value = if (k == input$measure) max(1, now - 1) else now)
    }
  }, ignoreInit = TRUE)

  res <- reactive({
    S0 <- mean(c(input$overlap0, input$select0, input$release0))
    S1 <- mean(c(input$overlap1, input$select1, input$release1))
    list(P = input$P, S0 = S0, S1 = S1, V0 = vuln(input$P, S0), V1 = vuln(input$P, S1), floor = 3 - input$P)
  })

  output$answer <- renderText({
    r <- res()
    move <- if (r$V1 < r$V0 - 1e-9) "falls" else if (r$V1 > r$V0 + 1e-9) "rises" else "stays"
    paste(
      if (move == "stays") {
        sprintf("Vulnerability stays at %.2f.", r$V0)
      } else {
        sprintf("Vulnerability %s from %.2f to %.2f.", move, r$V0, r$V1)
      },
      sprintf("With P at %.1f, no fishery measure can take it below %.2f.", r$P, r$floor)
    )
  })

  output$ps <- renderPlot({
    r <- res()
    bg <- expand.grid(P = seq(1, 3, length.out = 120), S = seq(1, 3, length.out = 120))
    bg$V <- vuln(bg$P, bg$S)
    pts <- data.frame(P = r$P, S = c(r$S0, r$S1), when = c("Now", "With the measure"))
    p <- ggplot(bg, aes(P, S)) +
      geom_raster(aes(fill = V)) +
      geom_contour(aes(z = V), colour = "white", breaks = seq(0.5, 2.5, 0.5), linewidth = 0.4) +
      scale_fill_gradientn(colours = c("#4daf4a", "#fee08b", "#e41a1c"), limits = c(0, sqrt(8)), name = "Vulnerability") +
      coord_cartesian(xlim = c(1, 3), ylim = c(1, 3), expand = FALSE, clip = "off")
    if (abs(r$S1 - r$S0) > 0.01) {
      p <- p + annotate("segment", x = r$P, xend = r$P, y = r$S0, yend = r$S1, linewidth = 1, arrow = arrow(length = unit(0.3, "cm")))
    }
    p +
      geom_point(data = pts, aes(shape = when), size = 5, fill = "white", stroke = 1.3) +
      scale_shape_manual(values = c("Now" = 21, "With the measure" = 16), name = NULL) +
      labs(title = input$name, x = "Productivity P: low to high", y = "Susceptibility S: low to high") +
      theme_bw(base_size = 14) +
      theme(legend.position = "bottom", legend.box = "vertical", plot.margin = margin(6, 16, 6, 6))
  })
}

shinyApp(ui, server)
