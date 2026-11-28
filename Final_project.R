library(tidyverse)
library(lubridate)
# The 10 staples in the basket, I decided to go with the items and looked for their exact name in stats canada record
basket_items <- c(
  "Milk, 2 litres",
  "Eggs, 1 dozen",
  "White bread, 675 grams",
  "White rice, 2 kilograms",
  "Chicken breasts, per kilogram",
  "Canned beans and lentils, 540 millilitres",
  "Potatoes, 4.54 kilograms",
  "Carrots, 1.36 kilograms",
  "Onions, 1.36 kilograms",
  "Apples, per kilogram"
)
# --- a function to clean one province then apply to all 10(instead of rewriting for all provinces)------------------------------
clean_province <- function(file, province_name) {
  read_csv(file, skip = 9, col_types = cols(.default = col_character())) |>
    mutate(product = str_remove(Products, "[ 0-9]+$")) |> #this will remove the trailing numbers and spaces and save in product
    filter(product %in% basket_items) |> #only have needed stuff from basket be filtered out
    select(-Products) |>
    pivot_longer(-product, names_to = "month_label", values_to = "price") |> #change data from wide to longer
    mutate(
      province  = province_name,
      month     = my(month_label),        #convert to date format like 2020-01-01
      price_cad = as.numeric(price)       
    ) |>
    select(province, product, month, price_cad) #only keeps those columns selected
}

#here we will apply it to all the data sets we have
basket_prices <- bind_rows( #combines all ten cleaned datasets into one dataset
  clean_province("data/raw/Alberta.csv",                   "Alberta"),
  clean_province("data/raw/British Columbia.csv",          "British Columbia"),
  clean_province("data/raw/Manitoba.csv",                  "Manitoba"),
  clean_province("data/raw/New Brunswick.csv",             "New Brunswick"),
  clean_province("data/raw/Newfoundland and Labrador.csv", "Newfoundland and Labrador"),
  clean_province("data/raw/Nova Scotia.csv",               "Nova Scotia"),
  clean_province("data/raw/Ontario.csv",                   "Ontario"),
  clean_province("data/raw/PEI.csv",                       "Prince Edward Island"),
  clean_province("data/raw/Quebec.csv",                    "Quebec"),
  clean_province("data/raw/Saskatchewan.csv",              "Saskatchewan")
)

stopifnot(
  nrow(basket_prices) == 8500,
  !anyNA(basket_prices$price_cad)
)

count(basket_prices, province)

dir.create("data/clean", showWarnings = FALSE)
write_csv(basket_prices, "data/clean/basket_prices.csv")


# --- Cleaning Minimum wage file------------------------------
# BC: https://www2.gov.bc.ca/gov/content/employment-business/employment-standards-advice/employment-standards/wages/minimum-wage
# ON: https://www.ontario.ca/document/your-guide-employment-standards-act-0/minimum-wage
# MB: https://gov.mb.ca/labour/standards/history-min.html
# SK: https://www.saskatchewan.ca/government/news-and-media/2026/june/29/protecting-jobs-and-increasing-workers-wages
corrections <- tribble( #original minimum wage dataset has some missing/incorrectly dated information so i looked up online for those dates and added them to data set
  ~jurisdiction,      ~effective_date,       ~wage,
  "British Columbia", as.Date("2025-06-01"), 17.85,
  "Ontario",          as.Date("2023-10-01"), 16.55,
  "Manitoba",         as.Date("2023-10-01"), 15.30,
  "Saskatchewan",     as.Date("2026-10-01"), 15.70
)

wages <- read_csv("data/raw/wages_general-2.csv", show_col_types = FALSE) |>
  filter(jurisdiction %in% unique(basket_prices$province)) |>      #keep the 10 provinces
  mutate(wage = parse_number(wage)) |>                              #to make sure its all numbers.."$15.00" -> 15
  filter(!(jurisdiction == "British Columbia" & wage == 17.85)) |> # drop the misdated BC row(again wrong entry)
  select(jurisdiction, effective_date, wage) |> #we keep the columns we need
  bind_rows(corrections)                                            


# ---cost of the basket each month -----------------------------------
basket_cost <- basket_prices |>
  group_by(province, month) |>
  summarise(basket_cost_cad = sum(price_cad), .groups = "drop")    


