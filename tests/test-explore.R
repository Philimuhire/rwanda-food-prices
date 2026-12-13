source("../R/explore.R")

months <- yearmonth("2017 Jan") + 0:59
pattern <- 0.1 * sin(2 * pi * (0:59) / 12)

toy <- tsibble(
  food = "Maize",
  month = months,
  price = 300 * exp(pattern),
  filled = FALSE,
  key = food,
  index = month
)

components <- decompose_series(toy)
effects <- seasonal_effects(components)

test_that("decompose_series splits log price into trend, season and remainder", {
  expect_true(all(c("trend", "season_year", "remainder") %in% names(components)))
  expect_equal(nrow(components), 60)
})

test_that("seasonal_effects recovers a known seasonal pattern in percent", {
  expected <- 100 * (exp(pattern[1:12]) - 1)

  expect_equal(nrow(effects), 12)
  expect_equal(effects$effect_pct, expected, tolerance = 0.5)
})

test_that("seasonal_strength is close to 1 for a purely seasonal series", {
  strength <- seasonal_strength(components)

  expect_gt(strength$strength, 0.95)
  expect_lte(strength$strength, 1)
})

test_that("seasonal_extremes finds the cheapest and dearest months", {
  extremes <- seasonal_extremes(effects)

  expect_equal(as.character(extremes$dearest), "Apr")
  expect_equal(as.character(extremes$cheapest), "Oct")
})

test_that("plot functions return ggplot objects", {
  expect_s3_class(plot_prices(toy), "ggplot")
  expect_s3_class(plot_seasons(toy), "ggplot")
  expect_s3_class(plot_seasonal_effects(effects), "ggplot")
  expect_s3_class(plot_decomposition(components), "ggplot")
})
