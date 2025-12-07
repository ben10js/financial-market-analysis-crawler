
# ==============================================================================
# Project: Financial Market Analysis
# Module: Naver Finance Crawler
# Description: 네이버 금융 시가총액 페이지를 크롤링하여 KOSPI/KOSDAQ 데이터 수집
# Output: Dataframe of Stock Market Cap
# ==============================================================================

# 1. Load Libraries
if (!require("httr")) install.packages("httr")
if (!require("rvest")) install.packages("rvest")
if (!require("stringr")) install.packages("stringr")

library(httr)
library(rvest)
library(stringr)

# ==============================================================================
# 2. Crawler Function Definition
# ==============================================================================

#' Fetch Market Cap Data from Naver Finance
#'
#' @param market_code Integer. 0 for KOSPI, 1 for KOSDAQ.
#' @param max_page Integer. Maximum number of pages to crawl (optional limit).
#' @return A dataframe containing stock market cap data.
fetch_market_cap <- function(market_code, max_page = NULL) {
  
  base_url <- paste0('https://finance.naver.com/sise/sise_market_sum.nhn?sosok=', market_code, '&page=1')
  
  # 1. Calculate Total Pages
  # '맨뒤' 버튼(class='pgRR')의 링크에서 마지막 페이지 번호 추출
  tryCatch({
    down_table <- GET(base_url)
    
    # Check for empty response
    if (status_code(down_table) != 200) {
      stop("Failed to access Naver Finance URL.")
    }
    
    # Extract Last Page Number
    navi_final <- read_html(down_table, encoding = 'EUC-KR') %>%
      html_nodes('.pgRR') %>%
      html_nodes('a') %>%
      html_attr('href')
    
    # Parse query string for page number
    if (length(navi_final) > 0) {
      last_page <- navi_final %>%
        strsplit('=') %>%
        unlist() %>%
        tail(1) %>%
        as.numeric()
    } else {
      last_page <- 1 # If only 1 page exists
    }
    
    cat("Total Pages Detected:", last_page, "\n")
    
    # Apply limit if specified
    if (!is.null(max_page) && max_page < last_page) {
      last_page <- max_page
      cat("Crawling limited to first", max_page, "pages.\n")
    }
    
  }, error = function(e) {
    message("Error during initialization: ", e$message)
    return(NULL)
  })
  
  result_list <- list()
  
  # 2. Iterate Through Pages
  cat("Starting Crawl... This may take a while.\n")
  
  for (j in 1:last_page) {
    # Generate URL for each page
    url <- paste0('https://finance.naver.com/sise/sise_market_sum.nhn?sosok=', market_code, "&page=", j)
    
    # Change Locale for English processing (handling potential encoding issues) - though EUC-KR is specified below
    # Sys.setlocale("LC_ALL", "English") 
    
    # Request Content
    down_table <- GET(url)
    
    # Extract Table
    # Using 'fill = TRUE' (deprecated in newer rvest but still works for lists, better to use standard)
    # Using tryCatch for individual page errors
    try({
      table <- read_html(down_table, encoding = "EUC-KR") %>%
        html_table(fill = TRUE)
      
      # The main stock table is usually the 2nd table in the list
      table <- table[[2]]
      
      # Clean up: Remove 'Discussion Room' column (last column) and NA rows
      table[, ncol(table)] <- NULL
      table <- na.omit(table)
      
      # 3. Extract 6-digit Ticker Symbol
      symbol <- read_html(down_table, encoding = "EUC-KR") %>%
        html_nodes("tbody") %>%
        html_nodes("td") %>%
        html_nodes("a") %>%
        html_attr("href")
      
      # Filter links that look like "/item/main.naver?code=XXXXXX"
      symbol <- symbol[grep("code=", symbol)]
      
      # Extract last 6 digits
      symbol <- sapply(symbol, function(x) {
        str_sub(x, -6, -1) 
      })
      
      symbol <- unique(symbol)
      
      # Ensure symbol count matches row count (basic validation)
      if (length(symbol) == nrow(table)) {
        table$Ticker <- symbol
        colnames(table)[1] <- "N" # First column is usually rank 'N', rename to avoid encoding issues
      }
      
      rownames(table) <- NULL
      result_list[[j]] <- table
      
    }, silent = TRUE)
    
    # Be polite to the server
    Sys.sleep(0.5)
    
    # Print progress
    if (j %% 5 == 0) cat("Processed Page:", j, "/", last_page, "\n")
  }
  
  # 4. Merge Results
  final_df <- do.call(rbind, result_list)
  return(final_df)
}

# ==============================================================================
# 3. Execution (Example)
# ==============================================================================

# Example: Crawl KOSPI (Market Code 0), first 2 pages only for testing
# Remove 'max_page' argument to crawl everything
kospi_data <- fetch_market_cap(market_code = 0, max_page = 2)

if (!is.null(kospi_data)) {
  print(head(kospi_data))
  # Optional: Save to CSV
  # write.csv(kospi_data, "../data/kospi_market_cap.csv", row.names = FALSE)
}
