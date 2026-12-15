-- Create the database with modern settings
CREATE DATABASE dbname
CONTAINMENT = NONE
ON PRIMARY
(
    NAME = N'dbname',
    FILENAME = N'C:\Data\dbname.mdf',
    SIZE = 128MB,
    FILEGROWTH = 64MB
)
LOG ON
(
    NAME = N'dbname_log',
    FILENAME = N'C:\Data\dbname_log.ldf',
    SIZE = 64MB,
    FILEGROWTH = 32MB
);
GO

USE dbname;
GO

-- Table with exact numeric types
CREATE TABLE dbo.ExactNumericTypes (
                                       Id INT IDENTITY(1,1) PRIMARY KEY,
                                       BigIntColumn BIGINT,
                                       IntColumn INT,
                                       SmallIntColumn SMALLINT,
                                       TinyIntColumn TINYINT,
                                       BitColumn BIT,
                                       DecimalColumn DECIMAL(10,2),
                                       NumericColumn NUMERIC(8,4),
                                       MoneyColumn MONEY,
                                       SmallMoneyColumn SMALLMONEY
);
GO

-- Table with approximate numeric types
CREATE TABLE dbo.ApproximateNumericTypes (
                                             Id INT IDENTITY(1,1) PRIMARY KEY,
                                             FloatColumn1 FLOAT(24),  -- Equivalent to REAL
                                             FloatColumn2 FLOAT(53),  -- Standard DOUBLE PRECISION
                                             RealColumn REAL
);
GO

-- Table with date and time types
CREATE TABLE dbo.DateTimeTypes (
                                   Id INT IDENTITY(1,1) PRIMARY KEY,
                                   DateColumn DATE,
                                   TimeColumn TIME(3),
                                   DateTimeColumn DATETIME,
                                   DateTime2Column DATETIME2(4),
                                   SmallDateTimeColumn SMALLDATETIME,
                                   DateTimeOffsetColumn DATETIMEOFFSET(2),
                                   YearColumn AS (YEAR(DateColumn))  -- Computed column
);
GO

-- Table with character string types
CREATE TABLE dbo.CharacterStringTypes (
                                          Id INT IDENTITY(1,1) PRIMARY KEY,
                                          CharColumn CHAR(10),
                                          VarCharColumn VARCHAR(255),
                                          VarCharMaxColumn VARCHAR(MAX),
    TextColumn TEXT  -- Legacy type, prefer VARCHAR(MAX)
);
GO

-- Table with Unicode character string types
CREATE TABLE dbo.UnicodeStringTypes (
                                        Id INT IDENTITY(1,1) PRIMARY KEY,
                                        NCharColumn NCHAR(10),
                                        NVarCharColumn NVARCHAR(100),
                                        NVarCharMaxColumn NVARCHAR(MAX),
                                        NTextColumn NTEXT  -- Legacy type, prefer NVARCHAR(MAX)
);
GO

-- Table with binary string types
CREATE TABLE dbo.BinaryStringTypes (
                                       Id INT IDENTITY(1,1) PRIMARY KEY,
                                       BinaryColumn BINARY(50),
                                       VarBinaryColumn VARBINARY(100),
                                       VarBinaryMaxColumn VARBINARY(MAX),
                                       ImageColumn IMAGE  -- Legacy type, prefer VARBINARY(MAX)
);
GO

-- Table with special data types
CREATE TABLE dbo.SpecialTypes (
                                  Id INT IDENTITY(1,1) PRIMARY KEY,
                                  RowVersionColumn ROWVERSION,  -- Automatically generated
                                  UniqueIdentifierColumn UNIQUEIDENTIFIER DEFAULT NEWID(),
                                  SqlVariantColumn SQL_VARIANT,
                                  HierarchyIdColumn HIERARCHYID,
                                  GeometryColumn GEOMETRY,
                                  GeographyColumn GEOGRAPHY,
                                  XmlColumn XML,
                                  JsonColumn NVARCHAR(MAX) CHECK (ISJSON(JsonColumn) = 1)
);
GO

-- Table with temporal (system-versioned) features
CREATE TABLE dbo.TemporalTypes (
                                   Id INT IDENTITY(1,1) PRIMARY KEY,
                                   ProductName NVARCHAR(100) NOT NULL,
                                   Price DECIMAL(10,2) NOT NULL,
                                   ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN NOT NULL,
                                   ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN NOT NULL,
                                   PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo)
)
    WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.TemporalTypesHistory));
GO

-- Table with FILESTREAM data
CREATE TABLE dbo.FileStreamTypes (
                                     Id UNIQUEIDENTIFIER ROWGUIDCOL NOT NULL UNIQUE DEFAULT NEWID(),
                                     FileName NVARCHAR(100) NOT NULL,
                                     FileData VARBINARY(MAX) FILESTREAM NULL,
                                     FileSize AS (DATALENGTH(FileData))  -- Computed column
);
GO

-- Table with sparse columns
CREATE TABLE dbo.SparseTypes (
                                 Id INT IDENTITY(1,1) PRIMARY KEY,
                                 RegularColumn NVARCHAR(100) NOT NULL,
                                 SparseColumn1 NVARCHAR(100) SPARSE NULL,
                                 SparseColumn2 INT SPARSE NULL,
                                 SparseColumn3 DATETIME SPARSE NULL,
    -- Column set that combines all sparse columns
                                 AllSparseColumns XML COLUMN_SET FOR ALL_SPARSE_COLUMNS
);
GO

