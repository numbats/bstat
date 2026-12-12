library(shiny)

source("plot.R", local = TRUE)

ui <- fluidPage(
  tags$head(tags$style(HTML("
    body { font: 22px/1.3 'Fira Sans', Arial, sans-serif; color: #111; }
    .container-fluid { padding: 0 8px; text-align: center; }
    .shiny-input-container { margin: 0 auto 6px; width: auto; }
    .radio-inline { padding: 5px 5px 5px 25px; }
    input[type='radio'] { accent-color: #006DAE; }
    #tail-summary { margin: 0; color: #B22222; }
  "))),
  radioButtons("alpha", "Acceptable risk", c("1%" = "0.01", "5%" = "0.05", "10%" = "0.10"),
               selected = "0.05", inline = TRUE),
  plotOutput("tails", height = "310px"),
  tags$p(id = "tail-summary", `aria-live` = "polite", textOutput("tail_area", inline = TRUE))
)

server <- function(input, output, session) {
  alpha <- reactive(as.numeric(req(input$alpha)))
  output$tails <- renderPlot({
    plot_significance_tails(alpha())
  }, res = 115, alt = "A t density under the null hypothesis, with both rejection tails shaded.")

  output$tail_area <- renderText({
    sprintf("Shaded area: %g%% in each tail, %g%% in total.", 50 * alpha(), 100 * alpha())
  })
}

shinyApp(ui, server)
