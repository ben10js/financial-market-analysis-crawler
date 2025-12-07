# 📈 Financial Data Collection & Analysis Pipeline

This repository contains R scripts for collecting and analyzing Korean financial market data (KOSPI/KOSDAQ) and comparative analysis of financial products (ISA).

## 🗂️ Project Structure

```
├── analysis/
│   ├── kospi_forecast.R      # KOSPI Time Series Forecasting (ARIMA/Linear Trend)
│   └── isa_analysis.R        # Comparative Analysis of ISA Fees (Visualization)
├── crawlers/
│   └── naver_crawler.R       # Automated Crawler for Naver Finance Market Cap
├── data/
│   └── README.md             # Data description (Place your 'isa_fees_2023.xls' here)
└── README.md
```

## 🚀 Features

### 1. Market Cap Crawler
- **File**: `crawlers/naver_crawler.R`
- **Functionality**: Automatically navigates Naver Finance pages to extract Market Cap, Ticker symbols, and other metrics for KOSPI/KOSDAQ listed companies.
- **Key Techniques**: `rvest`, `httr`, dynamic page handling with pagination logic.

### 2. Time Series Forecasting
- **File**: `analysis/kospi_forecast.R`
- **Functionality**: Fetches historical stock data using `quantmod` and performs time series decomposition and forecasting.
- **Key Techniques**: `decompose`, `forecast` (ARIMA/Linear), `ggplot2` for visualization.

### 3. Financial Product Analysis (ISA)
- **File**: `analysis/isa_analysis.R`
- **Functionality**: Comparative analysis of commission and trust fees for ISA (Individual Savings Account) products across different securities firms.
- **Key Techniques**: Data wrangling with `dplyr`, Lollipop charts with `ggplot2`.

## 🛠️ Requirements

Ensure you have the following R packages installed:

```r
install.packages(c("dplyr", "ggplot2", "quantmod", "forecast", "rvest", "httr", "stringr", "readxl", "tseries"))
```

## 📊 How to Run

1. **Crawling**: Source `crawlers/naver_crawler.R` and run `fetch_market_cap(0)` for KOSPI data.
2. **Forecasting**: Run `analysis/kospi_forecast.R` to see the latest KOSPI forecasts.
3. **ISA Analysis**: Place your ISA fee data (Excel) in the `data/` folder and run `analysis/isa_analysis.R`.
