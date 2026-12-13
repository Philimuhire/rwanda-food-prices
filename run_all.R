source("R/load_clean.R")
source("R/series.R")
source("R/explore.R")
source("R/models.R")

prices <- clean_prices(read_wfp("data/raw/wfp_food_prices_rwa.csv"))
series <- fill_short_gaps(national_series(prices))

dir.create("data/clean", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
write_csv(as_tibble(series), "data/clean/national_series.csv")

components <- decompose_series(series)
effects <- seasonal_effects(components)

ggsave("figures/prices.png", plot_prices(series), width = 9, height = 7)
ggsave("figures/seasons.png", plot_seasons(series), width = 9, height = 9)
ggsave("figures/seasonal_effects.png", plot_seasonal_effects(effects), width = 9, height = 7)
ggsave("figures/decomposition.png", plot_decomposition(components), width = 9, height = 8)

print(seasonal_strength(components))
print(seasonal_extremes(effects))

latest <- forecast_window(series)
ggsave("figures/test_forecasts.png", plot_test_forecasts(latest, series), width = 9, height = 8)

scores <- backtest(series, windows = 4)
dir.create("results", showWarnings = FALSE)
write_csv(scores, "results/backtest_scores.csv")

print(filter(scores, test_end == max(test_end), .by = food), n = Inf)
print(summarise_backtest(scores), n = Inf)
