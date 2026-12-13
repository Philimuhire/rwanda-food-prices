source("../R/models.R")

toy <- tsibble(
  food = "Maize",
  month = yearmonth("2018 Jan") + 0:71,
  price = 300 * exp(0.1 * sin(2 * pi * (0:71) / 12)),
  key = food,
  index = month
)

test_that("split_last_months puts the last 12 months in the test set", {
  split <- split_last_months(toy)

  expect_equal(sum(split$set == "test"), 12)
  expect_equal(min(split$month[split$set == "test"]), yearmonth("2023 Jan"))
  expect_equal(max(split$month[split$set == "train"]), yearmonth("2022 Dec"))
})

test_that("split_last_months can skip months to make an earlier window", {
  split <- split_last_months(toy, skip_months = 12)

  expect_equal(max(split$month), yearmonth("2022 Dec"))
  expect_equal(min(split$month[split$set == "test"]), yearmonth("2022 Jan"))
})

test_that("forecast_window forecasts each test month with all three models", {
  forecasts <- forecast_window(toy)

  expect_setequal(unique(forecasts$.model), c("snaive", "ets", "arima"))
  expect_equal(nrow(forecasts), 3 * 12)
})

test_that("seasonal naive is exact on a series that repeats every year", {
  scores <- forecast_window(toy) |> score_forecasts(toy)

  expect_equal(scores$MAPE[scores$model == "snaive"], 0, tolerance = 1e-8)
  expect_true(all(scores$test_end == yearmonth("2023 Dec")))
})

test_that("summarise_backtest averages windows and compares with seasonal naive", {
  scores <- tibble(
    food = "Beans",
    model = rep(c("snaive", "ets", "arima"), times = 2),
    MAPE = c(20, 10, 30, 40, 20, 30),
    test_end = rep(yearmonth(c("2025 Aug", "2026 Aug")), each = 3)
  )

  summary <- summarise_backtest(scores)

  expect_equal(summary$model, c("ets", "arima", "snaive"))
  expect_equal(summary$mean_MAPE, c(15, 30, 30))
  expect_equal(summary$vs_snaive_pct, c(50, 0, 0))
  expect_equal(summary$windows, c(2, 2, 2))
})
