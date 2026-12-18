# DAX Measures & Calculated Columns Quick Reference

Project: **Online Retail II (`OnlineRetail_DW`)** — Team 10 (Idea 1)

## Calculated Columns (2)
| ID | Table | Column | Formula |
| :---: | :--- | :--- | :--- |
| **C01** | `Dim_Product` | `Item Category` | `IF(Dim_Product[IsProductFlag] = TRUE(), "Actual Products", "Shipping & Fees")` |
| **C02** | `Dim_Date` | `Day Type` | `IF(Dim_Date[DayName] IN {"Saturday", "Sunday"}, "Weekend", "Weekday")` |

## Core Measures (15) & Bonus What-If Measures (2)
| ID | Measure | Format | Formula |
| :---: | :--- | :--- | :--- |
| **M01** | `Gross Sales` | `£#,0` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Valid")` |
| **M02** | `Cancelled Amount` | `£#,0` | `CALCULATE(SUM(Fact_Sales[LineTotal]), Fact_Sales[OrderStatus] = "Cancelled")` |
| **M03** | `Net Revenue` | `£#,0` | `SUM(Fact_Sales[LineTotal])` |
| **M04** | `Actual Product Revenue` | `£#,0` | `CALCULATE([Net Revenue], Dim_Product[IsProductFlag] = TRUE())` |
| **M05** | `Total Orders` | `#,0` | `CALCULATE(DISTINCTCOUNT(Fact_Sales[InvoiceNo]), Fact_Sales[OrderStatus] = "Valid")` |
| **M06** | `Cancellation Rate %` | `0.00%` | `DIVIDE(ABS([Cancelled Amount]), [Gross Sales], 0)` |
| **M07** | `Average Order Value` | `£#,0.00` | `DIVIDE([Gross Sales], [Total Orders], 0)` |
| **M08** | `Previous Year Revenue` | `£#,0.00` | `CALCULATE([Net Revenue], SAMEPERIODLASTYEAR(Dim_Date[Date]))` |
| **M09** | `YoY Revenue Growth %` | `0.00%` | `VAR CurrentRev = [Net Revenue] VAR PrevRev = [Previous Year Revenue] RETURN DIVIDE(CurrentRev - PrevRev, PrevRev, 0)` |
| **M10** | `YTD Net Revenue` | `£#,0.00` | `TOTALYTD([Net Revenue], Dim_Date[Date])` |
| **M11** | `% of Total Country Revenue` | `0.00%` | `DIVIDE([Net Revenue], CALCULATE([Net Revenue], ALL(Dim_Country)), 0)` |
| **M12** | `Product Revenue Rank` | `0` | `IF(HASONEVALUE(Dim_Product[ProductDescription]), RANKX(ALL(Dim_Product[ProductDescription]), [Actual Product Revenue], , DESC, Dense))` |
| **M13** | `VIP Customers Revenue` | `£#,0.00` | `CALCULATE([Net Revenue], FILTER(Dim_Customer, [Net Revenue] >= 10000))` |
| **M14** | `Average Line Value` | `£#,0.00` | `AVERAGEX(Fact_Sales, Fact_Sales[LineTotal])` |
| **M15** | `YoY Growth Tier` | Text | `SWITCH(TRUE(), ISBLANK([Previous Year Revenue]) \|\| [Previous Year Revenue] = 0, "No Prior Year", [YoY Revenue Growth %] >= 0.10, "High Growth (>=10%)", [YoY Revenue Growth %] > 0, "Moderate Growth", "Decline")` |
| **M16** | `Simulated Net Revenue` *(Bonus)* | `£#,0` | `VAR PricePct = SELECTEDVALUE('Price Change %'[Price Change %], 0)/100 VAR ReturnCutPct = SELECTEDVALUE('Return Reduction %'[Return Reduction %], 0)/100 VAR ShippingRevenue = [Net Revenue] - [Actual Product Revenue] VAR SavedCancellations = ABS([Cancelled Amount]) * ReturnCutPct RETURN ([Actual Product Revenue] * (1 + PricePct)) + ShippingRevenue + SavedCancellations` |
| **M17** | `Revenue Impact (£)` *(Bonus)* | `£#,0` | `[Simulated Net Revenue] - [Net Revenue]` |
