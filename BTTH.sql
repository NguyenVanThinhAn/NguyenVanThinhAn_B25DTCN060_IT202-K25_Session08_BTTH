DROP DATABASE test;
CREATE DATABASE test;

USE test;

CREATE TABLE Customer(
	id int primary key,
    fullname varchar(255) not null,
    email varchar(255) UNIQUE,
    gender int default 0 check(gender <= 1 and gender >= 0),
    dob DATETIME default current_timestamp
);

CREATE TABLE Category(
	id int primary key,
    name varchar(255) not null
);

CREATE TABLE Product(
	id int primary key,
    name varchar(255),
    price decimal check(price >= 0),
    CategoryID int,
    FOREIGN KEY(CategoryID) REFERENCES Category(id)
);

CREATE TABLE `Order`(
	id int primary key,
    customerID int,
	order_date DATETIME default current_timestamp,
    FOREIGN KEY (customerID) REFERENCES Customer(id)
);

CREATE TABLE Order_Detail(
	id int primary key,
    productID int,
    quantity int default 1 check(quantity >= 1),
    bill decimal check(bill >= 0),
    FOREIGN KEY(productID) REFERENCES Product(id)
);


INSERT INTO Customer
VALUES
(1,"Nguyen Van A" ,"nguyenA@gmail.com",1,"2021-07-10"), -- id, fullname, email, gender, date of birth
(2,"Nguyen Van B" ,"nguyenB@gmail.com",1,"2007-10-17"),
(3,"Nguyen Thi C" ,"nguyenC@gmail.com",0,"2020-10-09"),
(4,"Nguyen Van D" ,"nguyenD@gmail.com",1,"2020-07-12"),
(5,"Nguyen Thi E" ,"nguyenE@gmail.com",0,"2020-10-3"),
(6,"Nguyen Thi F" ,"nguyenF@gmail.com",0,"2020-10-3");

INSERT INTO Category
VALUES
(1,"Trái cây"), -- id, categoryName
(2,"Điện tử"),
(3,"Điện thoại"),
(4,"Rau củ"),
(5,"Thịt");

INSERT INTO Product
VALUES
(1,"Táo",5000,1), -- id, productName, price, categoryID
(2,"Asus zenbook 14",130000,2),
(3,"Google Pixel 10",100000,3),
(4,"Rau muống",10000,4),
(5,"Thịt bò",10000,5),
(6,"Thịt gà",10000,5);

INSERT INTO `Order`
VALUES
(1,1,null), -- id, customerID, date
(2,2,null),
(3,3,null),
(4,4,null),
(5,5,null),
(6,5,null);

INSERT INTO Order_Detail
VALUES
(1,1,4,20000), -- id, productID, quantity, bill
(2,2,10,1300000),
(3,3,1,100000),
(4,4,100,1000000),
(5,5,10,100000);

-- UPDATE
UPDATE Product SET price = '50000' WHERE id = 1;
UPDATE Customer SET email = 'nguyenAC@gmail.com' WHERE id = 1;
-- DELETE
DELETE FROM `Order` WHERE id = 6;

-- Lấy danh sách khách hàng gồm họ tên, email và sử dụng câu lệnh CASE để hiển thị giới tính dưới dạng văn bản ('Nam' hoặc 'Nữ'). Sử dụng AS để đặt lại tên cột.

SELECT fullname as "Họ tên", email as "Email",
	CASE
		WHEN gender = 0 THEN "Nữ"
        ELSE "Nam"
	END as "Giới tính"
FROM Customer;

-- Lấy thông tin 3 khách hàng trẻ tuổi nhất: Sử dụng hàm YEAR() và NOW() để tính tuổi, kết hợp mệnh đề ORDER BY và LIMIT.
SELECT fullname as "Họ tên", email as "Email",YEAR(NOW()) - YEAR(dob) AS "Tuổi",
	CASE
		WHEN gender = 0 THEN "Nữ"
        ELSE "Nam"
	END as "Giới tính"
