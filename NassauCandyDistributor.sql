CREATE DATABASE NassauCandyAnalytic;
GO

USE NassauCandyAnalytic
GO


-- Check whether all six project tables exist

SELECT
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_NAME IN
  (
      'FactSales',
      'DimCustomer',
      'DimDate',
      'DimGeography',
      'DimProducts',
      'DimFactory'
  )
ORDER BY TABLE_NAME;

SELECT TOP 1 * FROM FactSales;
SELECT TOP 1 * FROM DimCustomer;
SELECT TOP 1 * FROM DimDate;
SELECT TOP 1 * FROM DimGeography;
SELECT TOP 1 * FROM DimProduct;
SELECT TOP 1 * FROM DimFactory;

-- Validate row counts of all six tables

SELECT
    'FactSales' AS TableName,
    COUNT(*) AS TotalRows
FROM FactSales

UNION ALL

SELECT
    'DimCustomer',
    COUNT(*)
FROM DimCustomer

UNION ALL

SELECT
    'DimDate',
    COUNT(*)
FROM DimDate

UNION ALL

SELECT
    'DimGeography',
    COUNT(*)
FROM DimGeography

UNION ALL

SELECT
    'DimProducts',
    COUNT(*)
FROM DimProduct

UNION ALL

SELECT
    'DimFactory',
    COUNT(*)
FROM DimFactory;

-- Inspect columns and data types

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN
(
    'FactSales',
    'DimCustomer',
    'DimDate',
    'DimGeography',
    'DimProducts',
    'DimFactory'
)
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;

-- Check candidate primary keys

SELECT
    'FactSales' AS TableName,
    COUNT(*) AS TotalRows,
    COUNT(Row_ID) AS NonNullKeys,
    COUNT(DISTINCT Row_ID) AS DistinctKeys
FROM FactSales

UNION ALL

SELECT
    'DimCustomer',
    COUNT(*),
    COUNT(CustomerKey),
    COUNT(DISTINCT CustomerKey)
FROM DimCustomer

UNION ALL

SELECT
    'DimDate',
    COUNT(*),
    COUNT(DateKey),
    COUNT(DISTINCT DateKey)
FROM DimDate

UNION ALL

SELECT
    'DimGeography',
    COUNT(*),
    COUNT(GeographyKey),
    COUNT(DISTINCT GeographyKey)
FROM DimGeography

UNION ALL

SELECT
    'DimProducts',
    COUNT(*),
    COUNT(ProductKey),
    COUNT(DISTINCT ProductKey)
FROM DimProduct

UNION ALL

SELECT
    'DimFactory',
    COUNT(*),
    COUNT(FactoryKey),
    COUNT(DISTINCT FactoryKey)
FROM DimFactory;


-- Inspect existing primary key and foreign key constraints

SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    tc.CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS tc
WHERE tc.TABLE_NAME IN
(
    'FactSales',
    'DimCustomer',
    'DimDate',
    'DimGeography',
    'DimProduct',
    'DimFactory'
)
AND tc.CONSTRAINT_TYPE IN
(
    'PRIMARY KEY',
    'FOREIGN KEY'
)
ORDER BY
    tc.TABLE_NAME,
    tc.CONSTRAINT_TYPE;

