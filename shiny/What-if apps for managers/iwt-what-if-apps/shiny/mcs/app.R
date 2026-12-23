# Manager session 4. What if we cannot see it?
# Tab 1: does a catch cap hold once discards and unreported catch are counted?
# Tab 2: what does a retention ban save, and would observers see a breach?
# Mako probabilities: IOTC-2025-SC28-ES20, Table 3 (mako-kobe2.csv).

library(shiny)
library(ggplot2)

k2 <- read.csv("mako-kobe2.csv", stringsAsFactors = FALSE)
k2 <- k2[k2$year == 2032, ]
cap <- 1217.2

tonnes <- function(x) paste(format(round(x), big.mark = ",", trim = TRUE), "t")
share_dead <- function(haul, prm) haul + (1 - haul) * prm

ui <- fluidPage(
  titlePanel("What if we cannot see it?"),
  tabsetPanel(
    tabPanel(
      "Catch cap",
      br(),
      sidebarLayout(
        sidebarPanel(
          sliderInput("landed", "Reported landings (t)", min = 0, max = 3000, value = 930, step = 10),
          sliderInput("unrep", "Unreported landings (% of reported)", min = 0, max = 100, value = 0, step = 5),
          sliderInput("disc", "Discarded or released (t)", min = 0, max = 3000, value = 500, step = 10),
          sliderInput("haul_c", "Dead when hauled (%)", min = 0, max = 100, value = 30, step = 5),
          sliderInput("prm_c", "Die after live release (%)", min = 0, max = 100, value = 20, step = 5),
          helpText("Landings start at 930 t, the mean annual mako catch for 2020-2024. The other starting values are examples. Replace them with your own.")
        ),
        mainPanel(
          h4("Answer"),
          textOutput("cap_answer"),
          br(),
          plotOutput("cap_plot", height = "300px"),
          h4("Where the numbers come from"),
          p("The cap is the IOTC advice for shortfin mako: 1,217.2 t for all removals, including dead discards and post-release mortality. The chances are read from the published table for 2032, with a straight line between printed catches (IOTC-2025-SC28-ES20, Table 3)."),
          p("The 1,217.2 t is advice, not a limit in force. Since 1 January 2026, IOTC Resolution 25/09 requires live makos to be released. A mako may be kept only if it was dead when hauled and an observer or working camera system verified it.")
        )
      )
    ),
    tabPanel(
      "Retention ban",
      br(),
      sidebarLayout(
        sidebarPanel(
          sliderInput("kept", "Kept despite the ban (%)", min = 0, max = 100, value = 20, step = 5),
          sliderInput("haul_b", "Dead when hauled (%)", min = 0, max = 100, value = 50, step = 5),
          sliderInput("prm_b", "Die after live release (%)", min = 0, max = 100, value = 20, step = 5),
          sliderInput("cover", "Trips observed, by people or cameras (%)", min = 0, max = 100, value = 5, step = 1),
          sliderInput("trips", "Trips that keep a banned shark", min = 1, max = 100, value = 10, step = 1),
          helpText("Dead when hauled starts at 50%, the figure the course gives for oceanic whitetip on longline. The other starting values are examples.")
        ),
        mainPanel(
          h4("Answer"),
          textOutput("ban_answer"),
          br(),
          plotOutput("ban_plot", height = "280px"),
          plotOutput("obs_plot", height = "280px"),
          h4("What this assumes"),
          p("Without the ban every shark is kept. Kept sharks are a random share of the catch. Observed trips are chosen at random, crews behave the same when watched, and an observer always records a kept shark. If crews change behaviour when watched, the chance of detection is lower than shown.")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  removals <- reactive({
    c(
      "Reported landings" = input$landed,
      "Unreported landings" = input$landed * input$unrep / 100,
      "Dead when hauled" = input$disc * input$haul_c / 100,
      "Die after release" = input$disc * (1 - input$haul_c / 100) * input$prm_c / 100
    )
  })

  output$cap_answer <- renderText({
    r <- removals()
    tot <- sum(r)
    a <- sprintf("Reported landings are %s. All removals are %s, which is %s the cap of %s.",
      tonnes(r[[1]]), tonnes(tot), if (tot <= cap) "within" else "above", tonnes(cap))
    if (r[[1]] <= cap && tot > cap) a <- paste(a, "The landings record alone would show compliance.")
    if (tot > max(k2$catch)) {
      paste(a, "This is beyond the published table, so no probability is given.")
    } else {
      paste(a, sprintf(
        "At that level every year, the chance in 2032 is %.0f%% that biomass is at least BMSY and %.0f%% that F is at most FMSY.",
        approx(k2$catch, k2$p_b, tot)$y, approx(k2$catch, k2$p_f, tot)$y
      ))
    }
  })

  output$cap_plot <- renderPlot({
    r <- removals()
    d <- data.frame(part = factor(names(r), levels = rev(names(r))), t = as.numeric(r))
    ggplot(d, aes("All removals", t, fill = part)) +
      geom_col(width = 0.5) +
      geom_hline(yintercept = cap, linetype = 2, linewidth = 0.8) +
      coord_flip(ylim = c(0, max(cap, sum(r)) * 1.1)) +
      scale_fill_manual(
        values = c("Reported landings" = "#1b4f72", "Unreported landings" = "#b03a2e", "Dead when hauled" = "#d4762c", "Die after release" = "#fdae61"),
        breaks = names(r)
      ) +
      guides(fill = guide_legend(nrow = 2)) +
      labs(title = "What counts against the cap", subtitle = "Dashed: 1,217 t", x = NULL, y = "Tonnes", fill = NULL) +
      theme_bw(base_size = 14) +
      theme(legend.position = "bottom", axis.text.y = element_blank(), axis.ticks.y = element_blank())
  })

  ban <- reactive({
    kept <- 1000 * input$kept / 100
    rel <- 1000 - kept
    dead <- rel * share_dead(input$haul_b / 100, input$prm_b / 100)
    list(kept = kept, dead = dead, alive = rel - dead, see = 1 - (1 - input$cover / 100)^input$trips)
  })

  output$ban_answer <- renderText({
    b <- ban()
    full <- 1000 * (1 - share_dead(input$haul_b / 100, input$prm_b / 100))
    paste(
      sprintf("Of 1,000 sharks caught, %.0f survive under the ban and %.0f die.", b$alive, b$kept + b$dead),
      sprintf("Even if every crew obeyed, %.0f would survive.", full),
      sprintf("With %d%% of trips observed and %d trips breaking the ban, the chance of seeing at least one breach is %.0f%%.", input$cover, input$trips, 100 * b$see)
    )
  })

  output$ban_plot <- renderPlot({
    b <- ban()
    lev <- c("Kept", "Released, dies", "Released, lives")
    d <- data.frame(part = factor(lev, levels = rev(lev)), n = c(b$kept, b$dead, b$alive))
    ggplot(d, aes("Sharks", n, fill = part)) +
      geom_col(width = 0.5) +
      geom_text(data = d[d$n >= 60, ], aes(label = round(n)), position = position_stack(vjust = 0.5), size = 5) +
      coord_flip() +
      scale_fill_manual(values = c("Kept" = "#e7857b", "Released, dies" = "#fdae61", "Released, lives" = "#7fc97f"), breaks = lev) +
      labs(title = "What happens to 1,000 sharks caught", x = NULL, y = "Sharks", fill = NULL) +
      theme_bw(base_size = 14) +
      theme(legend.position = "bottom", axis.text.y = element_blank(), axis.ticks.y = element_blank())
  })

  output$obs_plot <- renderPlot({
    d <- data.frame(cover = 0:100)
    d$see <- 100 * (1 - (1 - d$cover / 100)^input$trips)
    ggplot(d, aes(cover, see)) +
      geom_line(linewidth = 1, colour = "#1b4f72") +
      annotate("point", x = input$cover, y = 100 * ban()$see, size = 4, colour = "#b03a2e") +
      scale_y_continuous(limits = c(0, 100)) +
      labs(title = "Would we see a breach?", x = "Trips observed (%)", y = "Chance of seeing at least one (%)") +
      theme_bw(base_size = 14)
  })
}

shinyApp(ui, server)
