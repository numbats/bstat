plot_significance_tails <- function(alpha, df = 9) {
  cutoff <- qt(1 - alpha / 2, df)
  statistics <- seq(-6, 6, length.out = 601)
  right_tail <- seq(cutoff, 6, length.out = 200)
  tail_label <- paste0(format(100 * alpha / 2, trim = TRUE), "%")
  tail_label_x <- (cutoff + 6) / 2

  par(mar = c(2.6, 0.5, 2.4, 0.5), mgp = c(1.1, 0.3, 0), family = "sans")
  plot(statistics, dt(statistics, df), type = "n", axes = FALSE,
       xlab = "Possible test statistics", ylab = "", ylim = c(0, 0.41),
       main = expression("If " * H[0] * " is actually true"),
       cex.lab = 1.2, cex.main = 1.35)
  for (tail in list(-rev(right_tail), right_tail)) {
    polygon(c(tail[1], tail, tail[length(tail)]), c(0, dt(tail, df), 0),
            col = "#F08080", border = NA)
  }
  abline(h = 0, col = "grey45")
  lines(statistics, dt(statistics, df), col = "steelblue", lwd = 2.5)
  segments(c(-cutoff, cutoff), 0, y1 = 0.105, col = "firebrick", lty = 2)
  text(c(-tail_label_x, tail_label_x), 0.135, tail_label,
       col = "firebrick", cex = 1.2)
}
