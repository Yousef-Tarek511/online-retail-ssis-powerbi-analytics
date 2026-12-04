USE OnlineRetail_DW;
GO

INSERT INTO Ref_Country_ISO (CountryName, Alpha2Code, Alpha3Code, CountryCode, Region, SubRegion)
SELECT [name], [alpha_2], [alpha_3], [country_code], [region], [sub_region]
FROM Raw_Countries_ISO;
GO

DROP TABLE Raw_Countries_ISO;
GO

SELECT * FROM Ref_Country_ISO; -- للتأكد من نزول الـ 249 دولة