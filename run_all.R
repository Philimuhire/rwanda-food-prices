source("R/load_clean.R")
source("R/series.R")
source("R/explore.R")
source("R/models.R")
source("R/forecast.R")

prices <- clean_prices(read_wfp("data/raw/wfp_food_prices_rwa.csv"))
series <- fill_short_gaps(national_series(prices))

dir.create("data/clean", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)
write_csv(as_tibble(series), "data/clean/national_series.csv")

components <- decompose_series(series)
effects <- seasonal_effects(components)
write_csv(seasonal_strength(components), "results/seasonal_strength.csv")
write_csv(seasonal_extremes(effects), "results/seasonal_extremes.csv")

ggsave("figures/prices.png", plot_prices(series), width = 9, height = 7)
ggsave("figures/seasons.png", plot_seasons(series), width = 9, height = 9)
ggsave("figures/seasonal_effects.png", plot_seasonal_effects(effects), width = 9, height = 7)
ggsave("figures/decomposition.png", plot_decomposition(components), width = 9, height = 8)

latest <- forecast_window(series)
ggsave("figures/test_forecasts.png", plot_test_forecasts(latest, series), width = 9, height = 8)

scores <- backtest(series, windows = 4)
summary <- summarise_backtest(scores)
write_csv(scores, "results/backtest_scores.csv")
write_csv(summary, "results/backtest_summary.csv")

future <- forecast_future(series, best_models(summary))
write_csv(forecast_table(future), "results/forecast_next_12_months.csv")
ggsave("figures/future_forecast.png", plot_future(future, series), width = 9, height = 8)

rmarkdown::render("report.Rmd", output_dir = "results", quiet = TRUE)
