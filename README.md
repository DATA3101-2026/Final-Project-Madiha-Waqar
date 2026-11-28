------------------------------------------------------------------------

editor_options: markdown: wrap: 72 ---

## The Price of a Meal: Grocery Affordability for Minimum Wage Workers in Canada Since COVID-19

Madiha Waqar

## Purpose

This project explores whether minimum wages have kept up with rising grocery prices since COVID19 and how grocery affordability has changed across Canada's 10 provinces. It examines how many minutes a minimum wage worker would need to work to afford a selected basket of ten grocery items, this information may be useful to policymakers, food security organizations, minimum-wage workers, and students. This question matters because in 2024 approximately 9.8 million Canadians (24% of the population) lived in households that experienced some form of food insecurity (Statistics Canada *Canadian Income Survey, 2024*).

## How to run

1.  Clone this repository.
2.  Open the `.Rproj` file in RStudio, so the working directory is the project folder.
3.  Install the packages if needed: install.packages("tidyverse") and install.packages("lubridate")
4.  Run Final_Project.R

The script reads the raw files in data/raw/ and writes two clean files to data/clean/, and saves six graphs to images/. It creates data/clean/ and figures/ if they do not exist.

The script prints "parsing issues" warnings when it reads the StatCan files. These are expected as the footnote lines at the bottom of each file have fewer columns and the script removes them.

## Folder structure

```         
[project folder]/
├── data/
│   ├── raw/            10 StatCan price files (one per province) + wages_general-2.csv
│   └── clean/          basket_prices.csv, basket_affordability.csv
├── figures/            6 graphs (PNG)
├── Final_Project.R     cleaning + graphs
├── data_dictionary.md
├── AI-LOG.md
└── README.md
```

## Sources

| Source | Producer | Licence | Used for |
|------------------|------------------|------------------|------------------|
| Monthly average retail prices for selected products: Food, Table 18-10-0245-02 | Statistics Canada | Statistics Canada Open Licence | Grocery prices, Sept 2019 to Sept 2026 |
| Historical minimum wage rates in Canada (`wages_general-2.csv`) | Employment and Social Development Canada | Open Government Licence Canada | Minimum wage by province |
| Provincial minimum wage pages (BC, Ontario, Manitoba, Saskatchewan) | Provincial governments | Public government web pages | Corrections to the wage file |

Links:

- StatCan table: <https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1810024502>
- ESDC wage dataset: <https://open.canada.ca/data/en/dataset/390ee890-59bb-4f34-a37c-9732781ef8a0> -
- BC: <https://www2.gov.bc.ca/gov/content/employment-business/employment-standards-advice/employment-standards/wages/minimum-wage> -
- Ontario: <https://www.ontario.ca/document/your-guide-employment-standards-act-0/minimum-wage> -
- Manitoba: <https://gov.mb.ca/labour/standards/history-min.html> -
- Saskatchewan: <https://www.saskatchewan.ca/government/news-and-media/2026/june/29/protecting-jobs-and-increasing-workers-wages>

While cleaning the historical minimum wage dataset, I found several records that needed to be corrected or added:

- **British Columbia:** The \$17.85 minimum wage was incorrectly dated June 1, 2026, even though the dataset also listed \$18.25 for that date. The provincial government lists \$17.85 as the minimum wage starting June 1, 2025. I removed the incorrectly dated record and added the correct date

- **Ontario:** The increase to \$16.55 per hour effective October 1, 2023, was missing from the original dataset so I added it.

- **Manitoba:** The increase to \$15.30 per hour effective October 1, 2023 was missing so i added that too.

- **Saskatchewan:** The increase to \$15.70 per hour October 1, 2026 was missing. I added it for completeness, although it falls after the grocery price data ends in September 2026 and therefore doesnt really affect the results.

These changes were made directly in the R script rather than by editing the original wage file. The corrections are based on the provincial government sources listed above.

The grocery price files were also checked for missing values. None of the ten selected basket items had missing prices in the provinces and months used in the analysis. The only missing product found was milk (4 litres) in Newfoundland and Labrador, which was not one of the selected basket items.

The analysis focuses on 1- grocery products that provide a consistent way to compare food prices across provinces and over time:

- Milk, 2 litres
- Eggs, 1 dozen
- White bread, 675 grams
- White rice, 2 kilograms
- Chicken breasts, per kilogram
- Canned beans and lentils, 540 millilitres
- Potatoes, 4.54 kilograms
- Carrots, 1.36 kilograms
- Onions, 1.36 kilograms
- Apples, per kilogram

