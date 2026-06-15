CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          name VARCHAR(50) NOT NULL,
                          price NUMERIC(10,2) NOT NULL,
                          stock INT NOT NULL
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        product_id INT REFERENCES products(product_id),
                        quantity INT NOT NULL,
                        total_amount NUMERIC(10,2)
);

CREATE TABLE order_log (
                           log_id SERIAL PRIMARY KEY,
                           order_id INT,
                           action_time TIMESTAMP
);

INSERT INTO products (name, price, stock) VALUES
('Laptop', 999.99, 10),
('Smartphone', 499.99, 20),
('Headphones', 199.99, 30);

BEGIN;
DO
$$
    DECLARE
        v_stock INT;
        v_order_id INT;
    BEGIN
        SELECT stock INTO v_stock FROM products WHERE product_id = 1;

        IF v_stock < 10 THEN
            RAISE EXCEPTION 'Not enough stock for product_id 1';
        END IF;

        UPDATE products SET stock = stock - 10 WHERE product_id = 1;
        INSERT INTO orders (product_id, quantity, total_amount) VALUES (1, 10, 999.99 * 10)
        RETURNING order_id INTO v_order_id;

        INSERT INTO order_log (order_id, action_time) VALUES (v_order_id, NOW());

        EXCEPTION
            WHEN OTHERS THEN
                RAISE EXCEPTION 'Transaction failed: %', SQLERRM;
    END;
$$;
COMMIT;

SELECT * FROM products;
select * from orders;
SELECT * FROM order_log;