FROM Customer
ORDER BY dob DESC
LIMIT 3;

-- Hiển thị danh sách tất cả các đơn hàng kèm theo tên khách hàng tương ứng (Sử dụng INNER JOIN).
SELECT ord.id as "ID đơn hàng",
	CASE
		WHEN cus.id = ord.customerID THEN cus.fullname
	END as "Họ tên người đặt"
FROM `Order` ord
JOIN Customer cus ON ord.id = cus.id;

-- Đếm số lượng sản phẩm theo từng danh mục. Sử dụng GROUP BY và HAVING để chỉ hiển thị các danh mục có từ 2 sản phẩm trở lên.
SELECT cat.id, cat.name, COUNT(CASE WHEN pro.CategoryID = cat.id THEN 1 END) as "Số lượng sản phẩm"
FROM Product pro
JOIN Category cat ON pro.CategoryID = cat.id
GROUP BY cat.id;

-- (Scalar Subquery) Lấy danh sách các sản phẩm có giá lớn hơn giá trị trung bình (AVG) của tất cả các sản phẩm trong cửa hàng.
SELECT *
FROM Product pro
WHERE pro.price > (
	SELECT AVG(pro2.price)
    FROM Product pro2
);

-- (Column Subquery) Lấy danh sách thông tin các khách hàng chưa từng đặt bất kỳ đơn hàng nào (Sử dụng toán tử NOT IN kết hợp truy vấn lồng).
SELECT *
FROM Customer cus
WHERE cus.id NOT IN (
	SELECT ord.customerID
    FROM `Order` ord
);

-- (Subquery với hàm tổng hợp) Tìm các phòng ban/danh mục có tổng doanh thu lớn hơn 120% doanh thu trung bình của toàn bộ cửa hàng.
SELECT cat.id, cat.name, SUM(CASE WHEN pro.CategoryID = cat.id THEN pro.price * ordd.quantity END) as "Tổng doanh thu"
FROM Product pro
JOIN Category cat ON pro.CategoryID = cat.id
JOIN Order_Detail ordd ON ordd.productID = pro.id
GROUP BY cat.id
HAVING SUM(pro.price * ordd.quantity) > (
    SELECT AVG(total_price)
    FROM (
		SELECT SUM(pro2.price * ordd2.quantity) as total_price
        FROM Product pro2
        JOIN Order_Detail ordd2 ON ordd2.productID = pro2.id
        GROUP BY pro2.CategoryID
    )a
) * 1.2
ORDER BY SUM(CASE WHEN pro.CategoryID = cat.id THEN pro.price END) DESC;

-- (Correlated Subquery) Lấy danh sách các sản phẩm có giá đắt nhất trong từng danh mục (Truy vấn con tham chiếu đến outer query).
SELECT cat.id, cat.name, MAX(CASE WHEN pro.CategoryID = cat.id THEN pro.price END) as "Product cao nhất"
FROM Product pro
JOIN Category cat ON pro.CategoryID = cat.id
GROUP BY cat.id
ORDER BY SUM(CASE WHEN pro.CategoryID = cat.id THEN pro.price END) DESC;


-- (Truy vấn lồng nhiều cấp) Tìm họ tên của các khách hàng VIP đã từng mua sản phẩm thuộc danh mục 'Điện tử' (Sử dụng truy vấn lồng từ 3 cấp trở lên thông qua các bảng Customer, Order, Order_Detail, Product, Category).
SELECT cus.fullname
FROM Customer cus
WHERE cus.id IN (
	SELECT ord.id
    FROM `Order` ord
	WHERE ord.id in (
		SELECT ordd.id
        FROM Order_Detail ordd
        WHERE ordd.productID IN (
			SELECT pro.id
            FROM Product pro
            WHERE pro.CategoryID = (
				SELECT cat.id
                FROM Category cat
                WHERE cat.name = "Điện tử"
            )
        )
    )
)