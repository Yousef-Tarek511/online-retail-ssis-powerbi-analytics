# online-retail-ssis-powerbi-analytics
# 🏬 Online Retail II — End-to-End Data Warehouse & BI Solution

![SQL Server](https://img.shields.io/badge/SQL%20Server-Star%20Schema%20DW-CC2927?logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/SSIS-Automated%20ETL%20Pipeline-5C2D91?logo=visualstudio&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-4--Page%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-15%20Measures%20%26%202%20Columns-0078D4)
![Data Volume](https://img.shields.io/badge/Records%20Processed-1%2C067%2C371%20Rows-brightgreen)
![Reconciliation](https://img.shields.io/badge/SQL%20vs.%20DAX%20Variance-%C2%A30.00%20(100%25%20Match)-success)
![Bonus](https://img.shields.io/badge/Bonus-Interactive%20What--If%20Simulator-blueviolet)

An end-to-end Business Intelligence and Data Warehousing solution developed for the **Data Management Course** at **Helwan National University — Faculty of Computers and Information Technology**.

This project transforms **1,067,371 raw multi-format retail transactions** into a governed **SQL Server Star Schema (`OnlineRetail_DW`)** via a fault-tolerant **SSIS ETL pipeline**, powering a **4-page interactive Power BI report** complete with **15 DAX measures**, **2 calculated columns**, **T-SQL reconciliation checks**, and a dynamic **What-If Scenario Simulator**.

---

## 📑 Table of Contents
- [📌 Project Overview & Architecture](#-project-overview--architecture)
- [📊 Datasets & Official Citations](#-datasets--official-citations)
- [🏛️ Star Schema Data Warehouse Design](#️-star-schema-data-warehouse-design)
- [⚙️ SSIS ETL Pipeline & Data Quality Governance](#️-ssis-etl-pipeline--data-quality-governance)
- [📐 Power BI Semantic Model & DAX Engineering](#-power-bi-semantic-model--dax-engineering)
- [📈 Interactive 4-Page Dashboard & Key Insights](#-interactive-4-page-dashboard--key-insights)
- [✅ SQL Server vs. Power BI Validation Matrix](#-sql-server-vs-power-bi-validation-matrix)
- [🗂️ Repository Structure](#️-repository-structure)
- [🚀 Setup & Reproduction Guide](#-setup--reproduction-guide)
- [👥 Team & Contributions](#-team--contributions)

---

## 📌 Project Overview & Architecture

Real-world retail logs rarely arrive in a single clean table. This solution ingests heterogeneous Excel and pipe-delimited flat files spanning two fiscal years (`2009–2011`), enriches geographic attributes against international ISO standards, isolates malformed records into an error quarantine table, logs execution telemetry, and delivers executive analytics with **zero row loss** and **£0.00 variance** between SQL Server and Power BI.

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                                 1. RAW DATA SOURCES                                    │
│  • Retail_2009_2010.xlsx (Excel)   • retail_2010_2011_clean.csv (Pipe-Delimited '|')   │
│  • Ref_Country_ISO.csv (ISO 3166-1 Country, Region & Sub-Region Reference - 249 Rows)  │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                        2. SSIS ETL PIPELINE (10 MANDATORY COMPONENTS)                  │
│  [Execute SQL Task] ─► [DFT_1_Extract_To_Staging] ─► [DFT_2_Load_Dimensions]           │
│                                                                 │                      │
│  [SQL_2_End_Audit_And_Validate] ◄─ [DFT_3_Load_Fact_And_Errors] ┘                      │
│     ├─► Valid Transactions (974,271 rows) ──► dbo.Fact_Sales                           │
│     └─► Malformed / Non-Business (93,100 rows) ──► dbo.ETL_Rejected_Records            │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                       3. SQL SERVER DATA WAREHOUSE (OnlineRetail_DW)                   │
│   Star Schema: Fact_Sales ◄── (Dim_Customer | Dim_Product | Dim_Country | Dim_Date)    │
│   Governance:  Stg_Sales  |  ETL_Audit_Log  |  ETL_Rejected_Records                    │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                     4. POWER BI ANALYTICS & WHAT-IF SIMULATOR (4 PAGES)                │
│  • 15 DAX Measures (Core KPIs, Time Intelligence, RANKX, ALL, FILTER, SELECTEDVALUE)   │
│  • Page 1: Sales Overview          • Page 2: Geographic Analysis (Map & Drill-Down)    │
│  • Page 3: Products & Customers    • Page 4: What-If Scenario Analysis (Bonus)         │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 📊 Datasets & Official Citations

### Primary & Reference Sources
| Dataset | Format | Records | Source & Citation |
| :--- | :---: | :---: | :--- |
| **Online Retail II** *(Primary)* | `.xlsx` + `.csv` (`\|`) | **1,067,371** | Chen, D. (2019). *Online Retail II* [Dataset]. UCI Machine Learning Repository. DOI: [`10.24432/C5CG6D`](https://doi.org/10.24432/C5CG6D). Compiled by Dr. Daqing Chen, London South Bank University, UK (`01/12/2009 – 09/12/2011`). |
| **ISO 3166-1 Country Codes** *(Reference)* | `.csv` | **249** | International Organization for Standardization (ISO 3166 Maintenance Agency). Maps `CountryName` to `Alpha2Code`, `Alpha3Code`, `CountryCode`, `Region`, and `SubRegion`. |

---

## 🏛️ Star Schema Data Warehouse Design

The `OnlineRetail_DW` database implements a classic **Star Schema** anchored at the invoice line-item grain in `dbo.Fact_Sales`, surrounded by four conformed dimensions and three staging/audit governance tables:

<p align="center">
  <img src="docs/powerbi_star_schema_model.png" alt="Power BI Star Schema Data Model" width="85%"/>
</p>

### Warehouse Schema Summary
| Table Name | Layer | Primary Key | Key Columns & Analytical Role |
| :--- | :---: | :---: | :--- |
| **`dbo.Fact_Sales`** | Fact | `SalesKey` (`BIGINT`) | `InvoiceNo`, `InvoiceDate`, `ProductKey`, `CustomerKey`, `CountryKey`, `Quantity`, `UnitPrice`, `LineTotal`, `OrderStatus` (`Valid` / `Cancelled`). |
| **`dbo.Dim_Customer`** | Dimension | `CustomerKey` (`INT`) | `CustomerID`, `CustomerType` (`Registered` vs. `Guest / Unknown`). Includes seeded default member `CustomerKey = -1` for anonymous checkouts. |
| **`dbo.Dim_Product`** | Dimension | `ProductKey` (`INT`) | `StockCode`, `ProductDescription`, `IsProductFlag` (`1` = Physical Merchandise, `0` = Postage/Fees like `POST`, `DOT`, `M`). |
| **`dbo.Dim_Country`** | Dimension | `CountryKey` (`INT`) | `CountryName`, `Alpha2Code`, `Alpha3Code`, `CountryCode`, `Region`, `SubRegion` for hierarchical geographic drill-down. |
| **`Dim_Date`** *(DAX)* | Dimension | `Date` (`DATE`) | Marked as Date Table in Power BI; contains `Year`, `Quarter`, `MonthNumber`, `MonthName`, `YearMonth`, `DayName`, and `Day Type`. |
| **`dbo.Stg_Sales`** | Staging | `StagingID` (`BIGINT`) | Unified landing table combining 2009–2010 Excel and 2010–2011 CSV records prior to cleansing. |
| **`dbo.ETL_Audit_Log`** | Governance | `AuditID` (`INT`) | Tracks `PackageName`, `ExecutionStart`, `ExecutionEnd`, `ExtractedRows`, `LoadedFactRows`, `RejectedRows`, and `Status`. |
| **`dbo.ETL_Rejected_Records`** | Quarantine | `RejectID` (`INT`) | Isolates malformed/non-business rows (`UnitPrice <= 0`, null descriptions, zero-quantity adjustments) with `RejectionReason`. |

---

## ⚙️ SSIS ETL Pipeline & Data Quality Governance

The SSIS solution (`OnlineRetail_Master_ETL.dtsx`) orchestrates staging, dimension loading, fact loading with error routing, and audit reconciliation using **all 10 mandatory SSIS components**:

- **Sources & Destinations:** `Excel Source`, `Flat File Source`, `OLE DB Source`, `OLE DB Destination`
- **Transformations & Control:** `Union All`, `Data Conversion`, `Derived Column`, `Lookup`, `Conditional Split`, `Row Count`

<p align="center">
  <img src="docs/ssis_control_flow_execution.png" alt="SSIS Master ETL Execution" width="85%"/>
</p>

### Data Quality Issues Identified & Remediated
1. **Missing Customer Identifiers (~24% Nulls / ~240,000 Rows):**
   - *Problem:* Point-of-sale and guest checkout transactions lacked a `CustomerID`; standard inner-join lookups would silently drop ~`£2.45M` in legitimate revenue.
   - *Solution:* Seeded `CustomerKey = -1` (`CustomerID = 'Unknown'`, `CustomerType = 'Guest / Unknown'`) in `Dim_Customer` and configured the SSIS `Lookup` with *Redirect rows to no match output* + `Derived Column` mapping to `-1`.
2. **Cancelled Invoices (`'C'` Prefix) & Negative Quantities:**
   - *Problem:* Return transactions were mixed inline with sales, distinguished by a leading `'C'` in `InvoiceNo` and negative `Quantity`.
   - *Solution:* Evaluated `LEFT(InvoiceNo, 1) == "C"` in SSIS `Derived Column` to populate `OrderStatus` (`'Cancelled'` vs. `'Valid'`), enabling clean separation of `Gross Sales`, `Cancelled Amount`, and `Net Revenue`.
3. **Non-Product Service & Postage Codes (`POST`, `DOT`, `M`, `BANK CHARGES`):**
   - *Problem:* Shipping and administrative fees were stored inside `StockCode`, distorting product rankings.
   - *Solution:* Flagged non-merchandise codes with `IsProductFlag = 0` in `Dim_Product` and built `Actual Product Revenue` in DAX filtering `IsProductFlag = TRUE()`.
4. **Malformed & Zero-Value Records (`93,100` Rows):**
   - *Solution:* Routed invalid pricing/quantity records via `Conditional Split` into `dbo.ETL_Rejected_Records`, achieving 100% row accounting (`1,067,371 = 974,271 + 93,100`).

---

## 📐 Power BI Semantic Model & DAX Engineering

All relationships in Power BI follow a strict **Star Schema (`1:*`, single-direction filtering)** with measures organized inside a dedicated `_Measures` table (**15 DAX Measures** + **2 Calculated Columns**):

| ID | Name | DAX Functions Used | Formula & Analytical Purpose |
| :--- | :--- | :--- | :--- |
| **M01** | `Gross Sales` | `CALCULATE`, `SUM` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Valid")` |
| **M02** | `Cancelled Amount` | `CALCULATE`, `SUM` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Cancelled")` |
| **M03** | `Net Revenue` | Additive | `[Gross Sales] + [Cancelled Amount]` |
| **M04** | `Actual Product Revenue` | `CALCULATE` | `CALCULATE([Net Revenue], Dim_Product[IsProductFlag] = TRUE())` |
| **M05** | `Total Orders` | `CALCULATE`, `DISTINCTCOUNT` | `CALCULATE(DISTINCTCOUNT(Fact_Sales[InvoiceNo]), Fact_Sales[OrderStatus] = "Valid")` |
| **M06** | `Cancellation Rate %` | `DIVIDE`, `ABS` | `DIVIDE(ABS([Cancelled Amount]), [Gross Sales], 0)` |
| **M07** | `Average Order Value` | `DIVIDE` | `DIVIDE([Net Revenue], [Total Orders], 0)` |
| **M08** | `Previous Year Revenue` | `CALCULATE`, `SAMEPERIODLASTYEAR` | `CALCULATE([Net Revenue], SAMEPERIODLASTYEAR(Dim_Date[Date]))` |
| **M09** | `YoY Revenue Growth %` | `VAR`, `DIVIDE` | `VAR Curr = [Net Revenue] VAR Prev = [Previous Year Revenue] RETURN DIVIDE(Curr - Prev, Prev, 0)` |
| **M10** | `YTD Net Revenue` | `TOTALYTD` | `TOTALYTD([Net Revenue], Dim_Date[Date])` |
| **M11** | `% of Total Country Revenue` | `DIVIDE`, `CALCULATE`, `ALL` | `DIVIDE([Net Revenue], CALCULATE([Net Revenue], ALL(Dim_Country)), 0)` |
| **M12** | `Product Revenue Rank` | `RANKX`, `ALL`, `HASONEVALUE` | `IF(HASONEVALUE(Dim_Product[ProductDescription]), RANKX(ALL(Dim_Product[ProductDescription]), [Actual Product Revenue], , DESC, Dense))` |
| **M13** | `VIP Customers Revenue` | `CALCULATE`, `FILTER` | `CALCULATE([Net Revenue], FILTER(Dim_Customer, [Net Revenue] >= 10000))` |
| **M14** | `Simulated Net Revenue` *(Bonus)* | `SELECTEDVALUE`, `VAR`, `ABS` | `([Actual Product Revenue] * (1 + PricePct)) + ShippingRevenue + (ABS([Cancelled Amount]) * ReturnCutPct)` |
| **M15** | `Revenue Impact (£)` *(Bonus)* | Delta | `[Simulated Net Revenue] - [Net Revenue]` |
| **C01** | `Dim_Product[Item Category]` | `IF` *(Calculated Column)* | `IF(Dim_Product[IsProductFlag] = TRUE(), "Actual Products", "Shipping & Fees")` |
| **C02** | `Dim_Date[Day Type]` | `IF`, `IN` *(Calculated Column)* | `IF(Dim_Date[DayName] IN {"Saturday", "Sunday"}, "Weekend", "Weekday")` |

---

## 📈 Interactive 4-Page Dashboard & Key Insights

### Key Business Findings
- **Seasonal Revenue Peak:** Monthly revenue surges sharply in **Q4 (September–November)** ahead of holiday demand, peaking in **November 2011** (`£1.49M` Gross Sales / `£1.44M` Net Revenue).
- **Geographic Concentration:** The **United Kingdom** generates **84.8%** (`£15.35M`) of total net revenue, followed by **Ireland (`£578.3K`)**, **Netherlands (`£535.7K`)**, **Germany (`£423.1K`)**, and **France (`£348.7K`)**.
- **Customer Retention & VIP Pareto:** Registered account holders drive **86.44%** (`£15.64M`) of net revenue compared to **13.56%** (`£2.45M`) from guest/unregistered checkouts. Top VIP B2B buyers include Customer `18102` (`£555,924` across 144 orders) and Customer `14646` (`£495,126` across 144 orders).
- **Top Physical Merchandise:** Excluding postage (`POST`/`DOT`), the top revenue-generating product is **`REGENCY CAKESTAND 3 TIER`** (`~£335K`), followed by **`PARTY BUNTING`** and **`ASSORTED COLOUR BIRD ORNAMENT`**.

### Report Pages Walkthrough
| Page 1: `Sales Overview` | Page 2: `Geographic Analysis` |
| :---: | :---: |
| <img src="docs/page1_sales_overview.png" alt="Sales Overview" width="100%"/> | <img src="docs/page2_geographic_analysis.png" alt="Geographic Analysis" width="100%"/> |
| **Page 3: `Products & Customers`** | **Page 4: `What-If Analysis` (Bonus)** |
| <img src="docs/page3_products_customers.png" alt="Products & Customers" width="100%"/> | <img src="docs/page4_what_if_bonus.png" alt="What-If Analysis Bonus" width="100%"/> |

---

## ✅ SQL Server vs. Power BI Validation Matrix

Every DAX measure, customer ranking, and ETL row count was verified directly against independent T-SQL queries executed on `OnlineRetail_DW`:

<p align="center">
  <img src="docs/ssms_sql_validation_audit.png" alt="SSMS Validation and Audit Log" width="85%"/>
</p>

| Validation Check | Power BI DAX | SQL Server T-SQL | Variance | Status |
| :--- | :---: | :---: | :---: | :---: |
| **Gross Sales (Valid Orders)** | `£18,992,314` | `£18,992,314.23` | `£0.00` | ✅ Match |
| **Cancelled Amount** | `-£896,812` | `-£896,812.49` | `£0.00` | ✅ Match |
| **Net Revenue** | `£18,095,502` | `£18,095,501.74` | `£0.00` | ✅ Match |
| **Actual Product Revenue** | `£18,129,383` | `£18,129,382.63` | `£0.00` | ✅ Match |
| **Total Valid Orders** | `39,256` | `39,256` | `0` | ✅ Match |
| **Cancellation Rate %** | `4.72%` | `4.72%` | `0.00%` | ✅ Match |
| **Average Order Value (AOV)** | `£460.96` | `£460.96` | `£0.00` | ✅ Match |
| **Top Customer #1 (`18102` — 144 Orders)** | `£555,924` | `£555,924.29` | `£0.00` | ✅ Match |
| **Top Customer #2 (`14646` — 144 Orders)** | `£495,126` | `£495,125.56` | `£0.00` | ✅ Match |
| **Top Customer #3 (`14156` — 140 Orders)** | `£278,922` | `£278,922.15` | `£0.00` | ✅ Match |
| **ETL Row Reconciliation (`AuditID = 10`)** | `1,067,371` Extracted | `974,271` Loaded + `93,100` Rejected | `0 Rows` | ✅ Match |

---

## 🗂️ Repository Structure

```text
OnlineRetail-DW-BI-Solution/
├── data/                                        # Raw source datasets (gitignored due to file size)
│   ├── Retail_2009_2010.xlsx
│   ├── retail_2010_2011_clean.csv
│   └── Ref_Country_ISO.csv
├── sql/                                         # Database DDL & validation T-SQL scripts
│   ├── 01_Create_Database_And_Tables.sql
│   └── 02_Validation_And_Audit_Queries.sql
├── ssis/                                        # Visual Studio SSIS ETL solution & packages
│   └── OnlineRetail_Master_ETL.dtsx
├── powerbi/                                     # Power BI Desktop report (.pbix)
│   └── OnlineRetail_Sales_Dashboard.pbix
├── docs/                                        # Project report PDF & documentation screenshots
│   ├── OnlineRetail_DW_BI_Project_Documentation.pdf
│   ├── ssis_control_flow_execution.png
│   ├── ssms_sql_validation_audit.png
│   ├── powerbi_star_schema_model.png
│   ├── page1_sales_overview.png
│   ├── page2_geographic_analysis.png
│   ├── page3_products_customers.png
│   └── page4_what_if_bonus.png
└── README.md
```

---

## 🚀 Setup & Reproduction Guide

1. **Deploy the SQL Server Data Warehouse:**
   ```sql
   -- Run inside SQL Server Management Studio (SSMS)
   :r sql/01_Create_Database_And_Tables.sql
   ```
   Creates `OnlineRetail_DW`, staging/star-schema/audit tables, foreign keys, and the `-1` unknown customer member.

2. **Execute the SSIS ETL Pipeline:**
   - Open the solution inside `ssis/` using **Visual Studio (SQL Server Data Tools)**.
   - Confirm the Connection Managers point to your local SQL Server instance (`OnlineRetail_DW`) and the source files in `data/`.
   - Run **`OnlineRetail_Master_ETL.dtsx`** and verify `Status = 'Succeeded'` in `dbo.ETL_Audit_Log`.

3. **Refresh & Explore the Power BI Dashboard:**
   - Open `powerbi/OnlineRetail_Sales_Dashboard.pbix` in **Power BI Desktop**.
   - Navigate to **Home → Transform data → Data source settings** if updating the SQL Server host name, click **Refresh**, and explore all 4 interactive pages including the **What-If Scenario Simulator**.

---

## 👥 Team & Contributions

**Helwan National University — Faculty of Computers and Information Technology (Level 3)**

| Student Name | Role & Contribution |
| :--- | :--- |
| **Yousef Tarek El-Sayed Suleiman** | Star Schema Data Warehouse Design, SSIS ETL Pipeline, Power BI Semantic Model (15 DAX Measures), 4-Page Dashboard & What-If Simulator |
| *[Teammate Name 2]* | *[Contribution]* |
| *[Teammate Name 3]* | *[Contribution]* |
| *[Teammate Name 4]* | *[Contribution]* |