-- Table with memory-optimized features (requires MEMORY_OPTIMIZED=ON database setting)
/*
CREATE TABLE dbo.MemoryOptimizedTypes (
    Id INT NOT NULL PRIMARY KEY NONCLUSTERED,
    Description NVARCHAR(100) NOT NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    INDEX IX_Description HASH (Description) WITH (BUCKET_COUNT = 1024)
) WITH (MEMORY_OPTIMIZED = ON, DURABILITY = SCHEMA_AND_DATA);
GO
*/

-- Table with graph features (nodes)
CREATE TABLE dbo.PersonNode (
                                Id INT PRIMARY KEY,
                                Name NVARCHAR(100) NOT NULL,
                                Age INT
) AS NODE;
GO

-- Table with graph features (edges)
CREATE TABLE dbo.FriendEdge (
                                Since DATETIME
) AS EDGE;
GO

-- Table with partition function/scheme (example)
CREATE PARTITION FUNCTION myDateRangePF (DATE)
AS RANGE RIGHT FOR VALUES
('2020-01-01', '2021-01-01', '2022-01-01', '2023-01-01');
GO

CREATE PARTITION SCHEME myDateRangePS
AS PARTITION myDateRangePF
TO (fg1, fg2, fg3, fg4, fg5);
GO

CREATE TABLE dbo.PartitionedTable (
                                      Id INT IDENTITY(1,1),
                                      EventDate DATE NOT NULL,
                                      EventData NVARCHAR(1000),
                                      CONSTRAINT PK_PartitionedTable PRIMARY KEY (Id, EventDate)
) ON myDateRangePS(EventDate);
GO

-- Create a view that demonstrates system metadata
CREATE VIEW dbo.DatabaseTypeSummary AS
SELECT
    t.name AS TableName,
    c.name AS ColumnName,
    ty.name AS DataType,
    c.max_length,
    c.precision,
    c.scale,
    c.is_nullable,
    c.is_identity,
    c.is_computed
FROM
    sys.tables t
        JOIN
    sys.columns c ON t.object_id = c.object_id
        JOIN
    sys.types ty ON c.user_type_id = ty.user_type_id
WHERE
    t.is_ms_shipped = 0
ORDER BY
    t.name, c.column_id;
GO

-- Create a stored procedure to insert test data
CREATE PROCEDURE dbo.InsertTestData
    AS
BEGIN
    SET NOCOUNT ON;

    -- Insert into exact numeric types
INSERT INTO dbo.ExactNumericTypes (
    BigIntColumn, IntColumn, SmallIntColumn, TinyIntColumn,
    BitColumn, DecimalColumn, NumericColumn, MoneyColumn, SmallMoneyColumn
)
VALUES (
           9223372036854775807, 2147483647, 32767, 255,
           1, 1234567.89, 1234.5678, 999999.99, 9999.99
       );

-- Insert into approximate numeric types
INSERT INTO dbo.ApproximateNumericTypes (FloatColumn1, FloatColumn2, RealColumn)
VALUES (3.40282E38, 1.7976931348623157E308, 3.40282E38);

-- Insert into date/time types
INSERT INTO dbo.DateTimeTypes (DateColumn, TimeColumn, DateTimeColumn, DateTime2Column, SmallDateTimeColumn, DateTimeOffsetColumn)
VALUES (
           GETDATE(), CAST(GETDATE() AS TIME), GETDATE(), SYSDATETIME(),
           CAST(GETDATE() AS SMALLDATETIME), SYSDATETIMEOFFSET()
       );

-- Insert into character types
INSERT INTO dbo.CharacterStringTypes (CharColumn, VarCharColumn, VarCharMaxColumn, TextColumn)
VALUES ('Fixed', 'Variable', REPLICATE('MAX ', 1000), 'Legacy text data');

-- Insert into Unicode types
INSERT INTO dbo.UnicodeStringTypes (NCharColumn, NVarCharColumn, NVarCharMaxColumn, NTextColumn)
VALUES (N'固定', N'可变Unicode', N'MAX Unicode ' + REPLICATE(N'数据', 500), N'传统Unicode文本');

-- Insert into special types
INSERT INTO dbo.SpecialTypes (UniqueIdentifierColumn, SqlVariantColumn, HierarchyIdColumn, GeometryColumn, GeographyColumn, XmlColumn, JsonColumn)
VALUES (
           NEWID(),
           CAST(123.45 AS SQL_VARIANT),
           hierarchyid::GetRoot(),
           geometry::STGeomFromText('LINESTRING (100 100, 20 180, 180 180)', 0),
           geography::Point(47.65100, -122.34900, 4326),
           '<root><item id="1"/><item id="2"/></root>',
           '{"name":"John", "age":30, "cars":["Ford", "BMW", "Fiat"]}'
       );
END;
GO

-- Execute the stored procedure to populate tables
EXEC dbo.InsertTestData;
GO

-- Create a function to demonstrate JSON capabilities
CREATE FUNCTION dbo.GetJsonValue(@json NVARCHAR(MAX), @key NVARCHAR(100))
    RETURNS NVARCHAR(MAX)
                    AS
BEGIN
RETURN JSON_VALUE(@json, CONCAT('$."', @key, '"'));
END;
GO

-- Create a trigger for demonstration
CREATE TRIGGER dbo.TemporalTypes_Update
    ON dbo.TemporalTypes
    AFTER UPDATE
              AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO dbo.AuditLog (TableName, Action, RecordId, ChangeDate)
SELECT 'TemporalTypes', 'UPDATE', inserted.Id, GETDATE()
FROM inserted;
END;
GO

-- Create a sequence (alternative to identity)
CREATE SEQUENCE dbo.CustomSequence
    AS INT
    START WITH 1000
    INCREMENT BY 5
    MINVALUE 1000
    MAXVALUE 999999
    CYCLE;
GO