-- Missing value audit: FactSales

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN Row_ID IS NULL
        THEN 1 ELSE 0 END) AS Missing_Row_ID,

    SUM(CASE WHEN Order_ID IS NULL
        THEN 1 ELSE 0 END) AS Missing_Order_ID,

    SUM(CASE WHEN OrderDateKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_OrderDateKey,

    SUM(CASE WHEN ShipDateKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_ShipDateKey,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_CustomerKey,

    SUM(CASE WHEN GeographyKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_GeographyKey,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_ProductKey,

    SUM(CASE WHEN FactoryKey IS NULL
        THEN 1 ELSE 0 END) AS Missing_FactoryKey,

    SUM(CASE WHEN Ship_Mode IS NULL
        THEN 1 ELSE 0 END) AS Missing_Ship_Mode,

    SUM(CASE WHEN Sales IS NULL
        THEN 1 ELSE 0 END) AS Missing_Sales,

    SUM(CASE WHEN Units IS NULL
        THEN 1 ELSE 0 END) AS Missing_Units,

    SUM(CASE WHEN Gross_Profit IS NULL
        THEN 1 ELSE 0 END) AS Missing_Gross_Profit,

    SUM(CASE WHEN Cost IS NULL
        THEN 1 ELSE 0 END) AS Missing_Cost

FROM FactSales;

-- Missing value audit: Dimension tables

SELECT
    'DimCustomer' AS TableName,
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN CustomerKey IS NULL THEN 1 ELSE 0 END) AS Missing_CustomerKey,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Customer_ID
FROM DimCustomer

UNION ALL

SELECT
    'DimDate',
    COUNT(*),
    SUM(CASE WHEN DateKey IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN Date IS NULL THEN 1 ELSE 0 END)
FROM DimDate

UNION ALL

SELECT
    'DimGeography',
    COUNT(*),
    SUM(CASE WHEN GeographyKey IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END)
FROM DimGeography

UNION ALL

SELECT
    'DimProducts',
    COUNT(*),
    SUM(CASE WHEN ProductKey IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN Product_Name IS NULL THEN 1 ELSE 0 END)
FROM DimProduct

UNION ALL

SELECT
    'DimFactory',
    COUNT(*),
    SUM(CASE WHEN FactoryKey IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN Factory IS NULL THEN 1 ELSE 0 END)
FROM DimFactory;

-- Duplicate candidate key audit

SELECT
    'FactSales' AS TableName,
    COUNT(*) AS DuplicateKeyGroups
FROM
(
    SELECT Row_ID
    FROM FactSales
    GROUP BY Row_ID
    HAVING COUNT(*) > 1
) AS D

UNION ALL

SELECT
    'DimCustomer',
    COUNT(*)
FROM
(
    SELECT CustomerKey
    FROM DimCustomer
    GROUP BY CustomerKey
    HAVING COUNT(*) > 1
) AS D

UNION ALL

SELECT
    'DimDate',
    COUNT(*)
FROM
(
    SELECT DateKey
    FROM DimDate
    GROUP BY DateKey
    HAVING COUNT(*) > 1
) AS D

UNION ALL

SELECT
    'DimGeography',
    COUNT(*)
FROM
(
    SELECT GeographyKey
    FROM DimGeography
    GROUP BY GeographyKey
    HAVING COUNT(*) > 1
) AS D

UNION ALL

SELECT
    'DimProducts',
    COUNT(*)
FROM
(
    SELECT ProductKey
    FROM DimProduct
    GROUP BY ProductKey
    HAVING COUNT(*) > 1
) AS D

UNION ALL

SELECT
    'DimFactory',
    COUNT(*)
FROM
(
    SELECT FactoryKey
    FROM DimFactory
    GROUP BY FactoryKey
    HAVING COUNT(*) > 1
) AS D;

-- Repeated Order IDs are not automatically duplicates

SELECT
    Order_ID,
    COUNT(*) AS TransactionRows
FROM FactSales
GROUP BY Order_ID
HAVING COUNT(*) > 1
ORDER BY TransactionRows DESC;


-- Foreign key integrity audit

SELECT
    'CustomerKey' AS RelationshipName,
    COUNT(*) AS OrphanRows
FROM FactSales AS F
LEFT JOIN DimCustomer AS C
    ON F.CustomerKey = C.CustomerKey
WHERE F.CustomerKey IS NOT NULL
  AND C.CustomerKey IS NULL

UNION ALL

SELECT
    'OrderDateKey',
    COUNT(*)
FROM FactSales AS F
LEFT JOIN DimDate AS D
    ON F.OrderDateKey = D.DateKey
WHERE F.OrderDateKey IS NOT NULL
  AND D.DateKey IS NULL

UNION ALL

SELECT
    'ShipDateKey',
    COUNT(*)
FROM FactSales AS F
LEFT JOIN DimDate AS D
    ON F.ShipDateKey = D.DateKey
WHERE F.ShipDateKey IS NOT NULL
  AND D.DateKey IS NULL

UNION ALL

SELECT
    'GeographyKey',
    COUNT(*)
FROM FactSales AS F
LEFT JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey
WHERE F.GeographyKey IS NOT NULL
  AND G.GeographyKey IS NULL

UNION ALL

SELECT
    'ProductKey',
    COUNT(*)
FROM FactSales AS F
LEFT JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey
WHERE F.ProductKey IS NOT NULL
  AND P.ProductKey IS NULL

UNION ALL

SELECT
    'FactoryKey',
    COUNT(*)
FROM FactSales AS F
LEFT JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey
WHERE F.FactoryKey IS NOT NULL
  AND FA.FactoryKey IS NULL;

 
-- Check date ranges using the date dimension

SELECT
    'Order Date' AS DateType,
    MIN(D.[Date]) AS MinimumDate,
    MAX(D.[Date]) AS MaximumDate,
    COUNT(*) AS MatchingRows
FROM FactSales AS F
INNER JOIN DimDate AS D
    ON F.OrderDateKey = D.DateKey

UNION ALL

SELECT
    'Ship Date',
    MIN(D.[Date]),
    MAX(D.[Date]),
    COUNT(*)
FROM FactSales AS F
INNER JOIN DimDate AS D
    ON F.ShipDateKey = D.DateKey;

    -- Check whether shipping date precedes order date

SELECT
    F.Row_ID,
    F.Order_ID,
    OD.[Date] AS OrderDate,
    SD.[Date] AS ShipDate
FROM FactSales AS F

INNER JOIN DimDate AS OD
    ON F.OrderDateKey = OD.DateKey

INNER JOIN DimDate AS SD
    ON F.ShipDateKey = SD.DateKey

WHERE SD.[Date] < OD.[Date]
ORDER BY OD.[Date];


-- Check unusual numeric values

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE
        WHEN Sales < 0 THEN 1
        ELSE 0
    END) AS NegativeSalesRows,

    SUM(CASE
        WHEN Units <= 0 THEN 1
        ELSE 0
    END) AS ZeroOrNegativeUnitsRows,

    SUM(CASE
        WHEN Cost < 0 THEN 1
        ELSE 0
    END) AS NegativeCostRows,

    SUM(CASE
        WHEN Gross_Profit > Sales THEN 1
        ELSE 0
    END) AS GrossProfitGreaterThanSalesRows

FROM FactSales;

-- Check blank and whitespace-only text values

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE
        WHEN NULLIF(LTRIM(RTRIM(Ship_Mode)), '') IS NULL
        THEN 1 ELSE 0
    END) AS BlankShipMode,

    SUM(CASE
        WHEN NULLIF(LTRIM(RTRIM(Order_ID)), '') IS NULL
        THEN 1 ELSE 0
    END) AS BlankOrderID

