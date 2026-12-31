library(shiny)

source("plot.R", local = TRUE)
deliveries <- read.csv("deliveries.csv")
best_fit <- unname(coef(lm(score ~ days, data = deliveries)))

ui <- fluidPage(
  tags$head(
    tags$script(HTML("
      // Keep Shiny's slider behaviour and send drag updates at a steady rate.
      {
        const registry = Shiny.inputBindings;
        const { binding: slider } = registry.getBindings()
          .find(({ binding }) => binding.name === 'shiny.sliderInput');
        const liveSlider = Object.create(slider);
        liveSlider.find = scope => slider.find(scope).filter('#intercept, #slope');
        liveSlider.getRatePolicy = () => ({ policy: 'throttle', delay: 65 });
        registry.register(liveSlider, 'delivery.sliderInput', 10);
      }
    ")),
    tags$style(HTML("
    body { font: 20px/1.25 'Fira Sans', Arial, sans-serif; color: #111; }
    .container-fluid { padding: 4px 12px; }
    .delivery-app { display: grid; grid-template-columns: 280px minmax(0, 1fr); gap: 24px; }
    .delivery-controls .form-group { margin-bottom: 14px; }
    .delivery-controls .checkbox { margin: 0; }
    .delivery-controls input[type='checkbox'] { accent-color: #006DAE; }
    #best_fit { background: #006DAE; border-color: #006DAE; color: white; font-size: 18px; }
    .fit-panel { position: relative; }
    .sse-card { position: absolute; left: 104px; bottom: 86px; pointer-events: none;
                border-left: 4px solid #006DAE; background: #edf5fa;
                padding: 6px 10px; font-size: 16px; }
    #sse { display: block; font-weight: 700; font-size: 24px; }
    "))
  ),
  div(class = "delivery-app",
      div(class = "delivery-controls",
          sliderInput("intercept", "Intercept", min = 75, max = 105,
                      value = 85, step = 0.01, ticks = FALSE),
          sliderInput("slope", "Slope (points per day)", min = -7, max = 0,
                      value = -2, step = 0.01, ticks = FALSE),
          checkboxInput("show_residuals", "Show vertical residuals"),
          checkboxInput("show_squares", "Show squared residuals"),
          actionButton("best_fit", "Fit least-squares line")
      ),
      div(class = "fit-panel",
          plotOutput("fit", height = "435px"),
          div(class = "sse-card", `aria-live` = "polite",
              tags$span("Sum of squared errors (SSE)"),
              textOutput("sse", inline = TRUE))
      )
  )
)

server <- function(input, output, session) {
  observeEvent(input$best_fit, {
    updateSliderInput(session, "intercept", value = round(best_fit[1], 2))
    updateSliderInput(session, "slope", value = round(best_fit[2], 2))
  })

  # Use the full-precision coefficient at its displayed slider position.
  slider_coefficient <- function(value, coefficient) {
    if (isTRUE(all.equal(value, round(coefficient, 2)))) coefficient else value
  }

  coefficients <- reactive({
    req(input$intercept, !is.null(input$slope))
    c(slider_coefficient(input$intercept, best_fit[1]),
      slider_coefficient(input$slope, best_fit[2]))
  })

  output$sse <- renderText({
    current <- coefficients()
    errors <- deliveries$score - (current[1] + current[2] * deliveries$days)
    formatC(sum(errors^2), format = "f", digits = 2, big.mark = ",")
  })

  output$fit <- renderPlot({
    current <- coefficients()
    plot_delivery_fit(deliveries, current[1], current[2],
                      show_squares = input$show_squares,
                      show_residuals = input$show_residuals)
  }, res = 115, alt = "Scatterplot of delivery time and customer satisfaction with the current fitted line.")
}

shinyApp(ui, server)
