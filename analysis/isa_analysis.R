
# ==============================================================================
# Project: Financial Market Analysis
# Module: ISA Fee Analysis
# Description: 중개형 ISA(신탁형 + 주식) 수수료 및 보수 통계 비교 분석
# Output: Lollipop Charts for ETF/ELS Fees
# Data Source: ISA다모아 (Requires 'isa_fees_2023.xls' in 'data' directory)
# ==============================================================================

# 1. Load Libraries
if (!require("readxl")) install.packages("readxl")
if (!require("ggplot2")) install.packages("ggplot2")
if (!require("dplyr")) install.packages("dplyr")

library(readxl)
library(ggplot2)
library(dplyr)

# ==============================================================================
# 2. Data Loading & Preprocessing
# ==============================================================================

# Note: Please insure the Excel file is placed in the 'data' directory.
# Original path: "C:\\Users\\USER\\Downloads\\½ÅÅ¹Çü ¼ö¼ö·á ºñ±³°ø½Ã_20230116.xls"
# We assume the file is renamed to 'isa_fees_2023.xls' for safety.

data_path <- "../data/isa_fees_2023.xls" 

# Check if file exists to prevent crash
if (!file.exists(data_path)) {
  stop("Error: Data file not found. Please place 'isa_fees_2023.xls' in the 'data' directory.")
}

ISA <- read_excel(data_path)

# Rename Columns for Clarity
colnames(ISA) <- c("Industry", "Company", "Fee_Type", "Class_ABD", "Class_WF", 
                   "Class_Other", "ELS_DLS", "ELB_DLB", "ETF", "Stock", "ETN",
                   "RP", "Deposit", "Listed", "Unlisted")

# Data Cleaning: Replace '-' with NA
ISA[ISA == '-'] <- NA

# Handle Missing/Specific Values in Target Column
ISA$Fee_Type[ISA$Fee_Type == "- 총보수"] <- "Total_Fee"
ISA$Fee_Type[ISA$Fee_Type == "- 편입상품수수료(당사)"] <- "Commission"

# ==============================================================================
# 3. Analysis: Fee Separation
# ==============================================================================

# Split into Total Fee vs. Commission
isa_fee <- ISA %>% filter(Fee_Type == "Total_Fee")
isa_commission <- ISA %>% filter(Fee_Type == "Commission")

# Extract ETF and ELS Fees
isa_fee_etf <- isa_fee %>% select(Industry, Company, Fee_Type, ETF)
isa_fee_els <- isa_fee %>% select(Industry, Company, Fee_Type, ELS_DLS)

# Filter out 'Insurance' Industry (focus on Securities/Banks)
isa_fee_etf <- isa_fee_etf %>% filter(Industry != "보험")
isa_fee_els <- isa_fee_els %>% filter(Industry != "보험")

# ==============================================================================
# 4. Visualization
# ==============================================================================

# Function to draw Lollipop Chart
draw_lollipop_chart <- function(data, x_var, y_var, color_var, title, y_label) {
  
  # Dynamic Sorting: Arrange by y_var value
  data %>%
    arrange(desc(.data[[y_var]])) %>% 
    mutate(Company = factor(Company, levels = Company)) %>% 
    ggplot(aes(x = Company, y = .data[[y_var]], color = .data[[color_var]])) +
    geom_segment(aes(xend = Company, y = 0, yend = .data[[y_var]])) +
    geom_point(size = 4, alpha = 0.6) +
    coord_flip() +
    theme_light() +
    theme(
      panel.grid.major.y = element_blank(),
      panel.border = element_blank(),
      axis.ticks.y = element_blank()
    ) +
    labs(title = title, y = y_label, x = "")
}

# 4.1 Plot ETF Fees
if (nrow(isa_fee_etf) > 0) {
  # Convert to numeric for plotting
  isa_fee_etf$ETF <- as.numeric(isa_fee_etf$ETF)
  
  plot_etf <- draw_lollipop_chart(isa_fee_etf, "Company", "ETF", "Industry", 
                                  "ETF Trust Fees by Company", "ETF Fee (%)")
  print(plot_etf)
}

# 4.2 Plot ELS Fees
if (nrow(isa_fee_els) > 0) {
  isa_fee_els$ELS_DLS <- as.numeric(isa_fee_els$ELS_DLS)
  
  plot_els <- draw_lollipop_chart(isa_fee_els, "Company", "ELS_DLS", "Industry", 
                                  "ELS/DLS Trust Fees by Company", "ELS/DLS Fee (%)")
  print(plot_els)
}