FROM FactSales;

-- Inspect factory names

SELECT
    Factory,
    LEN(Factory) AS CharacterLength,
    DATALENGTH(Factory) AS StorageLength
FROM DimFactory;

-- Inspect product names

SELECT
    Product_Name,
    LEN(Product_Name) AS CharacterLength,
    DATALENGTH(Product_Name) AS StorageLength
FROM DimProduct;

-- Inspect geography names

SELECT
    City,
    State_Province,
    Country_Region
FROM DimGeography
ORDER BY City;

-- Exact duplicate row audit for all six tables

DECLARE @Tables TABLE
(
    TableName SYSNAME
);

INSERT INTO @Tables (TableName)
VALUES
    ('FactSales'),
    ('DimCustomer'),
    ('DimDate'),
    ('DimGeography'),
    ('DimProducts'),
    ('DimFactory');

DECLARE @TableName SYSNAME;
DECLARE @Columns NVARCHAR(MAX);
DECLARE @SQL NVARCHAR(MAX);

DECLARE TableCursor CURSOR FOR
SELECT TableName
FROM @Tables;

OPEN TableCursor;

FETCH NEXT FROM TableCursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @Columns =
        STUFF
        (
            (
                SELECT ', ' + QUOTENAME(COLUMN_NAME)
                FROM INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_NAME = @TableName
                ORDER BY ORDINAL_POSITION
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)'),
            1, 2, ''
        );

    SET @SQL = N'
        SELECT
            N''' + @TableName + N''' AS TableName,
            COUNT(*) AS ExactDuplicateGroups
        FROM
        (
            SELECT ' + @Columns + N'
            FROM ' + QUOTENAME(@TableName) + N'
            GROUP BY ' + @Columns + N'
            HAVING COUNT(*) > 1
        ) AS D;';

    EXEC sp_executesql @SQL;

    FETCH NEXT FROM TableCursor INTO @TableName;
END;

CLOSE TableCursor;
DEALLOCATE TableCursor;


-- Create backup copies of original tables

SELECT *
INTO FactSales_Backup
FROM FactSales;

SELECT *
INTO DimCustomer_Backup
FROM DimCustomer;

SELECT *
INTO DimDate_Backup
FROM DimDate;

SELECT *
INTO DimGeography_Backup
FROM DimGeography;

SELECT *
INTO DimProducts_Backup
FROM DimProduct;

SELECT *
INTO DimFactory_Backup
FROM DimFactory;

SELECT 'FactSales_Backup' AS TableName, COUNT(*) AS TotalRows
FROM FactSales_Backup

UNION ALL

SELECT 'DimCustomer_Backup', COUNT(*)
FROM DimCustomer_Backup

UNION ALL

SELECT 'DimDate_Backup', COUNT(*)
FROM DimDate_Backup

UNION ALL

SELECT 'DimGeography_Backup', COUNT(*)
FROM DimGeography_Backup

UNION ALL

SELECT 'DimProducts_Backup', COUNT(*)
FROM DimProducts_Backup

UNION ALL

SELECT 'DimFactory_Backup', COUNT(*)
FROM DimFactory_Backup;

SELECT DISTINCT
    Factory,
    TRIM(Factory) AS CleanedFactory
FROM DimFactory;

SELECT
    FactoryKey,
    TRIM(Factory) AS Factory
INTO DimFactory_Clean
FROM DimFactory;

SELECT
    GeographyKey,
    TRIM(Country_Region) AS Country_Region,
    TRIM(State_Province) AS State_Province,
    TRIM(City) AS City,
    Postal_Code,
    TRIM(Region) AS Region
INTO DimGeography_Clean
FROM DimGeography;

-- Clean product dimension

SELECT
    ProductKey,
    Product_ID,
    TRIM(Product_Name) AS [Product Name],
    TRIM(Division) AS Division
INTO DimProducts_Clean
FROM DimProduct;


-- Clean customer dimension

SELECT
    CustomerKey,
    TRIM(Customer_ID) AS [Customer ID]
INTO DimCustomer_Clean
FROM DimCustomer;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    NUMERIC_PRECISION,
    NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'FactSales'
AND COLUMN_NAME IN
(
    'Sales',
    'Units',
    'Gross Profit',
    'Cost'
);

SELECT
    CASE
        WHEN Sales >= 1000 THEN 'High Sales'
        WHEN Sales >= 500 THEN 'Medium Sales'
        ELSE 'Low Sales'
    END AS SalesCategory,

    COUNT(*) AS TransactionRows,
    SUM(Sales) AS TotalSales

FROM FactSales

GROUP BY
    CASE
        WHEN Sales >= 1000 THEN 'High Sales'
        WHEN Sales >= 500 THEN 'Medium Sales'
        ELSE 'Low Sales'
    END

ORDER BY TotalSales DESC;

-- First Transactions with seal greater than 500
SELECT
    Order_ID,
    Sales,
    Units
FROM FactSales
WHERE Sales > 500;

