-- ============================================================================
-- File: 01_Create_Database_And_Tables.sql
-- Project: Online Retail II Data Warehouse (SSIS + SQL Server + Power BI)
-- ============================================================================

IF DB_ID('OnlineRetail_DW') IS NOT NULL
BEGIN
    ALTER DATABASE OnlineRetail_DW SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE OnlineRetail_DW;
END
GO

CREATE DATABASE OnlineRetail_DW;
GO

USE OnlineRetail_DW;
GO

-- 1. جدول مرجع الدول (يُستخدم كـ OLE DB Source لعمليات Lookup في SSIS)
CREATE TABLE Ref_Country_ISO (
    CountryName NVARCHAR(150) NOT NULL PRIMARY KEY,
    Alpha2Code  NVARCHAR(10)  NULL,
    Alpha3Code  NVARCHAR(10)  NOT NULL,
    CountryCode NVARCHAR(10)  NOT NULL,
    Region      NVARCHAR(100) NULL,
    SubRegion   NVARCHAR(100) NULL
);
GO

-- 2. جدول الـ Staging لاستقبال البيانات المدمجة من Excel و CSV قبل التنظيف النهائي
CREATE TABLE Stg_Sales (
    Invoice     NVARCHAR(50)   NULL,
    StockCode   NVARCHAR(50)   NULL,
    Description NVARCHAR(255)  NULL,
    Quantity    INT            NULL,
    InvoiceDate DATETIME       NULL,
    Price       DECIMAL(18, 4) NULL,
    CustomerID  NVARCHAR(50)   NULL,
    Country     NVARCHAR(100)  NULL
);
GO

-- 3. جدول بُعد الدول (Dimension 1: Dim_Country)
CREATE TABLE Dim_Country (
    CountryKey  INT IDENTITY(1,1) PRIMARY KEY,
    CountryName NVARCHAR(150) NOT NULL UNIQUE,
    Alpha2Code  NVARCHAR(10)  NULL,
    Alpha3Code  NVARCHAR(10)  NULL,
    CountryCode NVARCHAR(10)  NULL,
    Region      NVARCHAR(100) NULL,
    SubRegion   NVARCHAR(100) NULL
);
GO

-- إضافة سجل Unknown الموثق للدول غير المعرفة (مثل Unspecified و Channel Islands)
SET IDENTITY_INSERT Dim_Country ON;
INSERT INTO Dim_Country (CountryKey, CountryName, Alpha2Code, Alpha3Code, CountryCode, Region, SubRegion)
VALUES (-1, 'Unknown', 'UN', 'UNK', '000', 'Unknown', 'Unknown');
SET IDENTITY_INSERT Dim_Country OFF;
GO

-- 4. جدول بُعد المنتجات (Dimension 2: Dim_Product)
CREATE TABLE Dim_Product (
    ProductKey         INT IDENTITY(1,1) PRIMARY KEY,
    StockCode          NVARCHAR(50)  NOT NULL UNIQUE,
    ProductDescription NVARCHAR(255) NOT NULL,
    IsProductFlag      BIT           NOT NULL DEFAULT 1 -- 1 للمنتجات الفعلية، 0 للرسوم مثل POST/DOT
);
GO

SET IDENTITY_INSERT Dim_Product ON;
INSERT INTO Dim_Product (ProductKey, StockCode, ProductDescription, IsProductFlag)
VALUES (-1, 'UNKNOWN', 'UNKNOWN PRODUCT', 0);
SET IDENTITY_INSERT Dim_Product OFF;
GO

-- 5. جدول بُعد العملاء (Dimension 3: Dim_Customer)
CREATE TABLE Dim_Customer (
    CustomerKey  INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID   NVARCHAR(50) NOT NULL UNIQUE,
    CustomerType NVARCHAR(30) NOT NULL -- 'Registered' أو 'Guest / Unknown'
);
GO

-- إضافة سجل Unknown الموثق للطلبات التي لا تحتوي على Customer ID (243,007 صف)
SET IDENTITY_INSERT Dim_Customer ON;
INSERT INTO Dim_Customer (CustomerKey, CustomerID, CustomerType)
VALUES (-1, 'Unknown', 'Guest / Unknown');
SET IDENTITY_INSERT Dim_Customer OFF;
GO