# ---match the right wage to each month then minutes of work -------
basket_affordability <- basket_cost |>
  #attach every wage change for that province to each month
  left_join(wages, by = c("province" = "jurisdiction"), relationship = "many-to-many") |>
  filter(effective_date <= month) |>
  group_by(province, month) |>
  filter(effective_date == max(effective_date)) |>
  ungroup() |>
  mutate(minutes_of_work = round(basket_cost_cad / wage * 60, 1))  # minutes of work = cost / hourly wage x 60


write_csv(basket_affordability, "data/clean/basket_affordability.csv")


# ---------------------------- GRAPHS ----------------------------------------
# Question: Since COVID-19, have minimum wages kept up with grocery prices?
dir.create("images", showWarnings = FALSE)
sources_note <- "Sources: Statistics Canada Table 18-10-0245-02; ESDC minimum wage rates (corrected from provincial sites)"
my_theme <- theme_minimal(base_size = 13) +
  theme(plot.title.position = "plot", legend.position = "top")

# --- Compare two periods -----------------------------------------------------
# Before COVID = Sept 2019 to Feb 2020, Latest year = Oct 2025 to Sept 2026
# We average over the months in each period to smooth monthly swings.

before <- basket_affordability |>
  filter(month < as.Date("2020-03-01")) |>
  group_by(province) |>
  summarise(cost_before = mean(basket_cost_cad),
            wage_before = mean(wage),
            min_before  = mean(minutes_of_work))

latest <- basket_affordability |>
  filter(month >= as.Date("2025-10-01")) |>
  group_by(province) |>
  summarise(cost_now = mean(basket_cost_cad),
            wage_now = mean(wage),
            min_now  = mean(minutes_of_work))

compare <- left_join(before, latest, by = "province") |>
  mutate(price_change   = (cost_now - cost_before) / cost_before * 100,  # % change
         wage_change    = (wage_now - wage_before) / wage_before * 100,  # % change
         minutes_change = min_now - min_before,                          # extra minutes
         wage_needed    = wage_before * cost_now / cost_before)          # wage to match before


# --- Graph 1: Did wages keep up? (Canada, Sept 2019 = 100) -------------------
national <- basket_affordability |>
  group_by(month) |>
  summarise(cost = mean(basket_cost_cad), wage = mean(wage)) |>
  mutate(grocery_index = cost / first(cost) * 100,
         wage_index    = wage / first(wage) * 100)

graph1 <- ggplot(national, aes(x = month)) +
  geom_ribbon(aes(ymin = wage_index, ymax = pmax(grocery_index, wage_index)),
              fill = "darkorange", alpha = 0.25) +
  geom_line(aes(y = grocery_index, colour = "Grocery basket"), linewidth = 1) +
  geom_line(aes(y = wage_index, colour = "Minimum wage"), linewidth = 1) +
  geom_vline(xintercept = as.Date("2020-03-01"), linetype = "dashed") +
  annotate("text", x = as.Date("2020-04-01"), y = 135, label = "COVID-19", hjust = 0) +
  annotate("text", x = as.Date("2022-02-01"), y = 127, label = "Shaded: grocery prices\nahead of wages",
           colour = "darkorange", hjust = 0) +
  scale_colour_manual(values = c("darkorange", "steelblue")) +
  labs(title = "Grocery prices outran wages in 2022 and 2023, then wages caught up",
       subtitle = "Growth since September 2019 (Sept 2019 = 100), average of the 10 provinces",
       x = NULL, y = "Index (Sept 2019 = 100)", colour = NULL, caption = sources_note) +
  my_theme

ggsave("images/1_wages_vs_groceries.png", graph1, width = 10, height = 5.5, bg = "white")


# --- Graph 2: What made the basket more expensive? ---------------------------
items_before <- basket_prices |>
  filter(month < as.Date("2020-03-01")) |>
  group_by(product) |>
  summarise(price_before = mean(price_cad))

items_now <- basket_prices |>
  filter(month >= as.Date("2025-10-01")) |>
  group_by(product) |>
  summarise(price_now = mean(price_cad))

items <- left_join(items_before, items_now, by = "product") |>
  mutate(dollar_change = price_now - price_before,
         pct_change    = dollar_change / price_before * 100)

graph2 <- ggplot(items, aes(x = reorder(product, dollar_change), y = dollar_change)) +
  geom_col(fill = "darkorange") +
  geom_text(aes(label = paste0("+$", sprintf("%.2f", dollar_change), "  (+", round(pct_change), "%)")),
            hjust = -0.05, size = 3.5) +
  coord_flip() +
  expand_limits(y = 4.5) +
  labs(title = "The basket rose by $12.98. Chicken and eggs added the most",
       subtitle = "Price increase per item, before COVID (Sept 2019-Feb 2020) vs latest year (Oct 2025-Sept 2026)\nAverage of the 10 provinces",
       x = NULL, y = "Price increase ($)", caption = sources_note) +
  my_theme

