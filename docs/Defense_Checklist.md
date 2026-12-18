# Pre-Defense Checklist — Team 10 (Idea 1)

## Required Printout
- [ ] Print **Page 1 (Official Cover Sheet)** of `OnlineRetail_DW_BI_Project_Documentation-1.pdf` *(mandatory: -5 marks if missing)*.

## Applications to Load Before Discussion
- [ ] **SQL Server Management Studio (SSMS)** connected to `OnlineRetail_DW` with `03_Validation_And_DAX_Check_Queries.sql` open.
- [ ] **Visual Studio (SSDT)** with `OnlineRetail_Master_ETL.dtsx` open.
- [ ] **Power BI Desktop** with `04_PowerBI_Report/OnlineRetail_Sales_Dashboard.pbix` open on Page 1.

## Live Demo Flow
1. **SSIS:** Show Control Flow precedence constraints, 10 mandatory Data Flow components, and `ETL_Audit_Log` row reconciliation (`1,067,371 = 974,271 + 93,100`).
2. **SQL Server:** Run validation query confirming `Gross Sales (£18,992,314.23)`, `Cancelled (-£896,812.49)`, `Net Revenue (£18,095,501.74)`, `Total Orders (39,256)`.
3. **Power BI Model:** Show Star Schema (`1:*`, single-direction), `Dim_Date` Marked as Date Table, and all 7 technical keys hidden.
4. **Power BI Report:** Interact with `Year`, `Region`, and `CustomerType` slicers across Pages 1–3.
5. **What-If Bonus (Page 4):** Demonstrate 3 scenarios:
   - `-20%` Price / `+50%` Return Cut → `-£3.18M (-17.56%)`
   - `+5%` Price / `+25%` Return Cut → `+£1.13M (+6.25%)`
   - `0%` Price / `+40%` Return Cut → `+£358.7K (+1.98%)`
