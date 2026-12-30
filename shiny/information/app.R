# Manager session 3. Is better data worth paying for?
# Three choices: act now, pay for data and then set the limit, or spend the
# same money on control. Every limit carries the same risk.
# The catch the stock can sustain is uncertain. Its uncertainty is lognormal.

library(shiny)
library(ggplot2)

cv2sigma <- function(cv) sqrt(log(1 + cv^2))

# Removals that carry the accepted risk
at_risk <- function(mid, s, risk) mid * exp(qnorm(risk) * s)

# New data move the best estimate as well as narrowing it. The move is lognormal,
# with variance s0^2 - s1^2, so the average limit after the data is:
after_data <- function(mid, s0, s1, risk) at_risk(mid, s1, risk) * exp((s0^2 - s1^2) / 2)

tonnes <- function(x) paste(format(round(x), big.mark = ",", trim = TRUE), "t")
money <- function(x) {
  paste0(if (x < 0) "-" else "", "$", format(round(abs(x), 2), nsmall = 2, trim = TRUE), " million")
}

ui <- fluidPage(
  titlePanel("Is better data worth paying for?"),
  sidebarLayout(
    sidebarPanel(
      numericInput("mid", "Best estimate of the catch the stock can sustain (t)", value = 10000, min = 1, step = 100),
      sliderInput("risk", "Chance of overfishing you accept (%)", min = 5, max = 50, value = 30, step = 5),
      sliderInput("cv0", "Uncertainty now (CV, %)", min = 5, max = 100, value = 50, step = 5),
      sliderInput("un0", "Unreported catch now (% on top of the limit)", min = 0, max = 100, value = 20, step = 5),
      h4("What the money buys"),
      numericInput("cost", "Cost ($ million)", value = 2, min = 0, step = 0.1),
      sliderInput("cv1", "Data: uncertainty falls to (CV, %)", min = 5, max = 100, value = 25, step = 5),
      sliderInput("act", "Data: chance the limit is changed when they arrive (%)", min = 0, max = 100, value = 100, step = 10),
      sliderInput("un1", "Control: unreported catch falls to (%)", min = 0, max = 100, value = 5, step = 5),
      h4("What it is worth"),
      numericInput("value", "Value of a tonne, after fishing costs ($)", value = 500, min = 0, step = 50),
      sliderInput("years", "Years of benefit, once it is in place", min = 1, max = 20, value = 4, step = 1),
      helpText("Every number is an example. Replace them with your own.")
    ),
    mainPanel(
      h4("Answer"),
      textOutput("answer"),
      br(),
      plotOutput("net", height = "300px"),
      plotOutput("limits", height = "340px"),
      h4("What to look for"),
      p("Data have value when they change the decision. Set the chance that the limit is changed to 0% and they are worth nothing, however good they are."),
      p("New data can lower the limit as well as raise it. A lower limit is not a failure: it is the overfishing that acting now would have allowed."),
      p("Data and control compete for the same money. Data pay more when uncertainty is large. Control pays more when much of the catch is unreported."),
      h4("What this assumes"),
      p("The accepted risk is the same before and after, so the gain is extra reported catch and not extra risk. Unreported catch is known and allowed for in the limit. Control moves catch from unreported to reported and does not add removals. Later years count as much as early ones. Jobs, other species and the cost of a damaged stock are left out.")
    )
  )
)