ggsave("images/2_item_price_increase.png", graph2, width = 10, height = 5.5, bg = "white")


# --- Graph 3: Did wages keep up in each province? ----------------------------
province_change <- compare |>
  select(province, `Grocery basket` = price_change, `Minimum wage` = wage_change) |>
  pivot_longer(-province, names_to = "measure", values_to = "pct_change")

graph3 <- ggplot(province_change, aes(x = province, y = pct_change, fill = measure)) +
  geom_col(position = "dodge") +
  geom_text(aes(label = paste0(round(pct_change), "%")),
            position = position_dodge(width = 0.9), hjust = -0.15, size = 3.2) +
  coord_flip() +
  expand_limits(y = 50) +
  scale_fill_manual(values = c("darkorange", "steelblue")) +
  labs(title = "Wages outpaced grocery prices in 7 provinces. Alberta's wage did not move",
       subtitle = "Change from before COVID (Sept 2019-Feb 2020) to the latest year (Oct 2025-Sept 2026)",
       x = NULL, y = "Change (%)", fill = NULL, caption = sources_note) +
  my_theme

ggsave("images/3_wage_vs_price_by_province.png", graph3, width = 10, height = 6, bg = "white")


# --- Graph 4: How many more minutes of work does the basket take? ------------
graph4 <- ggplot(compare, aes(x = reorder(province, minutes_change), y = minutes_change,
                              fill = minutes_change > 0)) +
  geom_col() +
  geom_hline(yintercept = 0) +
  geom_text(aes(label = paste(round(minutes_change), "min"),
                hjust = if_else(minutes_change > 0, -0.1, 1.1))) +
  coord_flip() +
  expand_limits(y = c(-45, 65)) +
  scale_fill_manual(values = c("steelblue", "darkorange"),
                    labels = c("Less work needed now", "More work needed now")) +
  labs(title = "An Alberta minimum wage worker now works 53 more minutes\nfor the same groceries",
       subtitle = "Change in minutes of work to buy the basket: latest year vs before COVID",
       x = NULL, y = "Change in minutes of work", fill = NULL, caption = sources_note) +
  my_theme

ggsave("images/4_change_in_minutes.png", graph4, width = 10, height = 6, bg = "white")


# --- Graph 5: What wage would restore pre-COVID affordability? ---------------
graph5 <- ggplot(compare, aes(y = reorder(province, wage_now - wage_needed))) +
  geom_segment(aes(x = wage_needed, xend = wage_now, yend = province),
               colour = "grey70", linewidth = 1.5) +
  geom_point(aes(x = wage_needed, colour = "Wage needed to match before COVID"), size = 4) +
  geom_point(aes(x = wage_now, colour = "Actual minimum wage"), size = 4) +
  scale_colour_manual(values = c("steelblue", "grey50")) +
  labs(title = "Alberta's minimum wage would need to be about $18.80, not $15,\nto buy groceries as easily as before COVID",
       subtitle = "Wage needed to buy the basket in the same time as before COVID vs the actual wage (latest year)",
       x = "Hourly wage ($)", y = NULL, colour = NULL, caption = sources_note) +
  my_theme

ggsave("images/5_wage_needed.png", graph5, width = 11, height = 6, bg = "white")


# --- Graph 6 (backup slide): Heatmap of hours of work by year ----------------
annual_hours <- basket_affordability |>
  mutate(year = year(month)) |>
  group_by(province, year) |>
  summarise(hours = mean(minutes_of_work) / 60, .groups = "drop")

graph6 <- ggplot(annual_hours, aes(x = factor(year), y = reorder(province, hours), fill = hours)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%.1f", hours))) +
  scale_fill_distiller(palette = "Oranges", direction = 1) +
  labs(title = "2022 was the hardest year almost everywhere. Alberta got worse every year",
       subtitle = "Hours of minimum wage work to buy the basket, annual average (2019: Sept-Dec; 2026: Jan-Sept)",
       x = NULL, y = NULL, fill = "Hours", caption = sources_note) +
  my_theme

ggsave("images/6_heatmap.png", graph6, width = 11, height = 5.5, bg = "white")