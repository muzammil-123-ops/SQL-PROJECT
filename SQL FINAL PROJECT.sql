create database sql_projectmuzammil;
use sql_projectmuzammil;
show tables;
drop table sales;
CREATE TABLE Sales (
    sale_id VARCHAR(20) PRIMARY KEY,
    sale_date DATE,
    store_id VARCHAR(10),
    product_id VARCHAR(10),
    quantity INT
) ENGINE=InnoDB;
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE
'C:/Users/user/Downloads/archive (8)/sales.csv'

INTO TABLE Sales

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\r\n'

IGNORE 1 LINES

(sale_id, @sale_date, store_id, product_id, quantity)

SET sale_date =
STR_TO_DATE(TRIM(@sale_date), '%d-%m-%Y');
SELECT COUNT(*) AS Total_Records FROM Sales;
SELECT * FROM Sales LIMIT 10;
CREATE TABLE Stores (
    Store_ID VARCHAR(10) PRIMARY KEY,
    Store_Name VARCHAR(150),
    City VARCHAR(100),
    Country VARCHAR(100)
);
LOAD DATA LOCAL INFILE
'C:/Users/user/Downloads/archive (8)/stores.csv'
INTO TABLE Stores
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
CREATE TABLE Categories (
    category_id VARCHAR(10) PRIMARY KEY,
    category_name VARCHAR(100)
);
LOAD DATA LOCAL INFILE
'C:/Users/user/Downloads/archive (8)/category.csv'

INTO TABLE Categories

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\r\n'

IGNORE 1 ROWS;
CREATE TABLE Products (
    Product_ID VARCHAR(10) PRIMARY KEY,
    Product_Name VARCHAR(150),
    Category_ID VARCHAR(10),
    Launch_Date VARCHAR(20),
    Price DECIMAL(10,2)
);
LOAD DATA LOCAL INFILE
'C:/Users/user/Downloads/archive (8)/products.csv'

INTO TABLE Products

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\r\n'

IGNORE 1 ROWS;
CREATE TABLE Claims (
    claim_id VARCHAR(20) PRIMARY KEY,
    claim_date VARCHAR(20),
    sale_id VARCHAR(20),
    repair_status VARCHAR(30)
);
LOAD DATA LOCAL INFILE
'C:/Users/user/Downloads/archive (8)/warranty.csv'

INTO TABLE Claims

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\r\n'

IGNORE 1 ROWS;
select* from sales limit 1000;	
select * from products limit 1000;
select * from warranty;
select * from stores;
select * from categories;

alter table sales add constraint fk_sales foreign key(store_id) references stores(store_ID);
alter table sales add constraint fk_sales foreign key(store_id) references stores(store_ID);

rename table claims to warranty;
 desc sales;
 desc products;
 desc warranty;
 desc Categories;
 desc stores;
 alter table sales add constraint fk_sales foreign key(store_id) references stores(store_ID);
 alter table sales add constraint fk_product foreign key(product_id) references products(product_ID);
alter table products add constraint fk_category foreign key(category_id) references categories(category_ID);
alter table warranty add constraint fk_warranty foreign key(sale_id) references sales(sale_ID);
# DATACLEANING
 #1 DUPLICATE CHECKING
