source("../R/load_clean.R")

raw <- read_wfp("../data/raw/wfp_food_prices_rwa.csv")

test_that("read_wfp skips the tag row and sets column types", {
  expect_equal(nrow(raw), 157792)
  expect_s3_class(raw$date, "Date")
  expect_type(raw$price, "double")
  expect_equal(raw$date[1], as.Date("2000-01-15"))
})

test_that("clean_prices keeps only retail KG prices of the staple foods", {
  sample <- tibble(
    date = as.Date("2020-01-15"),
    market = "Gasarenda",
    commodity = c("Beans (dry)", "Maize", "Maize", "Potatoes (Irish)", "Sorghum", "Beans (dry)", "Maize"),
    pricetype = c("Retail", "Retail", "Wholesale", "Retail", "Retail", "Retail", "Retail"),
    unit = c("KG", "KG", "KG", "KG", "KG", "Sack", "KG"),
    price = c(500, 250, 200, 180, 300, 40000, NA)
  )

  cleaned <- clean_prices(sample)

  expect_equal(names(cleaned), c("date", "market", "food", "price"))
  expect_equal(cleaned$food, c("Beans", "Maize", "Irish potatoes"))
  expect_equal(cleaned$price, c(500, 250, 180))
})

test_that("clean_prices on the real data gives the expected counts per food", {
  counts <- clean_prices(raw) |> count(food)

  expect_equal(counts$food, c("Beans", "Irish potatoes", "Maize"))
  expect_equal(counts$n, c(6855, 6364, 6421))
})
