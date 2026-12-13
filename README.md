# Forecasting Staple Food Prices in Rwanda

Monthly retail prices of beans, maize and Irish potatoes in Rwandan markets, forecast with seasonal naive, ETS and ARIMA models in R.

Data: WFP food prices for Rwanda, from the Humanitarian Data Exchange.

## Project structure

```
data/raw/       WFP price data as downloaded
R/
  load_clean    reading the WFP file, keeping retail KG staple prices
  series        monthly national and market series, short gap filling
  explore       STL decomposition, seasonal effects and charts
  models        seasonal naive, ETS and ARIMA, backtest over yearly windows
  forecast      12-month forecast with the best model per food
tests/          testthat tests
install.R       installs the required packages
run_tests.R     runs all tests
run_all.R       runs the analysis, writes data/clean/, figures/ and results/
report.Rmd      report rendered by run_all.R to results/report.html
```

## How to run

Requires R 4.x.

```bash
Rscript install.R
Rscript run_tests.R
Rscript run_all.R
```