select sale_id,count(*) as duplicatevalue from sales
group by sale_id HAVING COUNT(*) > 1;
select product_id,count(*) as duplicatevalue from products
group by product_id HAVING COUNT(*) > 1;
#2NULL VALUES
SELECT
SUM(sale_id IS NULL) AS null_sale_id,
SUM(sale_date IS NULL) AS null_sale_date,
SUM(store_id IS NULL) AS null_store_id,
SUM(product_id IS NULL) AS null_product_id,
SUM(quantity IS NULL) AS null_quantity
FROM Sales;
SELECT *
FROM Sales
WHERE sale_date IS NULL;
## BUSSINESS ANALYSIS
#1 what is the total sales and revenue?
select sum(s.quantity)as Total_quantity,sum(s.quantity * p.price)as revenue from sales s
join Products p on s.product_id = p.Product_ID;
#There are 5,721,344 units and about $6.17 billion in revenue from 1,040,200 sales records. Yearly sales were flat at about 1.17 million units from 2020 to 2023. 2024 only looks lower because it's incomplete; its daily pace matches 2023.
#2 average product price?
select avg(price) as average_price from products;
#The average is $1,078 and the median is $1,149, with prices from $231 to $1,965. The average price per unit sold is almost the same ($1,078), so buyers show no clear lean toward cheaper or pricier products.
#3which category generates highest revenue?
select c.category_name,sum(s.quantity*p.price) as revenue from sales s
join products p 
on s.product_id=p.product_id
join categories c
on p.category_id=c.category_id
group by c.category_name
order by revenue desc;
#Tablet leads with $953M (15.5%), followed by Accessories ($927M) and Smartphone ($865M). Accessories sells the most units (899,734), but Tablet earns more from fewer units.
#4which store have highest sales quantity?
 select Stores.store_id,stores.store_name,sum(sales.quantity)as total_sales_quantity from sales
 join stores on Sales.store_id=stores.store_ID
 group by stores.store_ID,Stores.Store_Name order by total_sales_quantity DESC ;
#Apple Southland (Australia) leads with 77,795 units, only 8 more than Apple Fukuoka. By revenue, Apple Dubai Mall is first ($84.5M). Stores are very close, so "best store" is a weak distinction.
 #5RANK PRODUCTS BASED ON SALES
 select products.product_name,sum(quantity),rank()over(order by sum(quantity) desc) as ranking from sales 
 join products on sales.product_id =products.product_id group by products.product_id,products.product_name;
 # The lowest is iPhone 12 Pro with 62,772, less than 5% behind the leader. Demand is spread almost evenly.
 #6HOW MANY WARRANTY ARE CLAIMED?
 select count(claim_id) as total_claimed from warranty ;
 #There are 30,000 claims, about 2.9 per 100 sales records. Statuses are split about evenly, and 50.6% are still open (Pending or In Progress).
 #7Which products have sold more than the average product sales quantity?
 with product as(select product_id,sum(quantity) as totalquantity from sales
 group by product_id) 
 select* from product where totalquantity >(select avg(totalquantity)from product);
#44 of 89 products beat the average of 64,285 units, and together they make up about half of all units. In your CTE, check that you total quantity per product before averaging. Comparing product totals with the average per sale (5.5) would make every product pass.
 #8 CATEGORIZE PRODUCTS BASED ON PRICE?
 #product prize greater than 900="expensive"
 #product price greter than  500="affordable"
 #product price below 500="cheaper"
 select product_id,product_name,
        case when price>=900 then "expensive"
        when price>=500 then "affordable"
        else "cheaper"
        end as categorizing from products;

# 
#9 CLASSIFIED PRODUCTS BASED ON QUANTITY
  #quantity higher than 5="high"
  #quantity lower than 5="low"
  select product_id,quantity,
  if (quantity>=5,"HIGH","LOW")as sales_status from sales;
#10WHICH PRODUCT NEVER BEEN SOLD?
select*from products p
where NOT EXISTS(select 1 from sales s where s.product_id=p.product_id);
#All 89 products have at least one sale, so an empty result from NOT EXISTS is correct.

#Recommendation:
#1.Work through the open warranty claims. About half (15,177) are Pending or In Progress. Break them down by age and store to find where they're stuck, and review why roughly a quarter of all claims are Rejected.
#2.Plan around revenue as well as units. Tablets bring in the most money while Accessories sell the most units, so set separate goals for each. For example, try bundling accessories with tablet purchases, and test it in a few stores first, since this data doesn't show which items are bought togeth;
select sales.product_id ,products.product_id from sales join products on sales.product_id=products.product_id; 