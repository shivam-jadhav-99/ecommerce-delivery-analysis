# E-commerce Delivery and Customer Satisfaction

**How much do late deliveries hurt reviews, and where should the marketplace act first?**

Tools: Python (Pandas, statsmodels), MySQL (8 related tables), Power BI

## Key findings

- 6.8% of 96,470 delivered orders arrived late.
- 62% of late orders get a 1-2 star review, against 9% of on-time orders. The link holds after controlling for price, freight, category and state.
- Rio de Janeiro has 13% of orders but 23% of late deliveries.
- 52 sellers handle 4% of orders but cause 11% of late deliveries.

![Reviews by delay](images/reviews_by_delay.png)
![Late rate by month](images/late_rate_by_month.png)

## How it works

8 CSV files > MySQL tables with primary and foreign keys > one row per order (`delivered_orders`, 7 tables joined) > SQL questions and Python regression > Power BI

Items and reviews are reduced to one row per order before joining, so revenue is not double counted.

## Run it

You need Python 3.10+ and MySQL 8.

```
pip install -r requirements.txt
set MYSQL_USER=root
set MYSQL_PASSWORD=your_password
python python/01_load_to_mysql.py
jupyter notebook python/02_analysis.ipynb
```

(On Mac or Linux use `export` instead of `set`.) The first script downloads the raw data, creates the database `olist_db`, and builds the tables. Run `sql/03_business_questions.sql` in MySQL Workbench to see the business questions in SQL.

## Open the Power BI dashboard

1. Double-click `powerbi/EcommerceDelivery.pbip` (Power BI Desktop, free, Windows).
2. Go to **Home > Transform data > Edit parameters** and set `DataFolder` to the full path of this project's `powerbi/data` folder, for example `C:\data-analyst-portfolio\03-ecommerce-delivery-analysis\powerbi\data`.
3. Click **Apply changes** or **Refresh**. Then compare the cards with these values:

| Card | Expected |
|---|---|
| Orders | 96,470 |
| Late Rate | 6.8% |
| Avg Review | 4.16 |
| Avg Delivery Days | 12.5 |
| Problem Sellers | 52 |
| Low Review Rate | 12.8% |

## Data

[Olist public dataset](https://github.com/olist/work-at-olist-data), real anonymised orders from a Brazilian marketplace, 2016 to 2018. The same data on [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) is licensed CC BY-NC-SA 4.0.
