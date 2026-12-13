library(dplyr)
library(tsibble)
library(fable)
library(fabletools)
library(ggplot2)
library(ggtime)

best_models <- function(backtest_summary) {
  backtest_summary |>
    group_by(food) |>
    slice_min(mean_MAPE, n = 1, with_ties = FALSE) |>
    ungroup() |>
    select(food, model)
}

forecast_future <- function(series, chosen, months = 12) {
  fit_models(series) |>
    forecast(h = months) |>
    semi_join(chosen, by = c("food", ".model" = "model"))
}

forecast_table <- function(forecasts) {
  forecasts |>
    hilo(level = c(80, 95)) |>
    unpack_hilo(c(`80%`, `95%`)) |>
    as_tibble() |>
    transmute(
      food,
      month,
      model = .model,
      forecast = .mean,
      lower_80 = `80%_lower`,
      upper_80 = `80%_upper`,
      lower_95 = `95%_lower`,
      upper_95 = `95%_upper`
    )
}

plot_future <- function(forecasts, series, from = yearmonth("2023 Jan")) {
  autoplot(forecasts, filter(series, month >= from), level = c(80, 95)) +
    facet_wrap(~food, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = "Median retail price (RWF/kg)")
}
