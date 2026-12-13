library(dplyr)
library(tsibble)

series_start <- yearmonth("2016 Nov")

national_series <- function(prices) {
  prices |>
    mutate(month = yearmonth(date)) |>
    filter(month >= series_start) |>
    group_by(food, month) |>
    summarise(price = median(price), markets = n(), .groups = "drop") |>
    as_tsibble(key = food, index = month)
}

market_series <- function(prices, market_name) {
  prices |>
    filter(market == market_name) |>
    mutate(month = yearmonth(date)) |>
    filter(month >= series_start) |>
    select(food, month, price) |>
    as_tsibble(key = food, index = month)
}

interpolate_short_runs <- function(x, max_gap) {
  missing <- is.na(x)
  runs <- rle(missing)
  run_length <- rep(runs$lengths, runs$lengths)
  interpolated <- approx(seq_along(x), x, xout = seq_along(x))$y
  ifelse(missing & run_length <= max_gap, interpolated, x)
}

fill_short_gaps <- function(series, max_gap = 2) {
  series |>
    fill_gaps() |>
    group_by_key() |>
    mutate(
      was_missing = is.na(price),
      price = interpolate_short_runs(price, max_gap),
      filled = was_missing & !is.na(price)
    ) |>
    select(-was_missing) |>
    ungroup()
}