One of each product is included in the basket. The basket is intended as a simple comparison tool, not a complete grocery list or a measure of everything a household needs to eat. The analysis includes the 10 Canadian provinces because the project focuses on comparing provincial grocery prices and minimum wages. The territories were not included.

For each month, the minimum wage used is the wage that was in effect on the first day of that month. When a province had multiple minimum wage changes over the study period, the script matches each month with the most recent wage change that had already taken effect. When the graphs show a Canada-wide result, it represents a simple average of the ten provincial results. Each province is given equal weight rather than being weighted by population.

## What the graphs show

1.  `1_wages_vs_groceries.png`

    Grocery prices increased faster than minimum wages during 2022 and 2023, before wages began to catch up. The most difficult point was July 2022, when a minimum-wage worker would have needed approximately 268 minutes of work to afford the selected basket.

2.  `2_item_price_increase.png`

    The selected grocery basket increased in price by \$12.98, or approximately 27%, over the period studied. Chicken contributed the largest dollar increase at \$3.34, while eggs had one of the largest percentage increases, rising by approximately 41%.

3.  `3_wage_vs_price_by_province.png`

    Minimum wages increased faster than the selected grocery prices in seven of the ten provinces. British Columbia's wage and grocery price increases were approximately even, while Ontario's wage growth fell slightly behind grocery price growth. Alberta had no increase in its minimum wage over the period measured.

4.  `4_change_in_minutes.png`

    The change in the number of minutes needed to afford the basket varied across provinces. Alberta experienced the largest increase, at approximately 53 additional minutes, while Ontario increased by about six minutes. Newfoundland and Labrador improved by approximately 33 minutes, meaning fewer minutes of work were needed.

5.  `5_wage_needed.png`

    This graph estimates the hourly minimum wage that would have been needed to maintain the same grocery affordability as before COVID-19. In Alberta, the required wage would have been approximately \$18.80 per hour, compared with the actual minimum wage of \$15 per hour.

6.  `6_heatmap.png`

    The heatmap shows how the number of minutes required to afford the basket changed across provinces and years. For most provinces, 2022 was the most difficult year in the analysis. Alberta stands out because grocery affordability became worse each year over the period.

## Limitations

There are several limitations to keep in mind when interpreting these results:

- The most important one is that **the basket is limited:** The analysis includes only 10 selected grocery products, with one of each item. It does not represent a complete or nutritionally balanced diet and does not account for the different quantities households may need. It also excludes other living expenses such as rent, transportation, and taxes.

- **Other grocery products may have increased more:** The selected basket does not capture every change in food prices. Some products outside the basket experienced much larger increases, including beef (up to approximately 94%) and infant formula (almost 75%).

- **The pre-COVID comparison period is short:** The baseline covers only September 2019 to February 2020, which is six months and includes a relatively cheaper season for some grocery products.

- Grocery prices can vary significantly between urban, rural, and northern communities. Provincial averages cannot show the full experience of people living in remote areas. The territories are also excluded.

- **Minimum wage does not equal household income:** Not everyone works the same number of hours or earns exactly the minimum wage. Taxes, employment benefits, working hours, and other sources of income can all affect how much money a person actually has available for groceries.

- In January 2024, Statistics Canada started collecting prices from more stores. The basket's price only rose 1.3% that month, so this change does not seem to affect the overall trend.

These results should therefore be understood as a comparison of selected grocery prices and minimum wages, rather than a complete measurement of household food security or cost of living.

## Ethics statement

These results could be misused if the limitations are left out. For example, someone might say "minimum wages kept up with grocery prices" to argue against raising the minimum wage. That would ignore rent and other living costs, the fact that every household is different, and the fact that about 1 in 4 Canadians lived in a food-insecure household in 2024. Some groups are also not well represented here. This includes people in the territories, rural and northern communities, people on fixed incomes, students paid student wages, and families who buy items like infant formula.

The data does not include any personal information. It uses provincial average grocery prices and minimum wage laws, not information about individual people. These results should be used to start discussion and further research, not to make assumptions about any one person's finances.

## Use of AI

I used Claude in this project, and every use is listed in the AI log. It helped me write the cleaning function, graph code and also with data directory. I ran and checked all the code, I picked the grocery items, explained what data I wanted to analyse and what graphs I needed, and wrote the explanations, limitations and ethics statement myself.

## Licence and attribution

Contains information from Statistics Canada, reproduced and adapted under the Statistics Canada Open Licence. This does not constitute an endorsement by Statistics Canada of this product. Contains information licensed under the Open Government Licence - Canada.

Anyone can reuse the clean data and graphs in this project, as long as they credit Statistics Canada and the Government of Canada using the statements above.
