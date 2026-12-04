# Boba upsize simulator — first draft

Open `index.html` directly or use the final boba slide in `week3/slides.qmd`.
The app uses local HTML, CSS, JavaScript and SVG, without runtime downloads.

The sampling tabs model independent customers with illustrative π = 0.65.
Each click retains a sample, its size, proportion and estimated SE = √[p̂(1−p̂)/n].
Changing n preserves history; Reset clears it. All-success and all-failure
samples have estimated SE = 0 under this plug-in formula.

The CLT tab has an independent π slider. It shows the individual Bernoulli
outcomes and the exact binomial sampling distribution of p̂, with the teaching
rule nπ ≥ 5 and n(1−π) ≥ 5. No Normal approximation is drawn when the rule fails.
The slide includes an editable explanation for PDF printing. Its persistent
iframe fills the available slide area and keeps the selected tab and samples
when navigating away and back. Both sliders have labelled numerical ticks.
