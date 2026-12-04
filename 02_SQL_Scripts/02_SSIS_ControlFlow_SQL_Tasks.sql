-- ============================================================================
-- File: 02_SSIS_ControlFlow_SQL_Tasks.sql
-- Purpose: SQL statements used inside SSIS Control Flow Execute SQL Tasks
-- ============================================================================

-- [Task 1 - بداية الباكدج]: تنظيف الجداول لضمان عدم تكرار البيانات عند إعادة التشغيل (Repeatability)
TRUNCATE TABLE Stg_Sales;
TRUNCATE TABLE ETL_Rejected_Records;
DELETE FROM Fact_Sales;
DBCC CHECKIDENT ('Fact_Sales', RESEED, 0);

INSERT INTO ETL_Audit_Log (PackageName, ExecutionStart, Status)
VALUES ('OnlineRetail_Master_ETL', GETDATE(), 'Running');
GO

-- [Task 5 - نهاية الباكدج]: تحديث سجل الـ Audit بأعداد الصفوف الفعلية وحالة النجاح
UPDATE ETL_Audit_Log
SET ExecutionEnd   = GETDATE(),
    ExtractedRows  = (SELECT COUNT(*) FROM Stg_Sales),
    LoadedFactRows = (SELECT COUNT(*) FROM Fact_Sales),
    RejectedRows   = (SELECT COUNT(*) FROM ETL_Rejected_Records),
    Status         = 'Succeeded'
WHERE AuditID = (SELECT MAX(AuditID) FROM ETL_Audit_Log);
GO