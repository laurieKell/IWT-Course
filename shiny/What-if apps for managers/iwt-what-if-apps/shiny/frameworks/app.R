# Manager session 2. What if one framework changes its answer?
# Published lines come from the CITES/IUCN and stock-measure slides, and
# data/indonesia/elasmo.csv. Retention rules are IOTC Resolutions 25/08 and
# 25/09, in force from 1 January 2026. A new stock is a row in stocks.csv.

library(shiny)

stocks <- read.csv("stocks.csv", stringsAsFactors = FALSE)
stocks <- stocks[order(stocks$ord), ]

actions <- c(
  "Raise the catch" = "raise",
  "Land the catch" = "land",
  "Export it for sale" = "export",
  "Bring high-seas catch into port" = "sea"
)

rules <- c("No retention rule" = "no", "Keep only if dead when hauled, and verified" = "dead", "Never keep" = "yes")

cell_of <- function(b, f) {
  if (b >= 1 && f <= 1) "green"
  else if (b >= 1 && f > 1) "orange"
  else if (b < 1 && f <= 1) "yellow"
  else "red"
}

# IUCN criterion A. Thresholds are 50, 70 and 90% when the causes are
# reversible, understood, and have ceased, and 30, 50 and 80% otherwise.
iucn_of <- function(decline, ceased) {
  cut <- if (ceased) c(50, 70, 90) else c(30, 50, 80)
  c("Below Vulnerable", "Vulnerable", "Endangered", "Critically Endangered")[1 + sum(decline >= cut)]
}

says <- function(action, known, cell, rule, cites, iotc) {
  rfmo <- if (action == "raise") {
    if (rule == "yes") "No. Retention is banned."
    else if (!known) "Status is Unknown. Nothing here supports an increase."
    else if (cell == "green") paste("The colour alone does not authorise it. Printed advice:", iotc)
    else "No. The stock is outside the green quadrant."
  } else if (rule == "yes") {
    "No. Retention is banned, so there should be nothing to land or sell."
  } else if (rule == "dead") {
    paste("Only if it was dead when hauled and an observer or working camera system verified it. No transhipment. Printed advice:", iotc)
  } else {
    paste("Not banned. Printed advice:", iotc)
  }
  trade <- if (action %in% c("raise", "land")) {
    if (action == "land" && cites != "Not listed") "CITES does not control a landing from national waters. Catch from the high seas needs a certificate."
    else "Not a CITES question."
  } else if (cites == "Not listed") {
    "No CITES document is needed."
  } else if (cites == "I") {
    if (action == "export") "No. Commercial trade is prohibited." else "No, if the purpose is mainly commercial."
  } else if (action == "export") {
    "Only with an export permit, a non-detriment finding, and proof of legal catch."
  } else {
    "Only with an introduction-from-the-sea certificate and a non-detriment finding, if the flag state and port state are the same. If they differ, it is treated as an export."
  }
  c(rfmo, trade)
}

ui <- fluidPage(
  titlePanel("What if one framework changes its answer?"),
  sidebarLayout(
    sidebarPanel(
      selectInput("stock", "Stock", stocks$stock),
      selectInput("action", "We want to", actions),
      h4("What if"),
      radioButtons("known", "IOTC status", c("Known" = "yes", "Unknown" = "no"), inline = TRUE),
      conditionalPanel(
        condition = "input.known == 'yes'",
        sliderInput("b", "B / BMSY", min = 0, max = 4, value = 2.22, step = 0.01),
        sliderInput("f", "F / FMSY", min = 0, max = 4, value = 0.39, step = 0.01)
      ),
      radioButtons("rule", "IOTC retention rule", rules),
      radioButtons("cites", "CITES Appendix", c("I", "II", "Not listed"), selected = "II", inline = TRUE),
      radioButtons("iucn_mode", "IUCN category", c("As published" = "pub", "Work it out from a decline" = "calc")),
      conditionalPanel(
        condition = "input.iucn_mode == 'calc'",
        sliderInput("decline", "Decline over three generations or ten years (%)", min = 0, max = 100, value = 40, step = 5),
        checkboxInput("ceased", "Causes are reversible, understood, and have ceased", FALSE)
      ),
      actionButton("reset", "Back to the published lines")
    ),
    mainPanel(
      h4("Each framework answers its own question"),
      tableOutput("frames"),
      h4("What changed"),
      textOutput("changed"),
      br(),
      p("Change one line at a time. The other lines do not move. Each framework has its own process, so a new colour, category or appendix in one does not rewrite another."),
      p("Retention rules are IOTC Resolution 25/08 (oceanic whitetip, threshers) and 25/09 (makos), in force from 1 January 2026. India and Somalia objected to 25/08, so earlier resolutions still bind them."),
      p("The decline rule is IUCN criterion A only. The Indonesia line is a summary for class. Check the current decree and the permit rules before using it.")
    )
  )
)

server <- function(input, output, session) {
  row <- reactive(as.list(stocks[stocks$stock == input$stock, ]))

  load_row <- function() {
    s <- row()
    updateRadioButtons(session, "known", selected = s$known)
    updateSliderInput(session, "b", value = if (is.na(s$b)) 1 else s$b)
    updateSliderInput(session, "f", value = if (is.na(s$f)) 1 else s$f)
    updateRadioButtons(session, "rule", selected = s$rule)
    updateRadioButtons(session, "cites", selected = s$cites)
    updateRadioButtons(session, "iucn_mode", selected = "pub")
  }
  observeEvent(input$stock, load_row(), ignoreInit = TRUE)
  observeEvent(input$reset, load_row())

  status_of <- function(known, b, f) if (known == "yes") paste0("B/BMSY ", sprintf("%.2f", b), ", F/FMSY ", sprintf("%.2f", f), ": ", cell_of(b, f)) else "Unknown"

  now <- reactive({
    s <- row()
    list(
      status = status_of(input$known, input$b, input$f),
      rule = input$rule,
      cites = input$cites,
      iucn = if (input$iucn_mode == "pub") s$iucn else iucn_of(input$decline, input$ceased)
    )
  })

  output$frames <- renderTable({
    s <- row()
    n <- now()
    a <- says(input$action, input$known == "yes", cell_of(input$b, input$f), n$rule, n$cites, s$iotc)
    data.frame(
      Framework = c("IOTC", "CITES", "IUCN", "Domestic rules"),
      `This line says` = c(
        paste0(n$status, switch(n$rule, yes = ". Never keep.", dead = ". Keep only if dead when hauled, and verified.", no = ".")),
        if (n$cites == "Not listed") "Not listed" else paste("Appendix", n$cites),
        n$iucn,
        s$domestic
      ),
      `Can we do it?` = c(a, "IUCN does not decide this. It is a warning about extinction risk.", "Check the quota, the size rule and any protection decree at home."),
      check.names = FALSE
    )
  }, striped = TRUE, width = "100%")

  output$changed <- renderText({
    s <- row()
    n <- now()
    out <- c(
      if (n$status != status_of(s$known, s$b, s$f)) "IOTC status",
      if (n$rule != s$rule) "the IOTC retention rule",
      if (n$cites != s$cites) "the CITES appendix",
      if (n$iucn != s$iucn && !(n$iucn == "Below Vulnerable" && s$iucn == "Near Threatened")) "the IUCN category"
    )
    if (!length(out)) "Nothing. These are the published lines." else paste0("Different from the published lines: ", paste(out, collapse = ", "), ".")
  })
}

shinyApp(ui, server)
