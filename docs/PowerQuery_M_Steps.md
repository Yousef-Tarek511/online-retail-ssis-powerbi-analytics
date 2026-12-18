# Power Query (M) Transformations & SSIS Responsibility Split

All transformations below are applied directly in Power Query on top of the governed SQL Server warehouse (`OnlineRetail_DW`).

## 1. Applied Power Query Steps (5 Meaningful Operations)

### `Fact_Sales`
```powerquery
let
  Source = Sql.Database("YOUSEFGHANEM\YOUSEF", "OnlineRetail_DW"),
  #"Navigation 1" = Source{[Schema = "dbo", Item = "Fact_Sales"]}[Data],
  #"Inserted date" = Table.AddColumn(#"Navigation 1", "Date", each DateTime.Date([InvoiceDate]), type date),
  #"Renamed columns" = Table.RenameColumns(#"Inserted date", {{"Date", "OrderDate"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"UnitPrice", Currency.Type}, {"LineTotal", Currency.Type}}),
  #"Inserted hour" = Table.AddColumn(#"Changed column type", "Hour", each Time.Hour([InvoiceDate]), Int64.Type)
in
  #"Inserted hour"
```

### `Dim_Country`
```powerquery
let
  Source = Sql.Database("YOUSEFGHANEM\YOUSEF", "OnlineRetail_DW"),
  #"Navigation 1" = Source{[Schema = "dbo", Item = "Dim_Country"]}[Data],
  #"Inserted conditional column" = Table.AddColumn(#"Navigation 1", "MarketType", each if [CountryName] = "United Kingdom of Great Britain and Northern Ireland" then "Domestic (UK)" else "International")
in
  #"Inserted conditional column"
```

## 2. Layer Responsibility Split (No Redundant Work)

| Layer | Responsibility |
| :--- | :--- |
| **SSIS + SQL Server** | Multi-source ingestion (Excel + pipe CSV), type normalization, `Union All`, ISO 3166-1 country enrichment, SKU deduplication & `IsProductFlag`, surrogate key lookups with `-1` Unknown fallback, `OrderStatus` & `LineTotal` derivation, `Conditional Split` error quarantine, and `ETL_Audit_Log` tracking. |
| **Power Query (M)** | BI-layer semantic shaping: `OrderDate` extraction for `Dim_Date` join, column renaming, Fixed Decimal `Currency.Type` precision, `Hour` extraction for intraday analysis, and `MarketType` conditional segmentation. |
