-- CREATE Calender VIEW

CREATE VIEW gold.calendar
AS 
SELECT * FROM OPENROWSET (
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Calendar/',
    FORMAT = 'PARQUET'
) AS T


-- Create Customers VIEW

CREATE VIEW gold.customers
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-data-storage.dfs.core.windows.net/silver/Customers/',
    FORMAT = 'PARQUET'
) AS T


-- Create Product_Categories VIEW

CREATE VIEW gold.Product_Categories
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Product_Categories/',
    FORMAT = 'PARQUET'
) AS T


-- Create Product_Subcategories VIEW

CREATE VIEW gold.Product_Subcategories
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Product_Subcategories/',
    FORMAT = 'PARQUET'
) AS T



-- Create Products VIEW

CREATE VIEW gold.Products
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Products/',
    FORMAT = 'PARQUET'
) AS T



-- Create Returns VIEW

CREATE VIEW gold.Returns
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Returns/',
    FORMAT = 'PARQUET'
) AS T



-- Create Sales VIEW

CREATE VIEW gold.Sales
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Sales/',
    FORMAT = 'PARQUET'
) AS T



-- Create Territories VIEW

CREATE VIEW gold.Territories
AS
SELECT * FROM OPENROWSET(
    BULK 'https://aw-project-storage.dfs.core.windows.net/silver/Territories/',
    FORMAT = 'PARQUET'
) AS T

