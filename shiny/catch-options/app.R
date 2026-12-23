# Manager sessions 1 and 3. What if we catch this much?
# Probabilities are the published Kobe II strategy matrices in kobe2.csv.
# A new stock is a block of rows in kobe2.csv. The code stays closed.

library(shiny)
library(ggplot2)

k2 <- read.csv("kobe2.csv", stringsAsFactors = FALSE)

goals <- c(
  "Green quadrant: B at least BMSY and F at most FMSY" = "green",
  "Not overfished: B at least BMSY" = "b",
  "No overfishing: F at most FMSY" = "f"
)

notes <- c(
  "Indian Ocean shortfin mako (IOTC 2024)" = "Source: IOTC-2025-SC28-ES20, Table 3. JABBA ensemble of nine models. The advised 1,217.2 t covers retention, dead discards and post-release mortality.",
  "Indian Ocean blue shark (IOTC 2025)" = "Source: IOTC-2025-SC28-ES17, Table 3. SS3 base case. 100% is 25,877 t, the estimated catch for 2021-2023, not the nominal 9,500 t. The advice is still no increase in fishing pressure.",
  "North Atlantic blue shark (ICCAT 2023)" = "Source: ICCAT 2023 combined SS3 and JABBA matrix (figs/iccat-k2sm-bsh-natl.png). The current TAC is 30,000 t."
)

# P(green) is printed by ICCAT. IOTC prints the B and F rows only, so the
# joint probability is known only to lie between two bounds.
add_goal <- function(d, goal) {
  if (goal == "b") {
    d$lo <- d$hi <- d$p_b
  } else if (goal == "f") {
    d$lo <- d$hi <- d$p_f
  } else {
    printed <- !is.na(d$p_green)
    d$lo <- ifelse(printed, d$p_green, pmax(0, d$p_f + d$p_b - 100))
    d$hi <- ifelse(printed, d$p_green, pmin(d$p_f, d$p_b))
  }
  d
}

# Straight line between the printed catches. No reading beyond the table.
at_catch <- function(d, x) {
  do.call(rbind, lapply(split(d, d$year), function(z) {
    data.frame(
      year = z$year[1],
      lo = approx(z$catch, z$lo, x)$y,
      hi = approx(z$catch, z$hi, x)$y
    )
  }))
}

largest <- function(d, yr, need, bound) {
  z <- d[d$year == yr & d[[bound]] >= need, ]
  if (nrow(z)) max(z$catch) else NA
}

tonnes <- function(x) paste(format(round(x), big.mark = ",", trim = TRUE), "t")
pct <- function(lo, hi) {
  if (hi - lo < 0.05) sprintf("%.0f%%", lo) else sprintf("between %.0f%% and %.0f%%", lo, hi)
}

curve_plot <- function(d, yr, x, need) {
  z <- d[d$year == yr, ]
  z <- z[order(z$catch), ]
  now <- at_catch(z, x)
  ggplot(z, aes(catch)) +
    geom_ribbon(aes(ymin = lo, ymax = hi), fill = "#1b4f72", alpha = 0.2) +
    geom_line(aes(y = lo), colour = "#1b4f72", linewidth = 0.8) +
    geom_line(aes(y = hi), colour = "#1b4f72", linewidth = 0.8) +
    geom_point(aes(y = lo), colour = "#1b4f72") +
    geom_point(aes(y = hi), colour = "#1b4f72") +
    geom_hline(yintercept = need, linetype = 2) +
    geom_vline(xintercept = x, colour = "#b03a2e", linewidth = 0.8) +
    annotate("segment", x = x, xend = x, y = now$lo, yend = now$hi, colour = "#b03a2e", linewidth = 2.5) +
    annotate("point", x = x, y = c(now$lo, now$hi), colour = "#b03a2e", size = 3.5) +
    scale_y_continuous(limits = c(0, 100)) +
    scale_x_continuous(labels = function(v) format(v, big.mark = ",", trim = TRUE)) +
    labs(
      title = paste("Chance of meeting the goal in", yr),
      subtitle = "Red: your catch.\nDashed: the chance you ask for.",
      x = "Constant catch, all removals (t)", y = "Probability (%)"
    ) +
    theme_bw(base_size = 14)
}

