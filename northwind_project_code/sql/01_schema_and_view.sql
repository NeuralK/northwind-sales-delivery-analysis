CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id VARCHAR(16),
    employee_id INT,
    order_date DATE,
    required_date DATE,
    shipped_date DATE,
    ship_city VARCHAR(64),
    ship_region VARCHAR(64),
    ship_postal_code VARCHAR(32),
    ship_country VARCHAR(64)
);

CREATE TABLE IF NOT EXISTS order_details (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(5, 4) NOT NULL DEFAULT 0,
    net_revenue DECIMAL(12, 2) GENERATED ALWAYS AS (
        ROUND(unit_price * quantity * (1 - discount), 2)
    ) STORED,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_details_orders FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE OR REPLACE VIEW vw_sales_analysis AS
SELECT
    o.order_id,
    o.customer_id,
    o.ship_country,
    o.order_date,
    o.required_date,
    o.shipped_date,
    od.product_id,
    od.unit_price,
    od.quantity,
    od.discount,
    ROUND(od.unit_price * od.quantity, 2) AS gross_revenue,
    ROUND(od.unit_price * od.quantity * od.discount, 2) AS discount_amount,
    od.net_revenue,
    CASE
        WHEN o.shipped_date IS NULL THEN 'Pending'
        WHEN o.shipped_date <= o.required_date THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    CASE
        WHEN o.shipped_date IS NOT NULL AND o.shipped_date > o.required_date
            THEN DATEDIFF(o.shipped_date, o.required_date)
        ELSE 0
    END AS delay_days
FROM orders o
JOIN order_details od ON od.order_id = o.order_id;
