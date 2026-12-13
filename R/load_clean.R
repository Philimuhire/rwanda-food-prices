library(dplyr)
library(readr)

staple_foods <- c(
  "Beans (dry)" = "Beans",
  "Maize" = "Maize",
  "Potatoes (Irish)" = "Irish potatoes"
)

read_wfp <- function(path) {
  header <- names(read_csv(path, n_max = 0, show_col_types = FALSE))
  # Row 2 holds HXL tags (#date, #adm1+name, ...), not prices.
  read_csv(
    path,
    skip = 2,
    col_names = header,
    col_types = cols(date = col_date(), price = col_double(), .default = col_character())
  )
}

clean_prices <- function(raw) {
  raw |>
    filter(
      commodity %in% names(staple_foods),
      pricetype == "Retail",
      unit == "KG",
      !is.na(price)
    ) |>
    transmute(date, market, food = unname(staple_foods[commodity]), price)
}
