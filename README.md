# Forecasting Staple Food Prices in Rwanda

Monthly retail prices of beans, maize and Irish potatoes in Rwandan markets, forecast with seasonal naive, ETS and ARIMA models in R.

Data: WFP food prices for Rwanda, from the Humanitarian Data Exchange.

## Project structure

```
data/raw/       WFP price data as downloaded
R/              analysis code
tests/          testthat tests
install.R       installs the required packages
run_tests.R     runs all tests
```

## How to run

Requires R 4.x.

```bash
Rscript install.R
Rscript run_tests.R
```
