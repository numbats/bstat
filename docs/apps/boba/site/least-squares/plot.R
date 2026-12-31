plot_delivery_fit <- function(data, intercept, slope, show_squares = FALSE,
                              show_residuals = FALSE) {
  fitted_scores <- intercept + slope * data$days
  x_limits <- c(0, 11)
  y_limits <- c(0, 110)

  par(mar = c(3.3, 4.1, 0.8, 0.8), mgp = c(2.15, 0.55, 0),
      las = 1, family = "sans")
  plot(data$days, data$score, type = "n", xlim = x_limits, ylim = y_limits,
       xaxs = "i", yaxs = "i", axes = FALSE,
       xlab = "Delivery time (days)", ylab = "")
  mtext("Customer satisfaction score (out of 100)", side = 2, line = 2.7, las = 0)
  axis(1, at = 0:11)
  axis(2, at = seq(0, 100, by = 20))
  abline(h = seq(20, 100, by = 20), col = "grey90")

  if (show_squares) {
    # Convert vertical data units to an equal physical distance on the x axis.
    plot_inches <- par("pin")
    x_per_y <- (diff(x_limits) / plot_inches[1]) / (diff(y_limits) / plot_inches[2])
    widths <- abs(data$score - fitted_scores) * x_per_y
    square_ends <- ifelse(data$days + widths <= x_limits[2],
                          data$days + widths, data$days - widths)
    rect(pmin(data$days, square_ends), pmin(data$score, fitted_scores),
         pmax(data$days, square_ends), pmax(data$score, fitted_scores),
         col = adjustcolor("lightcoral", alpha.f = 0.05),
         border = adjustcolor("firebrick", alpha.f = 0.24))
  }

  if (show_residuals) {
    segments(data$days, data$score, data$days, fitted_scores,
             col = adjustcolor("firebrick", alpha.f = 0.45), lty = 2)
  }

  last_day <- max(data$days)
  segments(0, intercept, last_day, intercept + slope * last_day, col = "#111111", lwd = 2.5)
  points(data$days, data$score, pch = 19, cex = 0.65,
         col = adjustcolor("steelblue", alpha.f = 0.78))
}
