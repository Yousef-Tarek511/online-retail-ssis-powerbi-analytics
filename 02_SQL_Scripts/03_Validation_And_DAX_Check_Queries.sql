-- ============================================================================
-- File: 03_Validation_And_DAX_Check_Queries.sql
-- Purpose: Post-ETL Data Quality Validation & DAX Measure Verification
-- ============================================================================
USE OnlineRetail_DW;
GO

-- 1. التحقق من أعداد الصفوف في كل الجداول وسجل التشغيل (Audit Log)
SELECT * FROM ETL_Audit_Log ORDER BY AuditID DESC;

SELECT 'Stg_Sales' AS TableName, COUNT(*) AS RowCount FROM Stg_Sales
UNION ALL
SELECT 'Dim_Country', COUNT(*) FROM Dim_Country
UNION ALL
SELECT 'Dim_Product', COUNT(*) FROM Dim_Product
UNION ALL
SELECT 'Dim_Customer', COUNT(*) FROM Dim_Customer
UNION ALL
SELECT 'Fact_Sales', COUNT(*) FROM Fact_Sales
UNION ALL
SELECT 'ETL_Rejected_Records', COUNT(*) FROM ETL_Rejected_Records;

-- 2. التأكد من عدم وجود مفاتيح مكررة في جداول الأبعاد (يجب أن ترجع 0 صفوف)
SELECT StockCode, COUNT(*) FROM Dim_Product GROUP BY StockCode HAVING COUNT(*) > 1;
SELECT CustomerID, COUNT(*) FROM Dim_Customer GROUP BY CustomerID HAVING COUNT(*) > 1;
SELECT CountryName, COUNT(*) FROM Dim_Country GROUP BY CountryName HAVING COUNT(*) > 1;

-- 3. فحص توزيع السجلات المرفوضة وأسباب رفضها
SELECT * FROM vw_Rejected_Summary;

-- 4. استعلامات التحقق لمطابقة 3 معادلات DAX في Power BI (Net Revenue, Gross Sales, Cancellations)
SELECT 
    SUM(CASE WHEN OrderStatus = 'Valid' THEN LineTotal ELSE 0 END) AS SQL_Gross_Sales,
    SUM(CASE WHEN OrderStatus = 'Cancelled' THEN LineTotal ELSE 0 END) AS SQL_Cancelled_Sales,
    SUM(LineTotal) AS SQL_Net_Revenue,
    COUNT(DISTINCT CASE WHEN OrderStatus = 'Valid' THEN InvoiceNo END) AS SQL_Valid_Orders
FROM Fact_Sales;
GO