server <- function(input, output, session) {
  res <- reactive({
    req(input$mid > 0, input$cost >= 0, input$value >= 0)
    risk <- input$risk / 100
    s0 <- cv2sigma(input$cv0 / 100)
    s1 <- min(s0, cv2sigma(input$cv1 / 100))
    u0 <- 1 + input$un0 / 100
    u1 <- min(u0, 1 + input$un1 / 100)
    act <- input$act / 100

    now <- at_risk(input$mid, s0, risk)
    blend <- function(s) act * after_data(input$mid, s0, s, risk) + (1 - act) * now
    limit <- c(now / u0, blend(s1) / u0, now / u1, blend(s1) / u1)
    worth <- input$value * input$years / 1e6
    gain <- worth * (limit - limit[1])
    list(
      choice = c("Act now", "Buy data", "Buy control", "Buy both"),
      limit = limit, gain = gain, net = gain - input$cost * c(0, 1, 1, 2),
      perfect = worth * (blend(0) / u0 - limit[1]),
      s0 = s0, s1 = s1, u0 = u0, now = now, risk = risk, act = act
    )
  })

  # The chance that the limit after the data is below today's limit
  chance_down <- function(r) {
    s <- sqrt(r$s0^2 - r$s1^2)
    if (s < 1e-9) 0 else pnorm(qnorm(r$risk) * (r$s0 - r$s1) / s)
  }

  output$answer <- renderText({
    r <- res()
    best <- which.max(r$net)
    data <- if (r$s1 >= r$s0) {
      "The data do not reduce the uncertainty, so they are worth nothing."
    } else if (r$act == 0) {
      "The limit would not be changed, so the data are worth nothing."
    } else {
      sprintf("The data raise the average limit by %s a year and are worth up to %s. They would point to a lower limit with a chance of %.0f%%. Even perfect data would be worth no more than %s.",
              tonnes(r$limit[2] - r$limit[1]), money(r$gain[2]), 100 * chance_down(r), money(r$perfect))
    }
    paste(
      sprintf("Acting now, the limit is %s.", tonnes(r$limit[1])),
      data,
      sprintf("Control is worth up to %s.", money(r$gain[3])),
      if (best == 1) sprintf("At a cost of %s, neither pays for itself.", money(input$cost))
      else sprintf("At a cost of %s each, the best choice is to %s, with a net benefit of %s.",
                   money(input$cost), tolower(r$choice[best]), money(r$net[best]))
    )
  })

  output$net <- renderPlot({
    r <- res()
    d <- data.frame(choice = factor(r$choice, rev(r$choice)), net = r$net)
    ggplot(d, aes(choice, net, fill = net >= 0)) +
      geom_col(width = 0.6) +
      geom_hline(yintercept = 0) +
      geom_label(aes(label = vapply(net, money, "")), fill = "white", size = 4.5) +
      scale_fill_manual(values = c("TRUE" = "#1b4f72", "FALSE" = "#b03a2e"), guide = "none") +
      scale_y_continuous(expand = expansion(mult = 0.18)) +
      coord_flip() +
      labs(title = "Net benefit compared with acting now",
           subtitle = "The value of the extra catch, less the cost",
           x = NULL, y = "$ million") +
      theme_bw(base_size = 14)
  })

  output$limits <- renderPlot({
    r <- res()
    s <- sqrt(r$s0^2 - r$s1^2)
    top <- 3 * r$limit[1]
    p <- ggplot() +
      scale_x_continuous(labels = function(v) format(v, big.mark = ",", trim = TRUE)) +
      labs(title = "What limit would the data lead to?", x = "Catch limit after the data (t)", y = NULL) +
      theme_bw(base_size = 14) +
      theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), legend.position = "bottom")
    if (s > 1e-9) {
      x <- seq(top / 400, top, length.out = 400)
      d <- data.frame(x, y = dlnorm(x, log(at_risk(input$mid, r$s1, r$risk) / r$u0), s))
      d$side <- ifelse(d$x < r$limit[1], "Lower than today", "Higher than today")
      p <- p +
        geom_area(data = d, aes(x, y, fill = side), alpha = 0.8) +
        scale_fill_manual(values = c("Lower than today" = "#d4762c", "Higher than today" = "#1b4f72"), name = NULL)
    }
    p + geom_vline(xintercept = r$limit[1], linetype = 2, linewidth = 0.8) +
      labs(subtitle = if (s > 1e-9) "Dashed: the limit if you act now" else "The data do not change the uncertainty, so the limit stays where it is (dashed)")
  })
}

shinyApp(ui, server)
