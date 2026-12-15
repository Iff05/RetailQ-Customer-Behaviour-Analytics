-- combine both years and convert types safely 
select 
 Invoice , StockCode , Description ,Quantity,
 COALESCE(
     TRY_CONVERT(datetime2,InvoiceDate,120),
     TRY_CONVERT(datetime2,InvoiceDate,105)
     )AS InvoiceDate,
     TRY_CONVERT(decimal(10,2),Price) As Price,
     Customer_ID,Country,'2009-2010' AS SourceSheet
 INTO dbo.RetailCombined
 FROM dbo.[Year 2009-2010]
UNION ALL

SELECT
Invoice , StockCode , Description ,Quantity,
 COALESCE(
     TRY_CONVERT(datetime2,InvoiceDate,120),
     TRY_CONVERT(datetime2,InvoiceDate,105)
     )AS InvoiceDate,
     TRY_CONVERT(decimal(10,2),Price) As Price,
     Customer_ID,Country,'2010-2011' AS SourceSheet
 FROM dbo.[Year 2010-2011]

--Deduplicate and Produce the final cleaned table
WITH Deduped As(
    Select *,
      ROW_NUMBER() OVER (
        Partition by Invoice , StockCode , Description ,Quantity,InvoiceDate,Price,Customer_ID,Country
        ORDER BY(SELECT NULL)
        )AS RowNum
       FROM dbo.RetailCombined
)
SELECT Invoice , StockCode , Description ,Quantity,InvoiceDate,Price,Customer_ID,Country,SourceSheet
INTO dbo.RetailCleaned
FROM Deduped
WHERE RowNum = 1;

select * FROM dbo.RetailCleaned;

SELECT COUNT(*) AS NullCustomerIDs
FROM dbo.RetailCombined
WHERE Customer_ID IS NULL;

SELECT COUNT(*) AS NullCustomerIDs
FROM dbo.RetailCombined
WHERE Customer_ID IS NULL;

SELECT TOP 20
    Invoice,
    StockCode,
    Description,
    Customer_ID,
    Country
FROM dbo.[Year 2009-2010];

SELECT TOP 20
    Invoice,
    Description,
    Customer_ID,
    Country
FROM dbo.[Year 2009-2010]
WHERE Customer_ID IS NULL;