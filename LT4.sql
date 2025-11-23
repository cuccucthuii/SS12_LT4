CREATE TABLE products
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(50),
    price      numeric(10, 2),
    stock      INT
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    product_id   INT REFERENCES products (product_id),
    quantity     INT,
    total_amount NUMERIC
);

INSERT INTO products (name, price, stock)
VALUES ('Laptop Gaming X', 25000.00, 15),
       ('Chuot Khong Day', 350.50, 80),
       ('Man Hinh 27-inch', 7800.00, 30),
       ('Webcam Full HD', 550.00, 120),
       ('Ổ Cứng SSD 1TB', 1200.00, 45);

INSERT INTO orders (product_id, quantity, total_amount)
VALUES (1, 1, 25000.00), -- 1 * 25000.00
       (2, 3, 1051.50),  -- 3 * 350.50
       (3, 2, 15600.00), -- 2 * 7800.00
       (4, 5, 2750.00),  -- 5 * 550.00
       (5, 1, 1200.00); -- 1 * 1200.00

create or replace function fn_total_amount()
    returns trigger
    language plpgsql
as
$$
declare
    product_price NUMERIC(10, 2);
BEGIN
    SELECT price
    INTO product_price
    FROM products
    WHERE product_id = NEW.product_id;

    IF product_price IS NULL THEN
        RAISE EXCEPTION 'Lỗi: Không tìm thấy sản phẩm';
    END IF;

    NEW.total_amount := NEW.quantity * product_price;

    RETURN NEW;
end;
$$;

create trigger tg_total_amount before insert on orders
    for each row
    execute function fn_total_amount();

insert into orders(product_id, quantity)
values (1,2);

select * from orders;