-- Product Wise Sales Analysis
SELECT
    P.Product_Name,
    SUM(F.Sales) AS TotalSales,
    SUM(F.Units) AS TotalUnits,
    COUNT(DISTINCT F.Order_ID) AS TotalOrders

FROM FactSales AS F

INNER JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey

GROUP BY P.Product_Name

ORDER BY TotalSales DESC;

-- Region Wise Sales Analysis
SELECT
    G.Region,
    SUM(F.Sales) AS TotalSales,
    SUM(F.Gross_Profit) AS TotalGrossProfit,
    COUNT(DISTINCT F.Order_ID) AS TotalOrders

FROM FactSales AS F

INNER JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey

GROUP BY G.Region

ORDER BY TotalSales DESC;

--  Shipping Mode Analysis
SELECT
    Ship_Mode,
    COUNT(*) AS TransactionRows,
    COUNT(DISTINCT Order_ID) AS DistinctOrders,
    SUM(Sales) AS TotalSales,
    SUM(Units) AS TotalUnits

FROM FactSales

GROUP BY Ship_Mode

ORDER BY TotalSales DESC;

-- Calculate factory-wise gross profit margin
SELECT
    FA.Factory,

    SUM(F.Sales) AS TotalSales,

    SUM(F.Gross_Profit) AS TotalGrossProfit,

    CAST(
        100.0 * SUM(F.Gross_Profit)
        / NULLIF(SUM(F.Sales), 0)
        AS DECIMAL(10,2)
    ) AS GrossProfitMarginPercentage

FROM FactSales AS F

INNER JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey

GROUP BY FA.Factory

ORDER BY TotalSales DESC;