-- 6. جدول الحقائق المركزي (Fact Table: Fact_Sales)
CREATE TABLE Fact_Sales (
    SalesKey    BIGINT IDENTITY(1,1) PRIMARY KEY,
    InvoiceNo   NVARCHAR(50)   NOT NULL,
    InvoiceDate DATETIME       NOT NULL,
    ProductKey  INT            NOT NULL,
    CustomerKey INT            NOT NULL,
    CountryKey  INT            NOT NULL,
    Quantity    INT            NOT NULL,
    UnitPrice   DECIMAL(18, 4) NOT NULL,
    LineTotal   DECIMAL(18, 4) NOT NULL,
    OrderStatus NVARCHAR(20)   NOT NULL, -- 'Valid' أو 'Cancelled'

    CONSTRAINT FK_FactSales_Product  FOREIGN KEY (ProductKey)  REFERENCES Dim_Product(ProductKey),
    CONSTRAINT FK_FactSales_Customer FOREIGN KEY (CustomerKey) REFERENCES Dim_Customer(CustomerKey),
    CONSTRAINT FK_FactSales_Country  FOREIGN KEY (CountryKey)  REFERENCES Dim_Country(CountryKey),
    CONSTRAINT CK_FactSales_Price    CHECK (UnitPrice > 0)
);
GO

-- Indexes لتحسين أداء الربط والاستعلامات في Power BI
CREATE INDEX IX_FactSales_InvoiceDate ON Fact_Sales(InvoiceDate);
CREATE INDEX IX_FactSales_ProductKey  ON Fact_Sales(ProductKey);
CREATE INDEX IX_FactSales_CustomerKey ON Fact_Sales(CustomerKey);
CREATE INDEX IX_FactSales_CountryKey  ON Fact_Sales(CountryKey);
GO

-- 7. جدول السجلات المرفوضة (Error / Rejected Records Table)
CREATE TABLE ETL_Rejected_Records (
    RejectID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    Invoice      NVARCHAR(50)   NULL,
    StockCode    NVARCHAR(50)   NULL,
    Description  NVARCHAR(255)  NULL,
    Quantity     INT            NULL,
    InvoiceDate  DATETIME       NULL,
    Price        DECIMAL(18, 4) NULL,
    CustomerID   NVARCHAR(50)   NULL,
    Country      NVARCHAR(100)  NULL,
    RejectReason NVARCHAR(255)  NOT NULL,
    RejectedAt   DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- 8. جدول مراقبة وتدقيق تشغيل الباكدج (ETL Audit Log Table)
CREATE TABLE ETL_Audit_Log (
    AuditID        INT IDENTITY(1,1) PRIMARY KEY,
    PackageName    NVARCHAR(100) NOT NULL,
    ExecutionStart DATETIME      NOT NULL,
    ExecutionEnd   DATETIME      NULL,
    ExtractedRows  INT           NULL,
    LoadedFactRows INT           NULL,
    RejectedRows   INT           NULL,
    Status         NVARCHAR(50)  NOT NULL
);
GO

-- 9. Views مساعدة للتحليل ومطابقة الأرقام
CREATE VIEW vw_Sales_Summary_By_Country AS
SELECT 
    c.Region,
    c.SubRegion,
    c.CountryName,
    COUNT(DISTINCT f.InvoiceNo) AS TotalInvoices,
    SUM(CASE WHEN f.OrderStatus = 'Valid' THEN f.LineTotal ELSE 0 END) AS GrossSales,
    SUM(CASE WHEN f.OrderStatus = 'Cancelled' THEN f.LineTotal ELSE 0 END) AS CancelledAmount,
    SUM(f.LineTotal) AS NetRevenue
FROM Fact_Sales f
INNER JOIN Dim_Country c ON f.CountryKey = c.CountryKey
GROUP BY c.Region, c.SubRegion, c.CountryName;
GO

CREATE VIEW vw_Rejected_Summary AS
SELECT 
    RejectReason,
    COUNT(*) AS RejectedRowCount
FROM ETL_Rejected_Records
GROUP BY RejectReason;
GO

