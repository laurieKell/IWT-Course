# Manager session 3. What if the assessment is wrong?
# One catch is tried on three versions of the stock: worse than assessed, as
# assessed, and better than assessed. A robust catch is acceptable in all three.
# Schaefer model, biomass relative to BMSY, with good and bad years.

library(shiny)
library(ggplot2)

stocks <- data.frame(
  stock = c("Example stock", "Indian Ocean shortfin mako", "North Atlantic blue shark"),
  msy = c(10000, 1930, 32689),
  r = c(0.30, 0.06, 0.30),
  b = c(1.00, 0.96, 1.00),
  note = c(
    "Made-up numbers.",
    "MSY 1,930 t, FMSY 0.03 and B/BMSY 0.96 are from the IOTC summary. A slow stock: the harm takes decades to show.",
    "MSY 32,689 t and B/BMSY 1.00 are from ICCAT 2023. The summary has no FMSY, so r of 0.30 is a starting value."
  )
)

worlds <- c("Worse than assessed", "As assessed", "Better than assessed")
cols <- setNames(c("#b03a2e", "#1b4f72", "#4d9221"), worlds)
nsim <- 400
bad_years <- 0.10

# The same random draws are used every time, so only the choices change the answer.
set.seed(1)
z_start <- rnorm(nsim)
z_year <- matrix(rnorm(nsim * 40), nsim)

# Biomass relative to BMSY. Catch is relative to the assessed MSY.
# prod is the true MSY over the assessed MSY.
project <- function(catch, prod, r, b, cv, years) {
  s <- sqrt(log(1 + cv^2))
  x <- pmin(b * exp(s * z_start - s^2 / 2), 2)
  B <- C <- matrix(NA_real_, nsim, years)
  for (y in seq_len(years)) {
    C[, y] <- pmin(catch * r / 2, 0.8 * x)
    x <- x + prod * r * x * (1 - x / 2) - C[, y]
    x <- pmax(x, 0.01) * exp(bad_years * z_year[, y] - bad_years^2 / 2)
    B[, y] <- x
  }
  list(B = B, C = C / (r / 2))
}

settings <- function(wrong, size) {
  k <- c(1 - size, 1, 1 + size)
  data.frame(world = factor(worlds, worlds),
             prod = if (wrong == "stock") 1 else k,
             start = if (wrong == "prod") 1 else k)
}

tonnes <- function(x) paste(format(round(x), big.mark = ",", trim = TRUE), "t")
rounded <- function(x) tonnes(signif(x, 2))
pct <- function(x) sprintf("%.0f%%", 100 * x)

ui <- fluidPage(
  titlePanel("What if the assessment is wrong?"),
  sidebarLayout(
    sidebarPanel(
      selectInput("stock", "Stock", stocks$stock),
      sliderInput("catch", "Catch every year (t)", min = 0, max = 15000, value = 8000, step = 100),
      sliderInput("accept", "Chance of falling below the limit you accept (%)", min = 5, max = 50, value = 10, step = 5),
      h4("What if"),
      radioButtons("wrong", "What might be wrong?", c(
        "How productive the stock is" = "prod",
        "How much stock there is now" = "stock",
        "Both" = "both"
      )),
      sliderInput("size", "How wrong? (%)", min = 0, max = 60, value = 40, step = 5),
      sliderInput("years", "Years ahead", min = 5, max = 40, value = 20, step = 5),
      sliderInput("limit", "Limit (B / BMSY)", min = 0.2, max = 1, value = 0.4, step = 0.1),
      sliderInput("cv", "Uncertainty in the stock now (CV, %)", min = 5, max = 60, value = 20, step = 5),
      helpText("IOTC Resolution 15/10 sets an interim limit of 0.4 BMSY for albacore, yellowfin, skipjack and swordfish. No limit is adopted for sharks.")
    ),
    mainPanel(
      h4("Answer"),
      textOutput("answer"),
      br(),
      tableOutput("table"),
      plotOutput("risk", height = "360px"),
      plotOutput("tracks", height = "320px"),
      h4("What to look for"),
      p("A robust catch keeps the risk acceptable even if the assessment is wrong. It is not the best catch if the assessment is right: the difference is what robustness costs."),
      p("Chance is only half of risk. Read the table across: how likely, how low, and for how long."),
      h4("What this assumes"),
      textOutput("note"),
      p("The model is simple: the same catch every year, whatever happens. A rule that cuts the catch when an index falls would do better. The three versions are choices to discuss, and the app does not say how likely each one is.")
    )
  )
)

