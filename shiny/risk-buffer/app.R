# Manager session 3. What if we know less, or accept less risk?
# The catch that gives F = FMSY is uncertain. Its uncertainty is lognormal.
# Risk is the chance that the catch taken gives F above FMSY.

library(shiny)
library(ggplot2)

cv2sigma <- function(cv) sqrt(log(1 + cv^2))
catch_for <- function(mid, cv, risk) mid * exp(qnorm(risk) * cv2sigma(cv))
risk_of <- function(catch, mid, cv) pnorm(log(catch / mid) / cv2sigma(cv))

tonnes <- function(x) paste(format(round(x), big.mark = ",", trim = TRUE), "t")

ui <- fluidPage(
  titlePanel("What if we know less, or accept less risk?"),
  sidebarLayout(
    sidebarPanel(
      numericInput("mid", "Best estimate of the catch at FMSY (t)", value = 1930, min = 1, step = 10),
      sliderInput("risk", "Chance of overfishing you accept (%)", min = 5, max = 50, value = 30, step = 5),
      sliderInput("cv_a", "Uncertainty with good data (CV, %)", min = 5, max = 100, value = 15, step = 5),
      sliderInput("cv_b", "Uncertainty with thin data (CV, %)", min = 5, max = 100, value = 50, step = 5),
      sliderInput("over", "Catch taken above the limit (%)", min = 0, max = 100, value = 0, step = 5),
      helpText("An illustration, not advice for a stock. It starts at the mako MSY of 1,930 t. The CVs are close to the spread of the printed MSY intervals: about 15% for Indian Ocean blue shark and 50% for shortfin mako.")
    ),
    mainPanel(
      h4("Answer"),
      textOutput("answer"),
      br(),
      plotOutput("bars", height = "300px"),
      plotOutput("curve", height = "340px"),
      h4("What to look for"),
      p("At 50% accepted risk the two limits are the same, so uncertainty does not change the limit and there is no precaution in the number. The harm when the limit is wrong can still be larger with thin data. Below 50%, thin data gives a lower catch for the same risk. That is risk equivalence."),
      p("The gap between the two limits is the precaution that thin data needs. It is not the value of better data, because new data can also show that the best estimate was too high. The information app works that out. The rise in risk when the limit is overshot is the case for better control.")
    )
  )
)

server <- function(input, output, session) {
  res <- reactive({
    req(input$mid > 0)
    cv <- c(input$cv_a, input$cv_b) / 100
    limit <- catch_for(input$mid, cv, input$risk / 100)
    data.frame(
      data = factor(c("Good data", "Thin data"), c("Good data", "Thin data")),
      cv = cv,
      limit = limit,
      taken = limit * (1 + input$over / 100),
      risk = 100 * risk_of(limit * (1 + input$over / 100), input$mid, cv)
    )
  })

  output$answer <- renderText({
    r <- res()
    a <- sprintf(
      "For a %d%% chance of overfishing, the limit is %s with good data and %s with thin data.",
      input$risk, tonnes(r$limit[1]), tonnes(r$limit[2])
    )
    if (input$over > 0) {
      a <- paste(a, sprintf(
        "If the catch taken is %d%% above the limit, the chance becomes %.0f%% with good data and %.0f%% with thin data.",
        input$over, r$risk[1], r$risk[2]
      ))
    }
    a
  })

  output$bars <- renderPlot({
    r <- res()
    ggplot(r, aes(data, limit, fill = data)) +
      geom_col(width = 0.55) +
      geom_point(aes(y = taken), shape = 18, size = 5, colour = "#b03a2e") +
      geom_hline(yintercept = input$mid, linetype = 2) +
      geom_text(aes(y = limit / 2, label = tonnes(limit)), colour = "white", size = 5) +
      scale_fill_manual(values = c("Good data" = "#1b4f72", "Thin data" = "#5d6d7e"), guide = "none") +
      coord_flip() +
      labs(
        title = "Limit at the same risk",
        subtitle = "Dashed: best estimate.\nRed diamond: catch taken.",
        x = NULL, y = "Catch (t)"
      ) +
      theme_bw(base_size = 14) +
      theme(plot.margin = margin(6, 18, 6, 6))
  })

  output$curve <- renderPlot({
    r <- res()
    x <- seq(0.02, 2, length.out = 200) * input$mid
    d <- rbind(
      data.frame(data = "Good data", catch = x, risk = 100 * risk_of(x, input$mid, r$cv[1])),
      data.frame(data = "Thin data", catch = x, risk = 100 * risk_of(x, input$mid, r$cv[2]))
    )
    ggplot(d, aes(catch, risk, colour = data)) +
      geom_line(linewidth = 1) +
      geom_hline(yintercept = input$risk, linetype = 2) +
      geom_point(data = r, aes(taken, risk), size = 4) +
      scale_colour_manual(values = c("Good data" = "#1b4f72", "Thin data" = "#d4762c")) +
      coord_cartesian(xlim = c(0, 2 * input$mid), ylim = c(0, 100)) +
      labs(
        title = "Chance of overfishing at each catch",
        subtitle = "Dashed: the chance you accept.\nPoints: the catch taken.",
        x = "Catch (t)", y = "Chance F is above FMSY (%)", colour = NULL
      ) +
      theme_bw(base_size = 14) +
      theme(plot.margin = margin(6, 18, 6, 6)) +
      theme(legend.position = "bottom")
  })
}

shinyApp(ui, server)
