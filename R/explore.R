library(dplyr)
library(ggplot2)
library(tsibble)
library(fabletools)
library(feasts)
library(ggtime)

decompose_series <- function(series) {
  series |>
    model(STL(log(price) ~ season(window = "periodic"))) |>
    components()
}

seasonal_effects <- function(components) {
  components |>
    as_tibble() |>
    mutate(month_name = lubridate::month(month, label = TRUE)) |>
    group_by(food, month_name) |>
    summarise(effect_pct = 100 * (exp(mean(season_year)) - 1), .groups = "drop")
}

seasonal_strength <- function(components) {
  components |>
    as_tibble() |>
    group_by(food) |>
    summarise(strength = max(0, 1 - var(remainder) / var(season_year + remainder)))
}

seasonal_extremes <- function(effects) {
  effects |>
    group_by(food) |>
    summarise(
      cheapest = month_name[which.min(effect_pct)],
      cheapest_pct = min(effect_pct),
      dearest = month_name[which.max(effect_pct)],
      dearest_pct = max(effect_pct)
    )
}

plot_prices <- function(series) {
  ggplot(series, aes(month, price)) +
    geom_line() +
    geom_point(data = filter(series, filled), colour = "red") +
    facet_wrap(~food, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = "Median retail price (RWF/kg)")
}

plot_seasons <- function(series) {
  series |>
    gg_season(price, labels = "right") +
    facet_wrap(~food, ncol = 1, scales = "free_y") +
    labs(x = NULL, y = "Median retail price (RWF/kg)")
}

plot_seasonal_effects <- function(effects) {
  ggplot(effects, aes(month_name, effect_pct, fill = effect_pct > 0)) +
    geom_col(show.legend = FALSE) +
    facet_wrap(~food, ncol = 1) +
    scale_fill_manual(values = c("steelblue", "firebrick")) +
    labs(x = NULL, y = "Price above or below trend (%)")
}

plot_decomposition <- function(components) {
  components |>
    as_tibble() |>
    tidyr::pivot_longer(c(trend, season_year, remainder), names_to = "part") |>
    mutate(part = factor(part, levels = c("trend", "season_year", "remainder"))) |>
    ggplot(aes(month, value)) +
    geom_line() +
    facet_grid(part ~ food, scales = "free_y") +
    scale_x_yearmonth(date_breaks = "2 years", date_labels = "%Y") +
    labs(x = NULL, y = "log(price)")
}
