
# ==============================================================================
# Project: Financial Market Analysis
# Module: KOSPI Time Series Forecasting
# Description: KOSPI 지수 데이터를 수집하고 시계열 분해 및 예측(Forecasting)을 수행합니다.
# Output: Time Series Plots, Forecast Charts
# ==============================================================================

# 1. Load Libraries
if (!require("quantmod")) install.packages("quantmod")
if (!require("forecast")) install.packages("forecast")
if (!require("ggplot2")) install.packages("ggplot2")
if (!require("tseries")) install.packages("tseries")

library(quantmod)
library(forecast)
library(ggplot2)
library(tseries)

# ==============================================================================
# 2. Data Collection (from Yahoo Finance)
# ==============================================================================
# KOSPI (^KS11) 데이터 수집
# 기간: 2001년 1월 1일 ~ 현재
# ==============================================================================

get_market_data <- function(ticker, from_date, to_date = Sys.Date()) {
  tryCatch({
    data <- getSymbols(ticker, 
                       from = from_date, 
                       to = to_date, 
                       auto.assign = FALSE)
    return(data)
  }, error = function(e) {
    message(paste("Error fetching data for:", ticker))
    return(NULL)
  })
}

# Fetch KOSPI Data
KOSPI <- get_market_data("^KS11", "2001-01-01")

# Check Data
if (!is.null(KOSPI)) {
  cat("Data fetched successfully. Rows:", nrow(KOSPI), "\n")
  head(KOSPI)
}

# ==============================================================================
# 3. Time Series Decomposition (시계열 분해)
# ==============================================================================

# 결측치 제거 및 종가(Close Price) 추출
kospi_close <- na.omit(Cl(KOSPI)) # Close price only
kospi_close_numeric <- as.numeric(kospi_close)

# Time Series 객체 생성 (Frequency = 252 : 주말 제외 연간 거래일)
ts_kospi <- ts(data = kospi_close_numeric, frequency = 252)

# Decompose (Additive Type)
de_data_add <- decompose(ts_kospi, type = "additive")

# Plot Decomposition result
plot(de_data_add)


# ==============================================================================
# 4. Forecasting Model (회귀분석 및 시계열 예측)
# ==============================================================================

# 최근 1년 데이터로 축소하여 단기 예측 수행
recent_kospi <- get_market_data("^KS11", "2020-01-01", "2021-01-31")
ts_recent <- ts(as.numeric(Cl(recent_kospi)), frequency = 5) # 주 5일 가정

# 4.1 Linear Regression with Trend (선형 추세 모델)
fit_lm <- tslm(ts_recent ~ trend)
summary(fit_lm)

# Visualization: Actual vs Fitted
df_plot <- data.frame(
  Date = index(recent_kospi),
  Actual = as.numeric(Cl(recent_kospi)),
  Fitted = as.numeric(fitted(fit_lm))
)

ggplot(df_plot, aes(x = Date)) +
  geom_line(aes(y = Actual, color = "Actual"), size = 1) +
  geom_line(aes(y = Fitted, color = "Fitted (Trend)"), linetype = "dashed", size = 1) +
  labs(title = "KOSPI Price vs Linear Trend Model", y = "Price", color = "Legend") +
  theme_minimal()

# 4.2 Forecasting (향후 20일 예측)
pred <- forecast(fit_lm, h = 20)

# Forecast Plot
autoplot(pred) +
  labs(title = "KOSPI 20-Day Forecast (Linear Trend)", x = "Time", y = "Price") +
  theme_minimal()
