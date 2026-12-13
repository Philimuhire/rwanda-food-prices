library(dplyr)
library(tsibble)
library(fable)
library(fabletools)
library(ggplot2)
library(ggtime)

split_last_months <- function(series, test_months = 12, skip_months = 0) {
  series |>
    group_by_key() |>
    filter(month <= max(month) - skip_months) |>
    mutate(set = if_else(month > max(month) - test_months, "test", "train")) |>
    ungroup()
}

fit_models <- function(train) {
  train |>
    model(
      snaive = SNAIVE(log(price)),
      ets = ETS(log(price)),
      arima = ARIMA(log(price))
    )
}

forecast_window <- function(series, test_months = 12, skip_months = 0) {
  split <- split_last_months(series, test_months, skip_months)
  train <- filter(split, set == "train")
  test <- filter(split, set == "test")
  fit_models(train) |> forecast(new_data = test)
}

score_forecasts <- function(forecasts, series) {
  test_end <- forecasts |>
    as_tibble() |>
    group_by(food) |>
    summarise(test_end = max(month))

  accuracy(forecasts, series, measures = list(RMSE = RMSE, MAE = MAE, MAPE = MAPE)) |>
    select(food, model = .model, RMSE, MAE, MAPE) |>
    left_join(test_end, by = "food")
}

backtest <- function(series, windows = 4, test_months = 12) {
  skips <- seq(0, by = test_months, length.out = windows)
  bind_rows(lapply(skips, function(skip) {
    forecast_window(series, test_months, skip) |> score_forecasts(series)
  }))
}

summarise_backtest <- function(scores) {
  scores |>
    group_by(food, model) |>
    summarise(windows = n(), mean_MAPE = mean(MAPE), .groups = "drop") |>
    group_by(food) |>
    mutate(vs_snaive_pct = 100 * (1 - mean_MAPE / mean_MAPE[model == "snaive"])) |>
    ungroup() |>
    arrange(food, mean_MAPE)
}

plot_test_forecasts <- function(forecasts, series, from = yearmonth("2023 Jan")) {
  autoplot(forecasts, filter(series, month >= from), level = NULL) +
    facet_wrap(~food, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = "Median retail price (RWF/kg)", colour = "Model")
}
