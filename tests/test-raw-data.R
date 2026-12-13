raw_file <- "../data/raw/wfp_food_prices_rwa.csv"

test_that("raw WFP file exists", {
  expect_true(file.exists(raw_file))
})

test_that("raw WFP file has the columns the analysis needs", {
  header <- names(readr::read_csv(raw_file, n_max = 0, show_col_types = FALSE))
  needed <- c("date", "market", "commodity", "unit", "pricetype", "price")
  expect_true(all(needed %in% header))
})
