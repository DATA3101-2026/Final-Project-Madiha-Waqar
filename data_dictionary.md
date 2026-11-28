# Data Dictionary

Both files are created by the cleaning script from the raw files in `data/raw/`.

`data/clean/basket_prices.csv`

One row per province, product and month. 8,500 rows (10 provinces x 10 products x 85 months).

| Variable | Description | Type | Units | Permitted values / range | Missing |
|---------|--------------------|---------|------------|-----------------|------------|
| `province` | The province the price is from. Names are written out in full (for example, "Prince Edward Island", not "PEI") so they match the minimum wage file. | character | none | Alberta, British Columbia, Manitoba, New Brunswick, Newfoundland and Labrador, Nova Scotia, Ontario, Prince Edward Island, Quebec, Saskatchewan | None |
| `product` | The grocery item and its size, using StatCan's exact name. The footnote numbers StatCan adds to the end of each name were removed (for example, "Milk, 2 litres 5" became "Milk, 2 litres"). | character | none | The 10 basket items: Milk, 2 litres; Eggs, 1 dozen; White bread, 675 grams; White rice, 2 kilograms; Chicken breasts, per kilogram; Canned beans and lentils, 540 millilitres; Potatoes, 4.54 kilograms; Carrots, 1.36 kilograms; Onions, 1.36 kilograms; Apples, per kilogram | None |
| `month` | The month the price is for. Each month is stored as its first day, so September 2019 is 2019-09-01. | date | YYYY-MM-DD | 2019-09-01 to 2026-09-01 (85 months) | None |
| `price_cad` | The average price StatCan calculated from grocery store sales records. | numeric | Canadian dollars | 1.14 to 18.65 | None |

`data/clean/basket_affordability.csv`

One row per province and month. 850 rows (10 provinces x 85 months).

| Variable | Description | Type | Units | Permitted values / range | Missing |
|------------|---------------|------------|------------|------------|------------|
| `province` | Canadian province. | character | none | Same 10 provinces as above | None |
| `month` | Month, stored as the first day of the month. | date | YYYY-MM-DD | 2019-09-01 to 2026-09-01 | None |
| `basket_cost_cad` | The total price of the basket: one of each of the 10 items, in that province and month. It is the sum of the 10 `price_cad` values. | numeric | Canadian dollars | 40.92 to 68.67 | None |
| `effective_date` | The date the minimum wage in `wage` started. It is the latest wage change on or before that month (for example, for Ontario in March 2024, the \$16.55 wage that started on 2023-10-01). | date | YYYY-MM-DD | 2018-01-01 to 2026-06-01 | None |
| `wage` | The general minimum wage per hour in that province for that month. Student and other special rates are not included. Four values were corrected using provincial government websites (see README). | numeric | Canadian dollars per hour | 11.06 to 18.25 | None |
| `minutes_of_work` | How many minutes a minimum wage worker must work, before tax, to pay for the basket. Calculated as basket cost/ hourly wage \* 60 rounded to 1 decimal. | numeric | minutes | 175.4 to 304.5 | None |
