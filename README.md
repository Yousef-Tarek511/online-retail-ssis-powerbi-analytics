# Online Retail II — End-to-End Data Warehouse & BI Solution

![SQL Server](https://img.shields.io/badge/SQL%20Server-Star%20Schema%20DW-CC2927?logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/SSIS-Automated%20ETL%20Pipeline-5C2D91?logo=visualstudio&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-4--Page%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-17%20Measures%20%26%202%20Columns-0078D4)
![Data Volume](https://img.shields.io/badge/Records%20Processed-1%2C067%2C371%20Rows-brightgreen)
![Reconciliation](https://img.shields.io/badge/SQL%20vs.%20DAX%20Variance-%C2%A30.00%20%28100%25%20Match%29-success)
![Bonus](https://img.shields.io/badge/Bonus-Interactive%20What--If%20Simulator-blueviolet)

An end-to-end Business Intelligence and Data Warehousing solution developed by **Team 10 (Idea 1: Retail Sales & Customer Analytics)** for the **Data Management Course** at **Helwan National University — Faculty of Computers and Information Technology (Level 3)**.

This project transforms **1,067,371 raw multi-format retail transactions** into a governed **SQL Server Star Schema (`OnlineRetail_DW`)** via a repeatable **SSIS ETL pipeline**, powering a **4-page interactive Power BI report** complete with **5 Power Query transformations**, **17 DAX measures (15 Core + 2 Bonus)**, **2 calculated columns**, **T-SQL reconciliation checks**, and a dual-parameter **What-If Scenario Simulator**.

📄 **Full Technical Documentation & Cover Sheet:** [`OnlineRetail_DW_BI_Project_Documentation-1.pdf`](OnlineRetail_DW_BI_Project_Documentation-1.pdf)

---

## Table of Contents
- [Project Overview & Architecture](#project-overview--architecture)
- [Datasets & Official Citations](#datasets--official-citations)
- [Star Schema Data Warehouse Design](#star-schema-data-warehouse-design)
- [SSIS ETL Pipeline, Data Quality & Duplicate Rule](#ssis-etl-pipeline-data-quality--duplicate-rule)
- [Power Query Transformations & SSIS Split](#power-query-transformations--ssis-split)
- [Power BI Semantic Model & DAX Engineering](#power-bi-semantic-model--dax-engineering)
- [Interactive 4-Page Dashboard & 5 Key Insights](#interactive-4-page-dashboard--5-key-insights)
- [Bonus: Interactive What-If Scenario Analysis](#bonus-interactive-what-if-scenario-analysis)
- [SQL Server vs. Power BI Validation Matrix](#sql-server-vs-power-bi-validation-matrix)
- [Repository Structure](#repository-structure)
- [Setup & Reproduction Guide](#setup--reproduction-guide)
- [Team 10 Members](#team-10-members)

---

## Project Overview & Architecture

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                                 1. RAW DATA SOURCES                                    │
│  • 01_Source_Data/Retail_2009_2010.xlsx (Excel — 525,461 rows)                         │
│  • 01_Source_Data/Retail_2010_2011.csv  (Pipe-Delimited '|' CSV — 541,910 rows)        │
│  • 01_Source_Data/Countries_ISO.csv     (ISO 3166-1 Country Reference — 249 rows)      │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                        2. SSIS ETL PIPELINE (10 MANDATORY COMPONENTS)                  │
│  [Execute SQL Task] ─► [DFT_1_Extract_To_Staging] ─► [DFT_2_Load_Dimensions]           │
│                                                                 │                      │
│  [SQL_2_End_Audit_And_Validate] ◄─ [DFT_3_Load_Fact_And_Errors] ┘                      │
│     ├─► Valid & Cancelled Transactions (974,271 rows) ──► dbo.Fact_Sales               │
│     └─► Malformed / Non-Business Rows (93,100 rows)   ──► dbo.ETL_Rejected_Records     │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                       3. SQL SERVER DATA WAREHOUSE (OnlineRetail_DW)                   │
│   Star Schema: Fact_Sales ◄── (Dim_Customer | Dim_Product | Dim_Country | Dim_Date)    │
│   Governance:  Ref_Country_ISO | Stg_Sales | ETL_Audit_Log | ETL_Rejected_Records      │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                     4. POWER BI ANALYTICS & WHAT-IF SIMULATOR (4 PAGES)                │
│  • 5 Power Query (M) Steps + Star Schema (1:*, Keys Hidden, Dim_Date Marked)           │
│  • 17 DAX Measures (15 Core + 2 Bonus) & 2 Calculated Columns                          │
│  • Page 1: Sales Overview          • Page 2: Geographic Analysis (Map & Drill-Down)    │
│  • Page 3: Products & Customers    • Page 4: What-If Scenario Analysis (Bonus)         │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Datasets & Official Citations

| Dataset | Files | Records | Source & Citation |
| :--- | :---: | :---: | :--- |
| **Online Retail II** *(Primary)* | `Retail_2009_2010.xlsx`<br>`Retail_2010_2011.csv` | **1,067,371** | Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository: [archive.ics.uci.edu/dataset/502/online+retail+ii](https://archive.ics.uci.edu/dataset/502/online+retail+ii). DOI: [`10.24432/C5CG6D`](https://doi.org/10.24432/C5CG6D). Licence: CC BY 4.0 (`01/12/2009 – 09/12/2011`, GBP `£`). |
| **ISO 3166-1 Country Codes** *(Reference)* | `Countries_ISO.csv` | **249** | International Organization for Standardization (ISO 3166 Maintenance Agency). Maps `CountryName` to `Alpha2Code`, `Alpha3Code`, `CountryCode`, `Region`, and `SubRegion`. |

---

## Star Schema Data Warehouse Design

The `OnlineRetail_DW` database implements a classic **Star Schema** anchored at the invoice line-item grain in `dbo.Fact_Sales`, surrounded by four conformed dimensions and four reference/staging/audit/quarantine tables:

<p align="center">
  <img src="docs/powerbi_star_schema_model.png" alt="Power BI Star Schema Data Model" width="85%"/>
</p>

### Warehouse Schema Summary
| Table / View | Layer | Primary Key | Exact Columns & Analytical Role |
| :--- | :---: | :---: | :--- |
| **`dbo.Fact_Sales`** | Fact (974,271) | `SalesKey` (`BIGINT`) | `InvoiceNo`, `InvoiceDate`, `ProductKey`, `CustomerKey`, `CountryKey`, `Quantity`, `UnitPrice` (`CHECK > 0`), `LineTotal`, `OrderStatus` (`Valid`/`Cancelled`), plus PQ `OrderDate` & `Hour`. |
| **`dbo.Dim_Customer`** | Dimension (5,943) | `CustomerKey` (`INT`) | `CustomerID` (`UNIQUE`), `CustomerType` (`Registered` vs. `Guest / Unknown`). Seeded default `-1` (`Unknown`) captures 216,583 guest checkouts (`£2.45M`). |
| **`dbo.Dim_Product`** | Dimension (4,375) | `ProductKey` (`INT`) | `StockCode` (`UNIQUE`), `ProductDescription`, `IsProductFlag` (`1` = Physical Goods, `0` = Postage/Fees like `POST`, `DOT`, `M`). Seeded `-1` (`UNKNOWN`). |
| **`dbo.Dim_Country`** | Dimension (40) | `CountryKey` (`INT`) | `CountryName` (`UNIQUE`), `Alpha2Code`, `Alpha3Code`, `CountryCode`, `Region`, `SubRegion`, plus PQ `MarketType` (`Domestic (UK)` vs. `International`). Seeded `-1` (`Unknown`). |
| **`Dim_Date`** *(DAX)* | Dimension (761) | `Date` (`DATE`) | **Marked as Date Table** (`2009-12-01` to `2011-12-31`); contains `Year`, `Quarter`, `MonthNumber`, `MonthName`, `YearMonth`, `DayName`, and `Day Type`. |
| **`dbo.Ref_Country_ISO`** | Reference (249) | `CountryName` | `Alpha2Code`, `Alpha3Code`, `CountryCode`, `Region`, `SubRegion` ISO 3166-1 master reference table. |
| **`dbo.Stg_Sales`** | Staging (1,067,371) | — | `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `CustomerID`, `Country`. |
| **`dbo.ETL_Audit_Log`** | Governance | `AuditID` (`INT`) | `PackageName`, `ExecutionStart`, `ExecutionEnd`, `ExtractedRows`, `LoadedFactRows`, `RejectedRows`, `Status`. |
| **`dbo.ETL_Rejected_Records`** | Quarantine (93,100) | `RejectID` (`BIGINT`) | `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `CustomerID`, `Country`, `RejectReason`, `RejectedAt`. |

---

## SSIS ETL Pipeline, Data Quality & Duplicate Rule

The SSIS solution (`OnlineRetail_Master_ETL.dtsx`) orchestrates staging, dimension loading, fact loading with error routing, and audit reconciliation using **all 10 mandatory SSIS components**:
- **Sources & Destinations:** `Excel Source`, `Flat File Source`, `OLE DB Source`, `OLE DB Destination`
- **Transformations & Control:** `Union All`, `Data Conversion`, `Derived Column`, `Lookup`, `Conditional Split`, `Row Count`

<p align="center">
  <img src="docs/ssis_control_flow_execution.png" alt="SSIS Master ETL Execution" width="85%"/>
</p>

### Data Quality Issues & Duplicate Handling
1. **Missing Customer IDs (`216,583` loaded rows / `£2.45M`):** Seeded `CustomerKey = -1` (`'Unknown'`, `'Guest / Unknown'`) in `Dim_Customer`. Configured SSIS `Lookup` with **Ignore failure** (`NoMatchBehavior = 0`) and mapped unmatched NULL keys via `DER_Final_Calculations` using `REPLACENULL(CustomerKey, -1)`.
2. **Cancelled Invoices (`'C'` Prefix & Negative Quantities):** Derived `OrderStatus` via `SUBSTRING(UPPER(Invoice), 1, 1) == "C" ? "Cancelled" : "Valid"` and `LineTotal = Quantity * Price`.
3. **Non-Product Service Codes (`POST`, `DOT`, `M`, `BANK CHARGES`):** Flagged with `IsProductFlag = 0` in `Dim_Product` and isolated physical sales via `Actual Product Revenue`.
4. **Invalid Prices & Missing Mandatory Fields (`93,100` Rows):** Routed via `CS_Validate_Rows` (`Conditional Split`) + `DER_Reject_Reason` into `dbo.ETL_Rejected_Records` (`0` rows silently discarded: `1,067,371 = 974,271 + 93,100`).
5. **Duplicate Rule & Repeatability:** Dimensions deduplicate via `SELECT DISTINCT`, `ROW_NUMBER()` by frequency, `NOT IN`, and SQL `UNIQUE` constraints. Fact lines retain legitimate intra-invoice repeated items under surrogate `SalesKey`, while the opening `Execute SQL Task` truncates/resets staging, rejected, and fact tables (`DELETE + RESEED`) so re-running never accumulates duplicates.

---

## Power Query Transformations & SSIS Split

Power BI Desktop imports `Fact_Sales`, `Dim_Country`, `Dim_Customer`, and `Dim_Product` from `OnlineRetail_DW` and applies **5 meaningful Power Query (M) steps** without repeating SSIS cleansing:

| # | Query | Applied Step | Purpose |
| :---: | :--- | :--- | :--- |
| **1** | `Fact_Sales` | Inserted Date (`DateTime.Date([InvoiceDate])`) | Extracts Date-only grain to join cleanly with `Dim_Date[Date]`. |
| **2** | `Fact_Sales` | Renamed Column (`Date` → `OrderDate`) | Clear business-friendly naming. |
| **3** | `Fact_Sales` | Changed Type (`UnitPrice`, `LineTotal` → `Currency.Type`) | Exact fixed-point currency (4 decimals) preventing floating-point drift. |
| **4** | `Fact_Sales` | Inserted Hour (`Time.Hour([InvoiceDate])` → `Hour`) | Intraday demand profiling (hours `6–20`; peak at `12:00 PM`). |
| **5** | `Dim_Country` | Conditional Column (`MarketType`) | Segments `Domestic (UK)` (`84.82%`) vs. `International` (`15.18%`). |

---

## Power BI Semantic Model & DAX Engineering

All 4 relationships follow a strict **Star Schema (`1:*`, single-direction filtering)** with **`Dim_Date` Marked as Date Table** and **all 7 technical key columns hidden** (`SalesKey`, `ProductKey`, `CustomerKey`, `CountryKey` across fact and dimensions). Measures are organized inside `_Measures` (**15 Core Measures + 2 Bonus What-If Measures = 17 Measures**, plus **2 Calculated Columns**):

| ID | Name | DAX Functions | Exact Formula |
| :---: | :--- | :--- | :--- |
| **M01** | `Gross Sales` | `CALCULATE`, `SUM` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Valid")` |
| **M02** | `Cancelled Amount` | `CALCULATE`, `SUM` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Cancelled")` |
| **M03** | `Net Revenue` | `SUM` | `SUM(Fact_Sales[LineTotal])` |
| **M04** | `Actual Product Revenue` | `CALCULATE` | `CALCULATE([Net Revenue], Dim_Product[IsProductFlag] = TRUE())` |
| **M05** | `Total Orders` | `CALCULATE`, `DISTINCTCOUNT` | `CALCULATE(DISTINCTCOUNT(Fact_Sales[InvoiceNo]), Fact_Sales[OrderStatus] = "Valid")` |
| **M06** | `Cancellation Rate %` | `DIVIDE`, `ABS` | `DIVIDE(ABS([Cancelled Amount]), [Gross Sales], 0)` |
| **M07** | `Average Order Value` | `DIVIDE` | `DIVIDE([Gross Sales], [Total Orders], 0)` |
| **M08** | `Previous Year Revenue` | `CALCULATE`, `SAMEPERIODLASTYEAR` | `CALCULATE([Net Revenue], SAMEPERIODLASTYEAR(Dim_Date[Date]))` |
| **M09** | `YoY Revenue Growth %` | `VAR`, `DIVIDE` | `VAR CurrentRev = [Net Revenue] VAR PrevRev = [Previous Year Revenue] RETURN DIVIDE(CurrentRev - PrevRev, PrevRev, 0)` |
| **M10** | `YTD Net Revenue` | `TOTALYTD` | `TOTALYTD([Net Revenue], Dim_Date[Date])` |
| **M11** | `% of Total Country Revenue` | `DIVIDE`, `CALCULATE`, `ALL` | `DIVIDE([Net Revenue], CALCULATE([Net Revenue], ALL(Dim_Country)), 0)` |
| **M12** | `Product Revenue Rank` | `IF`, `HASONEVALUE`, `RANKX`, `ALL` | `IF(HASONEVALUE(Dim_Product[ProductDescription]), RANKX(ALL(Dim_Product[ProductDescription]), [Actual Product Revenue], , DESC, Dense))` |
| **M13** | `VIP Customers Revenue` | `CALCULATE`, `FILTER` | `CALCULATE([Net Revenue], FILTER(Dim_Customer, [Net Revenue] >= 10000))` |
| **M14** | `Average Line Value` | `AVERAGEX` *(Iterator)* | `AVERAGEX(Fact_Sales, Fact_Sales[LineTotal])` |
| **M15** | `YoY Growth Tier` | `SWITCH`, `TRUE`, `ISBLANK` | `SWITCH(TRUE(), ISBLANK([Previous Year Revenue]) \|\| [Previous Year Revenue] = 0, "No Prior Year", [YoY Revenue Growth %] >= 0.10, "High Growth (>=10%)", [YoY Revenue Growth %] > 0, "Moderate Growth", "Decline")` |
| **M16** | `Simulated Net Revenue` *(Bonus)* | `VAR`, `SELECTEDVALUE`, `ABS` | `([Actual Product Revenue] * (1 + PricePct)) + ShippingRevenue + (ABS([Cancelled Amount]) * ReturnCutPct)` |
| **M17** | `Revenue Impact (£)` *(Bonus)* | Delta | `[Simulated Net Revenue] - [Net Revenue]` |
| **C01** | `Dim_Product[Item Category]` | `IF` *(Calculated Column)* | `IF(Dim_Product[IsProductFlag] = TRUE(), "Actual Products", "Shipping & Fees")` |
| **C02** | `Dim_Date[Day Type]` | `IF`, `IN` *(Calculated Column)* | `IF(Dim_Date[DayName] IN {"Saturday", "Sunday"}, "Weekend", "Weekday")` |

---

## Interactive 4-Page Dashboard & 5 Key Insights

### Five Evidence-Based Business Insights
1. **Q4 Holiday Seasonality Peak:** Revenue surges sharply every September–November, peaking in **November 2011 (`£1.51M` Gross / `£1.46M` Net)** — over 2.5× February (`£0.50M`), requiring inventory and staffing ramp-up 6–8 weeks ahead of September.
2. **Severe UK & European Concentration:** **Europe generates 98.04% (`£17.74M`)** of net revenue and the **United Kingdom alone generates 84.82% (`£15.35M`)**, followed by **Ireland (`£578.3K`)**, **Netherlands (`£516.3K`)**, **Germany (`£386.4K`)**, and **France (`£311.7K`)** — highlighting EU expansion as the lowest-risk growth lever.
3. **VIP Pareto Concentration:** Registered accounts drive **86.44% (`£15.64M`)** vs. **13.56% (`£2.45M`)** for Guest checkouts. Just **226 VIP customers (`>= £10K`) generate `£9.77M` (`53.99%`)**, led by ID `18102` (`£555,924`) and ID `14646` (`£495,126`).
4. **Hero SKU Dominance & Fee Distortion:** Filtering `IsProductFlag = 1` reveals true top products — **`REGENCY CAKESTAND 3 TIER` (`£334.8K`)**, **`PARTY BUNTING` (`£148.0K`)**, and **`ASSORTED COLOUR BIRD ORNAMENT` (`£132.1K`)** — while Shipping & Fees show `£384.2K` Gross (`2.02%`) but `-£33.9K` Net due to fee reversals.
5. **Regional Return Risk & Midday Peak:** Overall cancellation rate is **4.72% (`-£896.8K`)**, jumping to **14.76% in Asia** despite `£1,065` AOV; order lines peak at **12:00 PM (`146,494` lines)** with 67% occurring between 11:00 AM and 3:00 PM.

### Report Pages Walkthrough
| Page 1: `Sales Overview` | Page 2: `Geographic Analysis` |
| :---: | :---: |
| ![Sales Overview](docs/page1_sales_overview.png) | ![Geographic Analysis](docs/page2_geographic_analysis.png) |
| **Page 3: `Products & Customers`** | **Page 4: `What-If Analysis` (Bonus)** |
| ![Products & Customers](docs/page3_products_customers.png) | ![What-If Analysis Bonus](docs/page4_what_if_bonus.png) |

---

## Bonus: Interactive What-If Scenario Analysis

Powered by two disconnected `GENERATESERIES` parameter tables (`Price Change %`: `-30%` to `+30%`, step `5%`; `Return Reduction %`: `0%` to `+50%`, step `5%`) and `SELECTEDVALUE`:

| Scenario Tested | Price Change | Return Cut | Original Net Rev | Simulated Net Rev | Revenue Impact (£) | % Change |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Scenario 1: Aggressive Promo + QA Push** | `-20%` | `+50%` | `£18,095,501.74` | `£14,918,031.46` | `-£3,177,470.28` | `-17.56%` |
| **Scenario 2: Moderate Price Lift + Return Control** | `+5%` | `+25%` | `£18,095,501.74` | `£19,226,173.99` | `+£1,130,672.25` | `+6.25%` |
| **Scenario 3: Hold Prices + Fulfillment QA Only** | `0%` | `+40%` | `£18,095,501.74` | `£18,454,226.74` | `+£358,725.00` | `+1.98%` |

---

## SQL Server vs. Power BI Validation Matrix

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
| **Average Order Value (Gross / Orders)** | `£483.81` | `£483.81` | `£0.00` | ✅ Match |
| **Average Line Value (`AVERAGEX`)** | `£18.57` | `£18.57` | `£0.00` | ✅ Match |
| **VIP Customers Revenue (226 Accounts)** | `£9,769,276.90` | `£9,769,276.90` | `£0.00` | ✅ Match |
| **Top Customer #1 (`18102` — 144 Orders)** | `£555,924` | `£555,924.29` | `£0.00` | ✅ Match |
| **Top Customer #2 (`14646` — 144 Orders)** | `£495,126` | `£495,125.56` | `£0.00` | ✅ Match |
| **Top Customer #3 (`14156` — 140 Orders)** | `£278,922` | `£278,922.15` | `£0.00` | ✅ Match |
| **ETL Row Reconciliation (`AuditID 10 & 11`)** | `1,067,371` Extracted | `974,271` Loaded + `93,100` Rejected | `0 Rows` | ✅ Match |

---

## Repository Structure

```text
online-retail-ssis-powerbi-analytics/
├── 01_Source_Data/                              # Raw primary & ISO 3166-1 reference datasets
│   ├── Retail_2009_2010.xlsx
│   ├── Retail_2010_2011.csv
│   └── Countries_ISO.csv
├── 02_SQL_Scripts/                              # Database DDL, SSIS SQL tasks & validation scripts
│   ├── 01_Create_Database_And_Tables.sql
│   ├── 02_SSIS_ControlFlow_SQL_Tasks.sql
│   └── 03_Validation_And_DAX_Check_Queries.sql
├── 03_SSIS_ETL_Solution/                        # Visual Studio SSIS ETL solution & master package
│   └── OnlineRetail_ETL/
│       └── OnlineRetail_ETL/OnlineRetail_Master_ETL.dtsx
├── 04_PowerBI_Report/                           # Power BI Desktop report (.pbix)
│   └── OnlineRetail_Sales_Dashboard.pbix
├── docs/                                        # Execution proof & dashboard screenshots
│   ├── ssis_control_flow_execution.png
│   ├── ssms_sql_validation_audit.png
│   ├── powerbi_star_schema_model.png
│   ├── page1_sales_overview.png
│   ├── page2_geographic_analysis.png
│   ├── page3_products_customers.png
│   └── page4_what_if_bonus.png
├── OnlineRetail_DW_BI_Project_Documentation-1.pdf  # Complete Cover Sheet & Technical Report
└── README.md
```

---

## Setup & Reproduction Guide

1. **Deploy the SQL Server Data Warehouse:**
   Run `02_SQL_Scripts/01_Create_Database_And_Tables.sql` in SSMS to initialize `OnlineRetail_DW`, tables, constraints, views, and `-1` Unknown members, and load `01_Source_Data/Countries_ISO.csv` into `dbo.Ref_Country_ISO`.
2. **Execute the SSIS ETL Pipeline:**
   Open `03_SSIS_ETL_Solution/OnlineRetail_ETL/OnlineRetail_ETL.slnx` in Visual Studio (SSDT), verify Connection Managers point to `01_Source_Data/` and `OnlineRetail_DW`, and execute `OnlineRetail_Master_ETL.dtsx`.
3. **Validate in SQL Server:**
   Execute `02_SQL_Scripts/03_Validation_And_DAX_Check_Queries.sql` to verify reconciled row counts and KPIs.
4. **Refresh & Explore Power BI:**
   Open `04_PowerBI_Report/OnlineRetail_Sales_Dashboard.pbix`, confirm SQL Server settings under **Home → Transform data → Data source settings**, click **Refresh**, and explore all 4 pages.

---

## Team 10 Members

**Helwan National University — Faculty of Computers and Information Technology (Level 3 | Team ID: 10 | Idea 1)**

| # | Full Name | Student ID | Role |
| :---: | :--- | :---: | :--- |
| 1 | يوسف طارق السيد سليمان | `931260001` | Team Leader |
| 2 | عبدالرحمن خالد فايز عوض | `931260199` | Team Member |
| 3 | أحمد ضياء الدين محمود | `931230078` | Team Member |
| 4 | عبدالرحمن محمد محمد لبيب | `931260050` | Team Member |
| 5 | عبدالرحمن محمود حمدي | `931251010` | Team Member |
| 6 | ابراهيم زكريا ابراهيم ريان | `931230010` | Team Member |
| 7 | أحمد إدريس مهتدي | `931240060` | Team Member |
