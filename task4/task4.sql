use StoreDB
DECLARE @CustomerId INT = 1;
DECLARE @TotalSpent DECIMAL(10,2);

SELECT @TotalSpent =
    SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
WHERE o.customer_id = @CustomerId;

IF @TotalSpent > 5000
    PRINT 'VIP Customer - Total Spent = ' + CAST(@TotalSpent AS VARCHAR);
ELSE
    PRINT 'Regular Customer - Total Spent = ' + CAST(ISNULL(@TotalSpent,0) AS VARCHAR);
    ----------------------------------------------------------------------------------
    DECLARE @ThresholdPrice DECIMAL(10,2) = 1500;
DECLARE @ProductCount INT;

SELECT @ProductCount = COUNT(*)
FROM production.products
WHERE list_price > @ThresholdPrice;

PRINT 'Threshold = ' + CAST(@ThresholdPrice AS VARCHAR)
    + ' | Product Count = ' + CAST(@ProductCount AS VARCHAR);
    -------------------------------------------------------------------------
    DECLARE @StaffId INT = 2;
DECLARE @Year INT = 2017;
DECLARE @TotalSales DECIMAL(10,2);

SELECT @TotalSales =
    SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
WHERE o.staff_id = @StaffId
  AND YEAR(o.order_date) = @Year;

PRINT 'Staff ID = ' + CAST(@StaffId AS VARCHAR);
PRINT 'Year = ' + CAST(@Year AS VARCHAR);
PRINT 'Total Sales = ' + CAST(ISNULL(@TotalSales,0) AS VARCHAR);
-----------------------------------------------------------------------
SELECT @@SERVERNAME AS ServerName;

SELECT @@VERSION AS SQLVersion;

SELECT @@ROWCOUNT AS RowsAffected;
-------------------------------------------

DECLARE @Qty INT;

SELECT @Qty = quantity
FROM production.stocks
WHERE product_id = 1
  AND store_id = 1;

IF @Qty > 20
    print 'Well stocked';
ELSE IF @Qty BETWEEN 10 AND 20
    print 'Moderate stock';
ELSE
    print 'Low stock - reorder needed';

--------------------------------------------------------
DECLARE @Rows INT = 1;

WHILE @Rows > 0
BEGIN
    UPDATE TOP (3) production.stocks
    SET quantity = quantity + 10
    WHERE quantity < 5;

    SET @Rows = @@ROWCOUNT;

    PRINT 'Updated ' + CAST(@Rows AS VARCHAR) + ' products';
END
--------------------------------------------
SELECT
    product_name,
    list_price,
    CASE
        WHEN list_price < 300 THEN 'Budget'
        WHEN list_price BETWEEN 300 AND 800 THEN 'Mid-Range'
        WHEN list_price BETWEEN 801 AND 2000 THEN 'Premium'
        ELSE 'Luxury'
    END AS PriceCategory
FROM production.products;

------------------------------------------------------------------------
DECLARE @OrderCount INT;

IF EXISTS (SELECT 1 FROM sales.customers WHERE customer_id = 5)
BEGIN
    SELECT @OrderCount = COUNT(*)
    FROM sales.orders
    WHERE customer_id = 5;

    PRINT 'Customer exists - Orders = ' + CAST(@OrderCount AS VARCHAR);
END
ELSE
    PRINT 'Customer does not exist';
-----------------------------------------------------------------------------
CREATE FUNCTION CalculateShipping (@OrderTotal DECIMAL(10,2))
RETURNS DECIMAL(10,2)
AS
BEGIN
    RETURN
        CASE
            WHEN @OrderTotal > 100 THEN 0
            WHEN @OrderTotal BETWEEN 50 AND 99 THEN 5.99
            ELSE 12.99
        END;
END;
-------------------------------------------------------
CREATE FUNCTION GetProductsByPriceRange
(
    @MinPrice DECIMAL(10,2),
    @MaxPrice DECIMAL(10,2)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.product_name,
        p.list_price,
        b.brand_name,
        c.category_name
    FROM production.products p
    JOIN production.brands b
        ON p.brand_id = b.brand_id
    JOIN production.categories c
        ON p.category_id = c.category_id
    WHERE p.list_price BETWEEN @MinPrice AND @MaxPrice
);


