"""Download the Olist marketplace data, load 8 tables into MySQL and build the order table."""
import pandas as pd

from db import create_database, download, engine, run_sql_file

BASE = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"


def read(name, usecols, rename=None, dates=None):
    filename = "product_category_name_translation.csv" if name == "category_translation" \
        else f"olist_{name}_dataset.csv"
    df = pd.read_csv(download(BASE + filename, filename), encoding="utf-8-sig",
                     usecols=usecols, parse_dates=dates)
    return df[usecols].rename(columns=rename or {})


tables = {
    "customers": read("customers", ["customer_id", "customer_unique_id", "customer_city", "customer_state"]),
    "sellers": read("sellers", ["seller_id", "seller_city", "seller_state"]),
    "category_translation": read(
        "category_translation", ["product_category_name", "product_category_name_english"],
        {"product_category_name_english": "category_english"}),
    "products": read("products", ["product_id", "product_category_name", "product_weight_g"]),
    "orders": read(
        "orders",
        ["order_id", "customer_id", "order_status", "order_purchase_timestamp", "order_approved_at",
         "order_delivered_carrier_date", "order_delivered_customer_date", "order_estimated_delivery_date"],
        {"order_purchase_timestamp": "purchased_at", "order_approved_at": "approved_at",
         "order_delivered_carrier_date": "shipped_at", "order_delivered_customer_date": "delivered_at",
         "order_estimated_delivery_date": "estimated_delivery_at"},
        ["order_purchase_timestamp", "order_approved_at", "order_delivered_carrier_date",
         "order_delivered_customer_date", "order_estimated_delivery_date"]),
    "order_items": read("order_items", ["order_id", "order_item_id", "product_id", "seller_id",
                                        "price", "freight_value"]),
    "order_payments": read("order_payments", ["order_id", "payment_sequential", "payment_type",
                                              "payment_installments", "payment_value"]),
    "order_reviews": read("order_reviews", ["review_id", "order_id", "review_score", "review_answer_timestamp"],
                          {"review_answer_timestamp": "answered_at"}, ["review_answer_timestamp"]),
}

create_database()
run_sql_file("01_schema.sql")
for name, df in tables.items():          # parents first, so foreign keys are satisfied
    df.to_sql(name, engine(), if_exists="append", index=False, chunksize=5000, method="multi")
    print(f"{name:<22}{len(df):>9,} rows")
run_sql_file("02_views.sql")
