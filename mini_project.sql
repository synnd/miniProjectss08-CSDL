CREATE DATABASE session_08;
USE session_08;

-- 1. Bảng Khách hàng
CREATE TABLE customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender INT, -- 1: Male, 0: Female
    birth_date DATE
);

-- 2. Bảng Danh mục
CREATE TABLE category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

-- 3. Bảng Sản phẩm
CREATE TABLE product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    UNIQUE(product_name, category_id),
    FOREIGN KEY (category_id) REFERENCES category(category_id)
);

-- 4. Bảng Đơn hàng 
CREATE TABLE order_info (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);

-- 5. Bảng Chi tiết đơn hàng
CREATE TABLE order_detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES order_Info(order_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

INSERT INTO category (category_name) VALUES 
('Điện tử'), 
('Thời trang'), 
('Gia dụng'), 
('Thể thao'), 
('Sách');
INSERT INTO customer (full_name, email, gender, birth_date) VALUES 
('Nguyễn Ngọc Anh', 'ngocanh.it@email.com', 0, '2005-02-17'),
('Lê Hoàng Nam', 'namle@email.com', 1, '2002-10-12'),
('Trần Thị Thanh', 'thanhtran@email.com', 0, '1998-05-20'),
('Phạm Minh Đức', 'ducpham@email.com', 1, '2006-12-01'),
('Vũ Hải Yến', 'yenhai@email.com', 0, '2004-08-15');
INSERT INTO product (product_name, price, category_id) VALUES 
('iPhone 15 Pro', 28000000, 1),
('MacBook Air M2', 25000000, 1),
('Áo Khoác Nike', 1500000, 4),
('Bàn Ủi Philips', 800000, 3),
('Sách SQL Cơ Bản', 150000, 5);
INSERT INTO order_info (customer_id, order_date) VALUES 
(1, '2026-04-20 10:30:00'),
(2, '2026-04-21 14:15:00'),
(3, '2026-04-22 09:00:00'),
(1, '2026-04-23 16:45:00'),
(5, '2026-04-23 08:20:00');
INSERT INTO order_detail (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 28000000), -- Đơn 1 mua iPhone
(1, 3, 2, 1500000),  -- Đơn 1 mua thêm 2 Áo Nike
(2, 2, 1, 25000000), -- Đơn 2 mua MacBook
(3, 5, 3, 150000),   -- Đơn 3 mua 3 cuốn sách
(4, 4, 1, 800000);   -- Đơn 4 mua bàn ủi


-- Phan 3
update product  
set price = 29000000
where category_id =1;
update customer
set email = 'ngocanhnnew.it@email.com'
where customer_id =1;
-- phan 4
delete from order_detail
where order_id=1 and product_id=2;

-- phan 5 : truy van
-- 1 lay danh sach khach hang
select full_name 'Họ tên' , email 'Email',
	case 
		when gender = 1 then 'Nam'
        else 'Nữ'
	end Gender
from customer;

-- 2 :  lây 3 khách hàng trẻ tuổi nhất
select full_name , timestampdiff(year,birth_date,now()) 'Tuổi' 
from customer
order by timestampdiff(year,birth_date,now())
limit 3;
-- hien thi don hang kem ten khach hang
select *from customer c
inner join order_info o
on c.customer_id = o.customer_id;

-- Đếm số lượng sản phẩm theo từng danh mục.
-- Sử dụng GROUP BY và HAVING để chỉ hiển thị các danh mục có từ 2 sản phẩm trở lên.
select c.category_name, count(p.category_id) 'Quantity'
from product p 
inner join category c 
on p.category_id = c.category_id
group by p.category_id
having  count(p.category_id)>=2;

-- (Scalar Subquery) Lấy danh sách các sản phẩm có 
-- giá lớn hơn giá trị trung bình (AVG) của tất cả các sản phẩm trong cửa hàng

select *from product
where price> (select avg(price) from product);

-- (Column Subquery) Lấy danh sách thông tin các khách hàng chưa từng đặt bất kỳ đơn hàng nào 
-- (Sử dụng toán tử NOT IN kết hợp truy vấn lồng)

select *from customer c
where c.customer_id not in (
	select o.customer_id
    from order_info o
);

-- (Subquery với hàm tổng hợp) Tìm các phòng ban/danh mục 
-- có tổng doanh thu lớn hơn 120% doanh thu trung bình của toàn bộ cửa hàng.
select  c.category_name, SUM(od.quantity * od.unit_price) AS revenue
from order_detail od
join product p on od.product_id = p.product_id
join category c on p.category_id = c.category_id
group by c.category_id
having revenue > (
    select avg(total_revenue) * 1.2
    from (
        select SUM(od.quantity * od.unit_price) AS total_revenue
        from order_detail od
        join product p ON od.product_id = p.product_id
        group by p.category_id
    ) t
);
-- (Correlated Subquery) Lấy danh sách các sản phẩm có giá đắt nhất trong từng danh mục
-- (Truy vấn con tham chiếu đến outer query).

select *from product p1
where price = (select max(price) from product p2 where p1.category_id = p2.category_id);

-- (Truy vấn lồng nhiều cấp) Tìm họ tên của các khách hàng VIP đã từng mua sản phẩm thuộc danh mục 'Điện tử' (Sử dụng truy vấn lồng từ 3 cấp trở lên 
-- thông qua các bảng Customer, Order, Order_Detail, Product, Category).
    
SELECT full_name 'Khách hàng vip'
FROM customer
WHERE customer_id IN (
    SELECT customer_id
    FROM order_info
    WHERE order_id IN (
        SELECT order_id
        FROM order_detail
        WHERE product_id IN (
            SELECT product_id
            FROM product
            WHERE category_id = (
                SELECT category_id
                FROM category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);

