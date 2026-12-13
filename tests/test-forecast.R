source("../R/models.R")
source("../R/forecast.R")

set.seed(1)

toy <- tsibble(
  food = rep(c("Beans", "Maize"), each = 72),
  month = rep(yearmonth("2018 Jan") + 0:71, times = 2),
  price = rep(300 * exp(0.1 * sin(2 * pi * (0:71) / 12)), times = 2) * exp(rnorm(144, sd = 0.02)),
  key = food,
  index = month
)

test_that("best_models picks the lowest mean MAPE for each food", {
  summary <- tibble(
    food = c("Beans", "Beans", "Beans", "Maize", "Maize", "Maize"),
    model = c("snaive", "ets", "arima", "snaive", "ets", "arima"),
    mean_MAPE = c(40, 30, 35, 20, 25, 15)
  )

  chosen <- best_models(summary)

  expect_equal(chosen$food, c("Beans", "Maize"))
  expect_equal(chosen$model, c("ets", "arima"))
})

test_that("forecast_future keeps only the chosen model for each food", {
  chosen <- tibble(food = c("Beans", "Maize"), model = c("snaive", "ets"))

  forecasts <- forecast_future(toy, chosen)

  expect_equal(nrow(forecasts), 24)
  expect_equal(unique(forecasts$.model[forecasts$food == "Beans"]), "snaive")
  expect_equal(unique(forecasts$.model[forecasts$food == "Maize"]), "ets")
  expect_equal(min(forecasts$month), yearmonth("2024 Jan"))
  expect_equal(max(forecasts$month), yearmonth("2024 Dec"))
})

test_that("forecast_table gives a forecast inside nested 80% and 95% ranges", {
  chosen <- tibble(food = c("Beans", "Maize"), model = c("ets", "ets"))

  table <- forecast_table(forecast_future(toy, chosen))

  expect_equal(
    names(table),
    c("food", "month", "model", "forecast", "lower_80", "upper_80", "lower_95", "upper_95")
  )
  expect_true(all(table$lower_95 <= table$lower_80))
  expect_true(all(table$lower_80 <= table$forecast))
  expect_true(all(table$forecast <= table$upper_80))
  expect_true(all(table$upper_80 <= table$upper_95))
})
