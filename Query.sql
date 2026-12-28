select count(*) from [Ye2009-10];

select  count(*) from [Ye2010-11];



SELECT [Invoice]
      ,[StockCode]
      ,[Description]
      ,[Quantity]
      ,COALESCE(
          TRY_CONVERT(datetime2, [InvoiceDate], 120),
          TRY_CONVERT(datetime2, [InvoiceDate], 105)
       ) AS [InvoiceDate]
      ,TRY_CONVERT(decimal(10, 2), [Price]) AS [Price]
      ,[Customer_ID]
      ,[Country]
      ,'2009-2010' AS [sourcesheet]
INTO Retailcombined
FROM [Ye2009-10]

UNION ALL

SELECT [Invoice]
      ,[StockCode]
      ,[Description]
      ,[Quantity]
      ,COALESCE(
          TRY_CONVERT(datetime2, [InvoiceDate], 120),
          TRY_CONVERT(datetime2, [InvoiceDate], 105)
       ) AS [InvoiceDate]
      ,TRY_CONVERT(decimal(10, 2), [Price]) AS [Price]
      ,[Customer_ID]
      ,[Country]
      ,'2010-2011' AS [sourcesheet]
FROM [Ye2010-11];


select count(*) from Retailcombined

SELECT COUNT(*) AS Failed_Dates FROM dbo.RetailCombined WHERE InvoiceDate IS NULL;

-- 1. Preview the exact rows first
SELECT *
FROM Retailcombined
WHERE [Price] IS NULL;

-- 2. Delete inside a transaction and verify the row count
BEGIN TRANSACTION;

DELETE FROM Retailcombined
WHERE [Price] IS NULL;
-- Check the Messages tab: it should say "(3 rows affected)"
-- 3. Save the change if it says 3 rows (otherwise run ROLLBACK;)
COMMIT TRANSACTION;

-- CHECK 1 - MISSING CUSTOMER ID
SELECT COUNT(*) AS Missing_CustomerID
FROM dbo.RetailCombined WHERE Customer_ID IS NULL;

-- CHECK 2 - NEGATIVE OR ZERO QUANTITY
SELECT COUNT(*) AS Negative_Qty
FROM dbo.RetailCombined WHERE Quantity <= 0;

-- CHECK 3 - MISSING DESCRIPTION
SELECT COUNT(*) AS Missing_Description
FROM dbo.RetailCombined
WHERE Description IS NULL;

-- CHECK 4 - EXACT DUPLICATE ROWS
SELECT Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country,
COUNT(*) AS ExactDupeCount from Retailcombined
group by Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
having COUNT(*) >1


-- DEDUPLICATE AND PRODUCE THE FINAL CLEANED TABLE
WITH Deduped AS (
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
ORDER BY (SELECT NULL)
) AS RowNum
FROM dbo.RetailCombined
)
SELECT Invoice, StockCode,
Description, Quantity, InvoiceDate, Price, Customer_ID, Country, SourceSheet
INTO dbo.RetailCleaned
FROM Deduped
WHERE RowNum = 1;

select * from RetailCleaned





