-- Relational schema for the Olist marketplace (8 linked tables)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_reviews, order_payments, order_items, orders, products, sellers, customers, category_translation;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE customers (
    customer_id        CHAR(32) PRIMARY KEY,
    customer_unique_id CHAR(32) NOT NULL,
    customer_city      VARCHAR(60),
    customer_state     CHAR(2)
);

CREATE TABLE sellers (
    seller_id    CHAR(32) PRIMARY KEY,
    seller_city  VARCHAR(60),
    seller_state CHAR(2)
);

CREATE TABLE category_translation (
    product_category_name VARCHAR(80) PRIMARY KEY,
    category_english      VARCHAR(80)
);

CREATE TABLE products (
    product_id            CHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(80),
    product_weight_g      INT
);

CREATE TABLE orders (
    order_id               CHAR(32) PRIMARY KEY,
    customer_id            CHAR(32) NOT NULL,
    order_status           VARCHAR(20),
    purchased_at           DATETIME,
    approved_at            DATETIME,
    shipped_at             DATETIME,
    delivered_at           DATETIME,
    estimated_delivery_at  DATETIME,
    INDEX (purchased_at),
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE order_items (
    order_id      CHAR(32),
    order_item_id INT,
    product_id    CHAR(32),
    seller_id     CHAR(32),
    price         DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id),
    FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id)
);

CREATE TABLE order_payments (
    order_id             CHAR(32),
    payment_sequential   INT,
    payment_type         VARCHAR(20),
    payment_installments INT,
    payment_value        DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

CREATE TABLE order_reviews (
    review_id    CHAR(32),
    order_id     CHAR(32),
    review_score TINYINT,
    answered_at  DATETIME,
    PRIMARY KEY (review_id, order_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);