server <- function(input, output, session) {
  row <- reactive(as.list(stocks[stocks$stock == input$stock, ]))

  observeEvent(input$stock, {
    m <- row()$msy
    by <- if (m > 5000) 100 else 10
    updateSliderInput(session, "catch", max = by * round(1.5 * m / by), value = by * round(0.8 * m / by), step = by)
    updateSliderInput(session, "years", value = if (row()$r < 0.1) 40 else 20)
  }, ignoreInit = TRUE)

  run <- function(catch, w) {
    s <- row()
    project(catch / s$msy, w$prod, s$r, s$b * w$start, input$cv / 100, input$years)
  }
  each <- function(f) {
    w <- settings(input$wrong, input$size / 100)
    do.call(rbind, lapply(seq_len(3), function(i) cbind(world = w$world[i], f(w[i, ]))))
  }

  now <- reactive({
    req(input$catch <= 1.5 * row()$msy + 100)
    each(function(w) {
      p <- run(input$catch, w)
      below <- p$B < input$limit
      hit <- rowSums(below) > 0
      data.frame(
        chance = mean(hit),
        low = if (any(hit)) mean(apply(p$B[hit, , drop = FALSE], 1, min)) else NA,
        long = if (any(hit)) mean(rowSums(below)[hit]) else NA,
        catch = mean(p$C) * row()$msy
      )
    })
  })

  curve <- reactive({
    grid <- seq(0, 1.5, 0.025) * row()$msy
    each(function(w) data.frame(
      catch = grid,
      chance = vapply(grid, function(x) mean(rowSums(run(x, w)$B < input$limit) > 0), 0)
    ))
  })

  # Largest catch on the grid, starting from zero, that keeps the risk acceptable
  largest <- function(d) {
    ok <- tapply(d$chance, d$catch, max) <= input$accept / 100
    if (!ok[1]) return(NA)
    max(as.numeric(names(ok))[cumsum(!ok) == 0])
  }

  output$answer <- renderText({
    d <- now()
    meets <- d$chance <= input$accept / 100
    verdict <- if (all(meets)) {
      "That is within the risk you accept in all three, so it is robust to this error."
    } else if (meets[2]) {
      "That is within the risk you accept only if the assessment is right, or the stock is better than assessed. It is not robust to this error."
    } else {
      "That is more risk than you accept even if the assessment is right."
    }
    best <- largest(curve()[curve()$world == worlds[2], ])
    safe <- largest(curve())
    tail <- if (is.na(safe)) {
      "No catch, not even zero, keeps the risk acceptable in all three."
    } else {
      sprintf("The largest catch within the risk you accept in all three is about %s. If the assessment is right, it is about %s.", rounded(safe), rounded(best))
    }
    paste(
      sprintf("At %s a year, the chance of falling below the limit within %d years is %s if the stock is worse than assessed, %s if the assessment is right, and %s if it is better.",
              tonnes(input$catch), input$years, pct(d$chance[1]), pct(d$chance[2]), pct(d$chance[3])),
      verdict, tail
    )
  })

  output$table <- renderTable({
    d <- now()
    none <- function(x, f) ifelse(is.na(x), "-", sprintf(f, x))
    data.frame(
      `If the stock is` = as.character(d$world),
      `How likely? Chance of passing the limit` = pct(d$chance),
      `How low? Lowest B / BMSY if it does` = none(d$low, "%.2f"),
      `How long? Years below the limit if it does` = none(d$long, "%.0f"),
      `Average catch` = tonnes(d$catch),
      check.names = FALSE
    )
  }, striped = TRUE)

  output$risk <- renderPlot({
    ggplot(curve(), aes(catch, 100 * chance, colour = world)) +
      geom_line(linewidth = 1) +
      geom_hline(yintercept = input$accept, linetype = 2) +
      geom_vline(xintercept = input$catch, colour = "grey40") +
      geom_point(data = transform(now(), catch = input$catch), size = 4) +
      scale_colour_manual(values = cols) +
      scale_x_continuous(labels = function(v) format(v, big.mark = ",", trim = TRUE)) +
      coord_cartesian(ylim = c(0, 100)) +
      labs(title = "Chance of falling below the limit",
           subtitle = "Dashed: the chance you accept.\nVertical line: your catch.",
           x = "Catch every year (t)", y = "Chance (%)", colour = NULL) +
      theme_bw(base_size = 14) +
      theme(legend.position = "bottom", plot.margin = margin(6, 18, 6, 6))
  })

  output$tracks <- renderPlot({
    d <- each(function(w) {
      q <- apply(run(input$catch, w)$B, 2, quantile, c(0.1, 0.5, 0.9))
      data.frame(year = seq_len(ncol(q)), lo = q[1, ], mid = q[2, ], hi = q[3, ])
    })
    ggplot(d, aes(year, mid, colour = world, fill = world)) +
      geom_ribbon(aes(ymin = lo, ymax = hi), alpha = 0.2, colour = NA) +
      geom_line(linewidth = 1) +
      geom_hline(yintercept = 1, linewidth = 0.3) +
      geom_hline(yintercept = input$limit, linetype = 2) +
      facet_wrap(~world) +
      scale_colour_manual(values = cols, guide = "none") +
      scale_fill_manual(values = cols, guide = "none") +
      coord_cartesian(ylim = c(0, 2)) +
      labs(title = "The stock at your catch",
           subtitle = "Line: the middle outcome. Band: 8 in 10 outcomes. Dashed: the limit.",
           x = "Years ahead", y = "B / BMSY") +
      theme_bw(base_size = 14)
  })

  output$note <- renderText(row()$note)
}

shinyApp(ui, server)
