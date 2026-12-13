source("../R/load_clean.R")
source("../R/series.R")

prices <- clean_prices(read_wfp("../data/raw/wfp_food_prices_rwa.csv"))

test_that("interpolate_short_runs fills gaps up to max_gap in a straight line", {
  expect_equal(interpolate_short_runs(c(1, NA, 3), 2), c(1, 2, 3))
  expect_equal(interpolate_short_runs(c(1, NA, NA, 4), 2), c(1, 2, 3, 4))
})

test_that("interpolate_short_runs leaves long gaps and gaps at the ends", {
  expect_equal(interpolate_short_runs(c(1, NA, NA, NA, 5), 2), c(1, NA, NA, NA, 5))
  expect_equal(interpolate_short_runs(c(NA, 2, 3, NA), 2), c(NA, 2, 3, NA))
})

test_that("national_series takes the median across markets from series_start", {
  sample <- tibble(
    date = as.Date(c("2016-10-15", "2017-01-15", "2017-01-15", "2017-01-15")),
    market = c("A", "A", "B", "C"),
    food = "Maize",
    price = c(999, 200, 300, 700)
  )

  series <- national_series(sample)

  expect_equal(nrow(series), 1)
  expect_equal(series$month, yearmonth("2017 Jan"))
  expect_equal(series$price, 300)
  expect_equal(series$markets, 3)
})

test_that("fill_short_gaps adds missing months and marks the filled ones", {
  series <- tsibble(
    food = "Beans",
    month = yearmonth(c("2017 Jan", "2017 Feb", "2017 Apr", "2017 Aug")),
    price = c(100, 150, 300, 700),
    key = food,
    index = month
  )

  filled <- fill_short_gaps(series)

  expect_equal(nrow(filled), 8)
  expect_equal(filled$price, c(100, 150, 225, 300, NA, NA, NA, 700))
  expect_equal(filled$filled, c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE))
})

test_that("the real national series is complete after filling", {
  series <- fill_short_gaps(national_series(prices))
  summary <- series |>
    as_tibble() |>
    group_by(food) |>
    summarise(first = min(month), last = max(month), months = n(), filled = sum(filled), missing = sum(is.na(price)))

  expect_equal(summary$food, c("Beans", "Irish potatoes", "Maize"))
  expect_true(all(summary$first == yearmonth("2016 Nov")))
  expect_equal(summary$months, c(118, 117, 118))
  expect_equal(summary$filled, c(0, 6, 0))
  expect_equal(summary$missing, c(0, 0, 0))
})

test_that("market_series keeps one market's prices", {
  series <- market_series(prices, "Gasarenda")

  expect_equal(sort(unique(series$food)), c("Beans", "Irish potatoes", "Maize"))
  expect_true(min(series$month) >= series_start)
})
