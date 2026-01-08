##QUESTION NUMBER 6 
CREATE DATABASE ECommerceDB;
USE ECommerceDB;

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE
); -- [cite: 33, 34, 35, 36]

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL UNIQUE,
    CategoryID INT,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
); -- [cite: 37, 38, 39, 40, 41, 42]


INSERT INTO Categories VALUES (1, 'Electronics'), (2, 'Books');
INSERT INTO Products VALUES (101, 'Laptop Pro', 1, 1200.00, 50); 

##Question 7 : Generate a report showing CustomerName, Email, and the
-- TotalNumberofOrders for each customer. Include customers who have not placed
-- any orders, in which case their TotalNumberofOrders should be 0. Order the results
-- by CustomerName.

SELECT c.CustomerName, c.Email, COUNT(o.OrderID) AS TotalNumberofOrders
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName; -- [cite: 67, 68, 69]


-- Question 8 : Retrieve Product Information with Category: Write a SQL query to
-- display the ProductName, Price, StockQuantity, and CategoryName for all
-- products. Order the results by CategoryName and then ProductName alphabetically.

SELECT p.ProductName, p.Price, p.StockQuantity, c.CategoryName
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName ASC, p.ProductName ASC; 

-- Question 9 : Write a SQL query that uses a Common Table Expression (CTE) and a
-- Window Function (specifically ROW_NUMBER() or RANK()) to display the
-- CategoryName, ProductName, and Price for the top 2 most expensive products in
-- each CategoryName.

WITH RankedProducts AS (
    SELECT c.CategoryName, p.ProductName, p.Price,
           ROW_NUMBER() OVER(PARTITION BY c.CategoryName ORDER BY p.Price DESC) as RankNum
    FROM Products p
    JOIN Categories c ON p.CategoryID = c.CategoryID
)
SELECT CategoryName, ProductName, Price
FROM RankedProducts
WHERE RankNum <= 2;

-- Question 10 : You are hired as a data analyst by Sakila Video Rentals, a global movie
-- rental company. The management team is looking to improve decision-making by
-- analyzing existing customer, rental, and inventory data.
-- Using the Sakila database, answer the following business questions to support key strategic
-- initiatives.
-- Tasks & Questions:
-- 1. Identify the top 5 customers based on the total amount they’ve spent. Include customer
-- name, email, and total amount spent.
-- 2. Which 3 movie categories have the highest rental counts? Display the category name
-- and number of times movies from that category were rented.
-- 3. Calculate how many films are available at each store and how many of those have
-- never been rented.
-- 4. Show the total revenue per month for the year 2023 to analyze business seasonality.
-- 5. Identify customers who have rented more than 10 times in the last 6 months.
#1
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    SUM(p.amount) AS total_amount_spent
FROM customer c
JOIN payment p 
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, customer_name, c.email
ORDER BY total_amount_spent DESC
LIMIT 5;


#2
SELECT c.name, COUNT(r.rental_id) as rental_count
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY c.name
ORDER BY rental_count DESC LIMIT 3;

#3
SELECT 
    s.store_id,
    COUNT(DISTINCT i.inventory_id) AS total_films,
    COUNT(DISTINCT i.inventory_id) 
      - COUNT(DISTINCT r.inventory_id) AS never_rented
FROM store s
JOIN inventory i 
    ON s.store_id = i.store_id
LEFT JOIN rental r 
    ON i.inventory_id = r.inventory_id
GROUP BY s.store_id;

 #4
 SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    SUM(p.amount) AS total_revenue
FROM payment p
WHERE YEAR(p.payment_date) = 2023
GROUP BY month
ORDER BY month;

#5
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(r.rental_id) AS rental_count
FROM customer c
JOIN rental r 
    ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id, customer_name, c.email
HAVING rental_count > 10
ORDER BY rental_count DESC;