-- Calculate Sales contribution percentage by factory
SELECT
    FA.Factory,

    SUM(F.Sales) AS FactorySales,

    CAST(
        100.0 * SUM(F.Sales)
        / NULLIF(T.TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesContributionPercentage

FROM FactSales AS F

INNER JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey

CROSS JOIN
(
    SELECT SUM(Sales) AS TotalSales
    FROM FactSales
) AS T

GROUP BY
    FA.Factory,
    T.TotalSales

ORDER BY FactorySales DESC;

-- Monthly Sales Analysis
SELECT
    D.[Year],
    D.[Month],
    D.Month_Name,

    SUM(F.Sales) AS MonthlySales,

    COUNT(DISTINCT F.Order_ID) AS DistinctOrders

FROM FactSales AS F

INNER JOIN DimDate AS D
    ON F.OrderDateKey = D.DateKey

GROUP BY
    D.[Year],
    D.[Month],
    D.Month_Name

ORDER BY
    D.[Year],
    D.[Month];


-- INNER JOIN FactSales with DimFactory

SELECT
    F.Order_ID,
    F.Sales,
    F.Units,
    FA.Factory

FROM FactSales AS F

INNER JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey;

-- Product-wise transactions details
SELECT
    F.Order_ID,
    F.Sales,
    F.Units,
    P.Product_Name,
    P.Division

FROM FactSales AS F

INNER JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey

ORDER BY F.Sales DESC;

-- Combine FactSales, DimFactory, DimProducts and DimGeography

SELECT
    F.Order_ID,
    FA.Factory,
    P.Product_Name,
    G.City,
    G.State_Province,
    G.Region,
    F.Ship_Mode,
    F.Sales,
    F.Units,
    F.Gross_Profit

FROM FactSales AS F

INNER JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey

INNER JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey

INNER JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey

ORDER BY F.Sales DESC;

-- Factory-wise and product-wise sales
SELECT
    FA.Factory,
    P.Product_Name,

    SUM(F.Sales) AS TotalSales,
    SUM(F.Units) AS TotalUnits,
    COUNT(DISTINCT F.Order_ID) AS TotalOrders

FROM FactSales AS F

INNER JOIN DimFactory AS FA
    ON F.FactoryKey = FA.FactoryKey

INNER JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey

GROUP BY
    FA.Factory,
    P.Product_Name

ORDER BY TotalSales DESC;

-- Review Order Date and ship date

SELECT
    F.Order_ID,

    OD.[Date] AS OrderDate,
    SD.[Date] AS ShipDate,

    F.Sales

FROM FactSales AS F

INNER JOIN DimDate AS OD
    ON F.OrderDateKey = OD.DateKey

INNER JOIN DimDate AS SD
    ON F.ShipDateKey = SD.DateKey

ORDER BY OD.[Date];

-- Calculate the date difference
SELECT
    F.Order_ID,

    OD.[Date] AS OrderDate,
    SD.[Date] AS ShipDate,

    DATEDIFF(
        DAY,
        OD.[Date],
        SD.[Date]
    ) AS LeadTimeDays

FROM FactSales AS F

INNER JOIN DimDate AS OD
    ON F.OrderDateKey = OD.DateKey

INNER JOIN DimDate AS SD
    ON F.ShipDateKey = SD.DateKey;

-- Find factories above average sales using a CTE
WITH FactorySales AS
(
    SELECT
        FactoryKey,
        SUM(Sales) AS Total_Sales
    FROM FactSales
    GROUP BY FactoryKey
),
AverageFactorySales AS
(
    SELECT
        AVG(Total_Sales) AS Average_Sales
    FROM FactorySales
)
SELECT
    D.Factory,
    FS.Total_Sales,
    AFS.Average_Sales
FROM FactorySales AS FS
INNER JOIN DimFactory AS D
    ON FS.FactoryKey = D.FactoryKey
CROSS JOIN AverageFactorySales AS AFS
WHERE FS.Total_Sales > AFS.Average_Sales
ORDER BY FS.Total_Sales DESC;

-- Product sales ranking
WITH ProductSales AS
(
    SELECT
        P.ProductKey,
        P.Product_Name,
        SUM(F.Sales) AS Total_Sales,
        SUM(F.Units) AS Total_Units
    FROM FactSales AS F
    INNER JOIN DimProduct AS P
        ON F.ProductKey = P.ProductKey
    GROUP BY
        P.ProductKey,
        P.Product_Name
)
SELECT
    ProductKey,
    Product_Name,
    Total_Sales,
    Total_Units,
    DENSE_RANK() OVER
    (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank
FROM ProductSales
ORDER BY Sales_Rank;

-- Geography-wise sales contribution
WITH RegionSales AS
(
    SELECT
        G.Region,
        SUM(F.Sales) AS Total_Sales
    FROM FactSales AS F
    INNER JOIN DimGeography AS G
        ON F.GeographyKey = G.GeographyKey
    GROUP BY G.Region
),
OverallSales AS
(
    SELECT
        SUM(Sales) AS Grand_Total_Sales
    FROM FactSales
)
SELECT
    RS.Region,
    RS.Total_Sales,
    OS.Grand_Total_Sales,
    CAST
    (
        RS.Total_Sales * 100.0 /
        NULLIF(OS.Grand_Total_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage
FROM RegionSales AS RS
CROSS JOIN OverallSales AS OS
ORDER BY RS.Total_Sales DESC;

-- Shipping mode performance summary
WITH ShippingSummary AS
(
    SELECT
        Ship_Mode,
        COUNT(*) AS Transaction_Rows,
        COUNT(DISTINCT Order_ID) AS Distinct_Orders,
        SUM(Sales) AS Total_Sales,
        SUM(Units) AS Total_Units
    FROM FactSales
    GROUP BY Ship_Mode
)
SELECT
    Ship_Mode,
    Transaction_Rows,
    Distinct_Orders,
    Total_Sales,
    Total_Units
FROM ShippingSummary
ORDER BY Total_Sales DESC;

-- Create sales categories
SELECT
    Row_ID,
    Order_ID,
    Sales,
    CASE
        WHEN Sales >= 100 THEN 'High'
        WHEN Sales >= 50 THEN 'Medium'
        WHEN Sales >= 20 THEN 'Low'
        ELSE 'Very Low'
    END AS Sales_Category
FROM FactSales
ORDER BY Sales DESC;

-- Count transactions in each sales category
WITH SalesClassification AS
(
    SELECT
        Row_ID,
        Sales,
        CASE
            WHEN Sales >= 100 THEN 'High'
            WHEN Sales >= 50 THEN 'Medium'
            WHEN Sales >= 20 THEN 'Low'
            ELSE 'Very Low'
        END AS Sales_Category
    FROM FactSales
)
SELECT
    Sales_Category,
    COUNT(*) AS Transaction_Count,
    SUM(Sales) AS Total_Sales,
    AVG(Sales) AS Average_Sales
FROM SalesClassification
GROUP BY Sales_Category
ORDER BY Total_Sales DESC;

--Classify factories by sales performance
WITH FactoryPerformance AS
(
    SELECT
        D.Factory,
        SUM(F.Sales) AS Total_Sales,
        SUM(F.Gross_Profit) AS Total_Gross_Profit
    FROM FactSales AS F
    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey
    GROUP BY D.FactoryKey, D.Factory
)
SELECT
    Factory,
    Total_Sales,
    Total_Gross_Profit,
    CASE
        WHEN Total_Sales >= 50000 THEN 'High Sales'
        WHEN Total_Sales >= 10000 THEN 'Medium Sales'
        ELSE 'Low Sales'
    END AS Factory_Sales_Category
FROM FactoryPerformance
ORDER BY Total_Sales DESC;

-- Classify gross profit margin
WITH FactoryProfitability AS
(
    SELECT
        D.Factory,
        SUM(F.Sales) AS Total_Sales,
        SUM(F.Gross_Profit) AS Total_Gross_Profit,
        SUM(F.Gross_Profit) * 100.0 /
        NULLIF(SUM(F.Sales), 0) AS GPM
    FROM FactSales AS F
    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey
    GROUP BY D.FactoryKey, D.Factory
)
SELECT
    Factory,
    Total_Sales,
    Total_Gross_Profit,
    CAST(GPM AS DECIMAL(10,2)) AS GPM_Percentage,
    CASE
        WHEN GPM >= 65 THEN 'High Margin'
        WHEN GPM >= 50 THEN 'Medium Margin'
        ELSE 'Low Margin'
    END AS Margin_Category
FROM FactoryProfitability
ORDER BY GPM DESC;

-- Factory performance scorecard
WITH FactoryKPIs AS
(
    SELECT
        D.Factory,
        COUNT(DISTINCT F.Order_ID) AS Total_Orders,
        SUM(F.Sales) AS Total_Sales,
        SUM(F.Gross_Profit) AS Total_Gross_Profit,
        SUM(F.Units) AS Total_Units
    FROM FactSales AS F
    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey
    GROUP BY
        D.FactoryKey,
        D.Factory
),
FactoryMetrics AS
(
    SELECT
        *,
        Total_Gross_Profit * 100.0 /
        NULLIF(Total_Sales, 0) AS GPM
    FROM FactoryKPIs
)
SELECT
    Factory,
    Total_Orders,
    Total_Sales,
    Total_Gross_Profit,
    Total_Units,
    CAST(GPM AS DECIMAL(10,2)) AS GPM_Percentage,

    CASE
        WHEN GPM >= 65 THEN 'High Margin'
        WHEN GPM >= 50 THEN 'Medium Margin'
        ELSE 'Low Margin'
    END AS Margin_Category,

    CASE
        WHEN Total_Sales >= 50000 THEN 'High Sales Contribution'
        WHEN Total_Sales >= 10000 THEN 'Medium Sales Contribution'
        ELSE 'Low Sales Contribution'
    END AS Sales_Category

FROM FactoryMetrics
ORDER BY Total_Sales DESC;

-- Extract year, month, quarter and day
SELECT
    [Date],
    YEAR([Date]) AS Order_Year
FROM DimDate;

SELECT
    [Date],
    MONTH([Date]) AS Month_Number
FROM DimDate;

SELECT
    [Date],
    DAY([Date]) AS Day_Number
FROM DimDate;

SELECT
    [Date],
    DATEPART(YEAR, [Date]) AS Year_Number,
    DATEPART(QUARTER, [Date]) AS Quarter_Number,
    DATEPART(MONTH, [Date]) AS Month_Number,
    DATEPART(DAY, [Date]) AS Day_Number,
    DATEPART(WEEK, [Date]) AS Week_Number,
    DATEPART(WEEKDAY, [Date]) AS Weekday_Number
FROM DimDate;

SELECT
    [Date],
    DATENAME(MONTH, [Date]) AS Month_Name,
    DATENAME(WEEKDAY, [Date]) AS Day_Name,
    DATENAME(QUARTER, [Date]) AS Quarter_Name
FROM DimDate;

-- Display Order Date and Ship Date
SELECT TOP 50
    F.Row_ID,
    F.Order_ID,

    OD.[Date] AS Order_Date,
    SD.[Date] AS Ship_Date,

    F.Sales,
    F.Units

FROM FactSales AS F

LEFT JOIN DimDate AS OD
    ON F.OrderDateKey = OD.DateKey

LEFT JOIN DimDate AS SD
    ON F.ShipDateKey = SD.DateKey

ORDER BY OD.[Date];

-- Calculate the date difference
SELECT TOP 100
    F.Row_ID,
    F.Order_ID,

    OD.[Date] AS Order_Date,
    SD.[Date] AS Ship_Date,

    DATEDIFF
    (
        DAY,
        OD.[Date],
        SD.[Date]
    ) AS Date_Difference_Days

FROM FactSales AS F

LEFT JOIN DimDate AS OD
    ON F.OrderDateKey = OD.DateKey

LEFT JOIN DimDate AS SD
    ON F.ShipDateKey = SD.DateKey

ORDER BY Date_Difference_Days DESC;

-- Classify date differences
WITH DateAnalysis AS
(
    SELECT
        F.Row_ID,
        F.Order_ID,
        OD.[Date] AS Order_Date,
        SD.[Date] AS Ship_Date,

        DATEDIFF
        (
            DAY,
            OD.[Date],
            SD.[Date]
        ) AS Date_Difference_Days

    FROM FactSales AS F

    LEFT JOIN DimDate AS OD
        ON F.OrderDateKey = OD.DateKey

    LEFT JOIN DimDate AS SD
        ON F.ShipDateKey = SD.DateKey
)
SELECT
    Row_ID,
    Order_ID,
    Order_Date,
    Ship_Date,
    Date_Difference_Days,

    CASE
        WHEN Order_Date IS NULL OR Ship_Date IS NULL
            THEN 'Missing Date Mapping'

        WHEN Ship_Date < Order_Date
            THEN 'Ship Date Before Order Date'

        WHEN Date_Difference_Days = 0
            THEN 'Same Calendar Date'

        WHEN Date_Difference_Days BETWEEN 1 AND 7
            THEN '1 to 7 Days'

        WHEN Date_Difference_Days BETWEEN 8 AND 30
            THEN '8 to 30 Days'

        ELSE 'More Than 30 Days'
    END AS Date_Difference_Category

FROM DateAnalysis
ORDER BY Date_Difference_Days DESC;

-- Count records in each date category
WITH DateAnalysis AS
(
    SELECT
        F.Row_ID,
        OD.[Date] AS Order_Date,
        SD.[Date] AS Ship_Date,

        DATEDIFF
        (
            DAY,
            OD.[Date],
            SD.[Date]
        ) AS Date_Difference_Days

    FROM FactSales AS F

    LEFT JOIN DimDate AS OD
        ON F.OrderDateKey = OD.DateKey

    LEFT JOIN DimDate AS SD
        ON F.ShipDateKey = SD.DateKey
),
DateClassification AS
(
    SELECT
        CASE
            WHEN Order_Date IS NULL OR Ship_Date IS NULL
                THEN 'Missing Date Mapping'

            WHEN Ship_Date < Order_Date
                THEN 'Ship Date Before Order Date'

            WHEN Date_Difference_Days = 0
                THEN 'Same Calendar Date'

            WHEN Date_Difference_Days BETWEEN 1 AND 7
                THEN '1 to 7 Days'

            WHEN Date_Difference_Days BETWEEN 8 AND 30
                THEN '8 to 30 Days'

            ELSE 'More Than 30 Days'
        END AS Date_Category
    FROM DateAnalysis
)
SELECT
    Date_Category,
    COUNT(*) AS Transaction_Rows
FROM DateClassification
GROUP BY Date_Category
ORDER BY Transaction_Rows DESC;

-- Rank products by total sales
WITH ProductSales AS
(
    SELECT
        P.ProductKey,
        P.Product_Name,
        SUM(F.Sales) AS Total_Sales

    FROM FactSales AS F
    INNER JOIN DimProduct AS P
        ON F.ProductKey = P.ProductKey

    GROUP BY
        P.ProductKey,
        P.Product_Name

)
SELECT
    ProductKey,
    Product_Name,
    Total_Sales,

    RANK() OVER
    (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank,

    DENSE_RANK() OVER
    (
        ORDER BY Total_Sales DESC
    ) AS Dense_Sales_Rank,

    ROW_NUMBER() OVER
    (
        ORDER BY Total_Sales DESC, ProductKey
    ) AS Product_Row_Number

FROM ProductSales
ORDER BY Total_Sales DESC;

-- Rank Factories by total Sales
WITH FactorySales AS
(
    SELECT
        D.FactoryKey,
        D.Factory,
        SUM(F.Sales) AS Total_Sales

    FROM FactSales AS F
    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey

    GROUP BY
        D.FactoryKey,
        D.Factory
)
SELECT
    Factory,
    Total_Sales,

    DENSE_RANK() OVER
    (
        ORDER BY Total_Sales DESC
    ) AS Factory_Rank

FROM FactorySales
ORDER BY Factory_Rank;

-- Calculate monthly growth percentage
WITH MonthlySales AS
(
    SELECT
        DD.[Year],
        DD.[Month],
        SUM(F.Sales) AS Total_Sales

    FROM FactSales AS F
    INNER JOIN DimDate AS DD
        ON F.OrderDateKey = DD.DateKey

    GROUP BY
        DD.[Year],
        DD.[Month]
),
MonthlyComparison AS
(
    SELECT
        [Year],
        [Month],
        Total_Sales,

        LAG(Total_Sales) OVER
        (
            ORDER BY [Year], [Month]
        ) AS Previous_Month_Sales

    FROM MonthlySales
)
SELECT
    [Year],
    [Month],
    Total_Sales,
    Previous_Month_Sales,

    CAST
    (
        (Total_Sales - Previous_Month_Sales) * 100.0 /
        NULLIF(Previous_Month_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Monthly_Growth_Percentage

FROM MonthlyComparison
ORDER BY [Year], [Month];

-- Factory-wise KPI report
SELECT
    D.Factory,

    COUNT(*) AS Transaction_Rows,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units,

    SUM(F.Gross_Profit) AS Total_Gross_Profit,

    SUM(F.Cost) AS Total_Cost,

    CAST
    (
        SUM(F.Gross_Profit) * 100.0 /
        NULLIF(SUM(F.Sales), 0)
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin

FROM FactSales AS F

INNER JOIN DimFactory AS D
    ON F.FactoryKey = D.FactoryKey

GROUP BY
    D.FactoryKey,
    D.Factory

ORDER BY Total_Sales DESC;

-- Calculate the combined contribution of the top two factories
WITH FactorySales AS
(
    SELECT
        D.FactoryKey,
        D.Factory,
        SUM(F.Sales) AS Total_Sales
    FROM FactSales AS F
    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey
    GROUP BY
        D.FactoryKey,
        D.Factory
),
RankedFactories AS
(
    SELECT
        *,
        DENSE_RANK() OVER
        (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank,
        SUM(Total_Sales) OVER() AS Overall_Sales
    FROM FactorySales
)
SELECT
    SUM(Total_Sales) AS Top_Two_Factory_Sales,

    MAX(Overall_Sales) AS Overall_Sales,

    CAST
    (
        SUM(Total_Sales) * 100.0 /
        NULLIF(MAX(Overall_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Top_Two_Contribution_Percentage

FROM RankedFactories
WHERE Sales_Rank <= 2;

-- Top 10 states by sales
WITH StateSales AS
(
    SELECT
        G.Country_Region,
        G.State_Province,
        SUM(F.Sales) AS Total_Sales,
        COUNT(DISTINCT F.Order_ID) AS Total_Orders

    FROM FactSales AS F
    INNER JOIN DimGeography AS G
        ON F.GeographyKey = G.GeographyKey

    GROUP BY
        G.Country_Region,
        G.State_Province
),
RankedStates AS
(
    SELECT
        *,
        ROW_NUMBER() OVER
        (
            ORDER BY Total_Sales DESC,
                     Country_Region,
                     State_Province
        ) AS Sales_Rank

    FROM StateSales
)
SELECT
    Country_Region,
    State_Province,
    Total_Orders,
    Total_Sales,
    Sales_Rank
FROM RankedStates
WHERE Sales_Rank <= 10
ORDER BY Sales_Rank;

-- Create Route ID
SELECT
    D.Factory,
    G.Country_Region,
    G.State_Province,
    G.City,

    CONCAT
    (
        D.Factory,
        ' - ',
        G.City,
        ' - ',
        G.State_Province,
        ' - ',
        G.Country_Region
    ) AS Route_ID,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales

FROM FactSales AS F

INNER JOIN DimFactory AS D
    ON F.FactoryKey = D.FactoryKey

INNER JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey

GROUP BY
    D.FactoryKey,
    D.Factory,
    G.GeographyKey,
    G.Country_Region,
    G.State_Province,
    G.City

ORDER BY Total_Orders DESC;

-- Top 10 routes by sales
WITH RouteSales AS
(
    SELECT
        D.Factory,
        G.Country_Region,
        G.State_Province,
        G.City,

        COUNT(DISTINCT F.Order_ID) AS Total_Orders,

        SUM(F.Sales) AS Total_Sales,

        SUM(F.Gross_Profit) AS Total_Gross_Profit

    FROM FactSales AS F

    INNER JOIN DimFactory AS D
        ON F.FactoryKey = D.FactoryKey

    INNER JOIN DimGeography AS G
        ON F.GeographyKey = G.GeographyKey

    GROUP BY
        F.FactoryKey,
        D.Factory,
        F.GeographyKey,
        G.Country_Region,
        G.State_Province,
        G.City
),
RankedRoutes AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank

    FROM RouteSales
)
SELECT
    Sales_Rank,
    Factory,
    Country_Region,
    State_Province,
    City,
    Total_Orders,
    Total_Sales,
    Total_Gross_Profit

FROM RankedRoutes
WHERE Sales_Rank <= 10
ORDER BY Sales_Rank, Factory, City;

-- Create first view
CREATE VIEW dbo.vw_Factory_Performance
AS
SELECT
    D.Factory,

    COUNT(*) AS Transaction_Rows,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units,

    SUM(F.Gross_Profit) AS Total_Gross_Profit,

    CAST
    (
        SUM(F.Gross_Profit) * 100.0 /
        NULLIF(SUM(F.Sales), 0)
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin

FROM FactSales AS F

INNER JOIN DimFactory AS D
    ON F.FactoryKey = D.FactoryKey

GROUP BY
    D.FactoryKey,
    D.Factory;

-- Create a geography performance view
CREATE VIEW dbo.vw_Region_Performance
AS
SELECT
    G.Region,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units,

    SUM(F.Gross_Profit) AS Total_Gross_Profit,

    CAST
    (
        SUM(F.Gross_Profit) * 100.0 /
        NULLIF(SUM(F.Sales), 0)
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin

FROM FactSales AS F

INNER JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey

GROUP BY G.Region;

-- Create a product performance view
CREATE VIEW dbo.vw_Product_Performance
AS
SELECT
    P.ProductKey,
    P.Product_ID,
    P.Product_Name,
    P.Division,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Units) AS Total_Units,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Gross_Profit) AS Total_Gross_Profit

FROM FactSales AS F

INNER JOIN DimProduct AS P
    ON F.ProductKey = P.ProductKey

GROUP BY
    P.ProductKey,
    P.Product_ID,
    P.Product_Name,
    P.Division;

-- Create a route performance view
CREATE VIEW dbo.vw_Route_Performance
AS
SELECT
    F.FactoryKey,
    F.GeographyKey,

    D.Factory,
    G.Country_Region,
    G.State_Province,
    G.City,
    G.Region,

    COUNT(*) AS Transaction_Rows,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units,

    SUM(F.Gross_Profit) AS Total_Gross_Profit,

    CAST
    (
        SUM(F.Gross_Profit) * 100.0 /
        NULLIF(SUM(F.Sales), 0)
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin

FROM FactSales AS F

INNER JOIN DimFactory AS D
    ON F.FactoryKey = D.FactoryKey

INNER JOIN DimGeography AS G
    ON F.GeographyKey = G.GeographyKey

GROUP BY
    F.FactoryKey,
    F.GeographyKey,
    D.Factory,
    G.Country_Region,
    G.State_Province,
    G.City,
    G.Region;

-- Create a monthly sales view
CREATE VIEW dbo.vw_Monthly_Sales
AS
SELECT
    DD.[Year],
    DD.[Month],
    DD.Month_Name,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units,

    SUM(F.Gross_Profit) AS Total_Gross_Profit

FROM FactSales AS F

INNER JOIN DimDate AS DD
    ON F.OrderDateKey = DD.DateKey

GROUP BY
    DD.[Year],
    DD.[Month],
    DD.Month_Name;

-- Create a factory and shipping-mode view
CREATE VIEW dbo.vw_Factory_Shipping_Mode
AS
SELECT
    D.Factory,
    F.Ship_Mode,

    COUNT(*) AS Transaction_Rows,

    COUNT(DISTINCT F.Order_ID) AS Total_Orders,

    SUM(F.Sales) AS Total_Sales,

    SUM(F.Units) AS Total_Units

FROM FactSales AS F

INNER JOIN DimFactory AS D
    ON F.FactoryKey = D.FactoryKey

GROUP BY
    D.FactoryKey,
    D.Factory,
    F.Ship_Mode;

