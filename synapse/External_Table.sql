
-- 1. DATABASE SCOPED CREDENTIAL

CREATE DATABASE SCOPED CREDENTIAL mycred
WITH IDENTITY = 'Managed Identity';

-- 2. EXTERNAL DATA SOURCE
--Connection to ADLS.

CREATE EXTERNAL DATA SOURCE silver_source
WITH (
    LOCATION = 'https://aw-project-storage.blob.core.windows.net/silver',
    CREDENTIAL = mycred
);


CREATE EXTERNAL DATA SOURCE gold_source
WITH (
    LOCATION = 'https://aw-project-storage.blob.core.windows.net/gold',
    CREDENTIAL = mycred
);


-- 3. EXTERNAL FILE FORMAT
-- Defines parquet/csv/delta format.


CREATE EXTERNAL FILE FORMAT parquet_format
WITH (
    FORMAT_TYPE = PARQUET,
    DATA_COMPRESSION = 'org.apache.hadoop.io.compress.SnappyCodec'
);



-- 4. CREATE EXTERNAL TABLE


CREATE EXTERNAL TABLE gold.ExtSales 
WITH (
    LOCATION = 'ExtSales/',
    DATA_SOURCE = gold_source,
    FILE_FORMAT = parquet_format
)
AS 
SELECT * FROM gold.sales;



SELECT * FROM gold.ExtSales;