matrix_plot <- function(d, yr, need) {
  d$ok <- ifelse(d$lo >= need, "Yes", ifelse(d$hi < need, "No", "Cannot tell"))
  d$lab <- ifelse(d$hi - d$lo < 0.05, sprintf("%.0f", d$lo), sprintf("%.0f-%.0f", d$lo, d$hi))
  d$row <- factor(d$catch, levels = sort(unique(d$catch)), labels = tonnes_axis(sort(unique(d$catch))))
  ggplot(d, aes(factor(year), row, fill = ok)) +
    geom_tile(colour = "white") +
    geom_tile(data = d[d$year == yr, ], fill = NA, colour = "black", linewidth = 0.7) +
    geom_text(aes(label = lab), size = 4) +
    scale_fill_manual(values = c("Yes" = "#4daf4a", "No" = "#f4a582", "Cannot tell" = "#d9d9d9")) +
    labs(
      title = "The whole table", x = NULL, y = "Catch (t)", fill = NULL,
      subtitle = "Does it meet the chance you ask for?\nOutlined: the year you chose"
    ) +
    theme_minimal(base_size = 14) +
    theme(panel.grid = element_blank(), legend.position = "bottom")
}
tonnes_axis <- function(x) format(round(x), big.mark = ",", trim = TRUE)

stocks <- unique(k2$stock)
first <- k2[k2$stock == stocks[1], ]

ui <- fluidPage(
  titlePanel("What if we catch this much?"),
  sidebarLayout(
    sidebarPanel(
      selectInput("stock", "Stock", stocks),
      sliderInput("catch", "Catch every year (t)", min = 0, max = floor(max(first$catch)), value = 1217, step = 1),
      selectInput("goal", "Goal", goals),
      sliderInput("need", "Chance you ask for (%)", min = 50, max = 95, value = 50, step = 5),
      selectInput("year", "By year", sort(unique(first$year)), selected = 2032),
      helpText("Between two printed catches the app draws a straight line. It does not go beyond the table.")
    ),
    mainPanel(
      h4("Answer"),
      textOutput("answer"),
      br(),
      plotOutput("curve", height = "340px"),
      plotOutput("matrix", height = "420px"),
      h4("Where the numbers come from"),
      textOutput("note")
    )
  )
)

server <- function(input, output, session) {
  rows <- reactive(k2[k2$stock == input$stock, ])

  observeEvent(input$stock, {
    d <- rows()
    yrs <- sort(unique(d$year))
    top <- max(d$catch)
    start <- if (grepl("mako", input$stock)) 1217 else if (grepl("North Atlantic", input$stock)) 30000 else 25877
    updateSelectInput(session, "year", choices = yrs, selected = if (2032 %in% yrs) 2032 else max(yrs))
    updateSliderInput(session, "catch", min = ceiling(min(d$catch)), max = floor(top), value = start, step = if (top > 10000) 100 else 1)
  }, ignoreInit = TRUE)

  # The sliders lag one step behind a change of stock
  ready <- reactive({
    d <- add_goal(rows(), input$goal)
    req(input$year %in% d$year, input$catch >= min(d$catch), input$catch <= max(d$catch))
    d
  })

  output$answer <- renderText({
    d <- ready()
    yr <- as.integer(input$year)
    now <- at_catch(d[d$year == yr, ], input$catch)
    big <- largest(d, yr, input$need, "lo")
    may <- largest(d, yr, input$need, "hi")
    verdict <- if (now$lo >= input$need) {
      "That meets the chance you ask for."
    } else if (now$hi < input$need) {
      "That falls short of the chance you ask for."
    } else {
      "The printed table cannot say whether that meets the chance you ask for. Ask the Scientific Committee for the joint probability."
    }
    best <- if (is.na(may)) {
      sprintf("No catch in the table gives %d%% by %d.", input$need, yr)
    } else if (is.na(big)) {
      sprintf("No catch in the table is certain to give %d%% by %d. The largest that might is %s.", input$need, yr, tonnes(may))
    } else if (may > big) {
      sprintf("The largest catch in the table that is certain to give at least %d%% by %d is %s. The largest that might is %s.", input$need, yr, tonnes(big), tonnes(may))
    } else {
      paste0(
        sprintf("The largest catch in the table that gives at least %d%% by %d is %s", input$need, yr, tonnes(big)),
        if (big == max(d$catch)) ", where the table stops." else "."
      )
    }
    paste(sprintf("At %s a year, the chance of meeting the goal in %d is %s.", tonnes(input$catch), yr, pct(now$lo, now$hi)), verdict, best)
  })

  output$curve <- renderPlot(curve_plot(ready(), as.integer(input$year), input$catch, input$need))
  output$matrix <- renderPlot(matrix_plot(ready(), as.integer(input$year), input$need))
  output$note <- renderText({
    extra <- if (input$goal == "green" && all(is.na(rows()$p_green))) {
      "This table prints the B row and the F row separately, not the chance of both together. The green answer is therefore a range: the two rows allow anything inside it."
    } else ""
    paste(notes[[input$stock]], extra)
  })
}

shinyApp(ui, server)
