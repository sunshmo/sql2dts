-- 创建数据库
CREATE DATABASE IF NOT EXISTS dbname
COMMENT '包含所有Hive数据类型的示例数据库'
LOCATION '/user/hive/warehouse/dbname.db'
WITH DBPROPERTIES ('creator'='hive_admin', 'department'='analytics');

USE dbname;

-- 1. 基本表创建方式（包含所有Hive数据类型）
CREATE TABLE dbname.basic_table (
    -- 整数类型
                                    col_tinyint TINYINT COMMENT '1字节整数(-128~127)',
                                    col_smallint SMALLINT COMMENT '2字节整数(-32768~32767)',
                                    col_int INT COMMENT '4字节整数(-2147483648~2147483647)',
                                    col_bigint BIGINT COMMENT '8字节整数(-9223372036854775808~9223372036854775807)',

    -- 浮点类型
                                    col_float FLOAT COMMENT '4字节单精度浮点数',
                                    col_double DOUBLE COMMENT '8字节双精度浮点数',
                                    col_decimal DECIMAL(10,2) COMMENT '精确小数(10,2)',

    -- 布尔类型
                                    col_boolean BOOLEAN COMMENT 'TRUE/FALSE',

    -- 字符串类型
                                    col_string STRING COMMENT '不限长度字符串',
                                    col_varchar VARCHAR(100) COMMENT '变长字符串(1-65535)',
                                    col_char CHAR(10) COMMENT '定长字符串(1-255)',

    -- 日期时间类型
                                    col_date DATE COMMENT '日期(YYYY-MM-DD)',
                                    col_timestamp TIMESTAMP COMMENT '时间戳(YYYY-MM-DD HH:MM:SS.fffffffff)',
                                    col_interval INTERVAL COMMENT '时间间隔',

    -- 二进制类型
                                    col_binary BINARY COMMENT '二进制数据',

    -- 复杂类型
                                    col_array ARRAY<STRING> COMMENT '字符串数组',
                                    col_map MAP<STRING, INT> COMMENT '字符串到整数的映射',
                                    col_struct STRUCT<name:STRING, age:INT, address:STRING> COMMENT '结构体',
                                    col_union UNIONTYPE<INT, STRING, BOOLEAN> COMMENT '联合类型'
)
    COMMENT '包含所有Hive数据类型的表'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\001'
COLLECTION ITEMS TERMINATED BY '\002'
MAP KEYS TERMINATED BY '\003'
LINES TERMINATED BY '\n'
STORED AS TEXTFILE
TBLPROPERTIES ('author'='hive_dev', 'notes'='示例表');

-- 2. 外部表创建方式（指定外部位置）
CREATE EXTERNAL TABLE dbname.external_table (
    id INT,
    name STRING,
    value DOUBLE,
    tags ARRAY<STRING>,
    metadata MAP<STRING, STRING>
)
COMMENT '外部表示例'
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
    'separatorChar' = ',',
    'quoteChar' = '"',
    'escapeChar' = '\\'
)
STORED AS TEXTFILE
LOCATION '/user/hive/external/dbname/external_table'
TBLPROPERTIES ('external.table.purge'='false', 'skip.header.line.count'='1');

-- 3. 分区表创建方式（静态分区）
CREATE TABLE dbname.partitioned_table (
                                          user_id BIGINT,
                                          event_name STRING,
                                          event_value DOUBLE,
                                          device_info MAP<STRING,STRING>
)
    COMMENT '分区表示例'
PARTITIONED BY (
    dt STRING COMMENT '日期分区 YYYY-MM-DD',
    region STRING COMMENT '地区分区'
)
CLUSTERED BY (user_id) SORTED BY (event_value DESC) INTO 10 BUCKETS
STORED AS ORC
TBLPROPERTIES (
    'orc.compress'='ZLIB',
    'transactional'='true',
    'auto.purge'='true'
);

-- 4. CTAS (Create Table As Select) 方式
CREATE TABLE dbname.ctas_table
    STORED AS PARQUET
    AS
SELECT
    col_int,
    col_string,
    col_array,
    col_map
FROM dbname.basic_table
WHERE col_boolean = TRUE;

-- 5. LIKE 方式（复制表结构）
CREATE TABLE dbname.like_table LIKE dbname.basic_table
    STORED AS AVRO
    TBLPROPERTIES ('avro.schema.url'='hdfs:///schemas/basic_table.avsc');

-- 6. 事务表创建方式（ACID支持）
CREATE TABLE dbname.transactional_table (
                                            txn_id BIGINT,
                                            account_id INT,
                                            amount DECIMAL(15,2),
                                            txn_time TIMESTAMP,
                                            status STRING
)
    CLUSTERED BY (account_id) INTO 5 BUCKETS
STORED AS ORC
TBLPROPERTIES (
    'transactional'='true',
    'orc.compress'='SNAPPY',
    'orc.create.index'='true'
);

-- 7. 临时表创建方式
CREATE TEMPORARY TABLE dbname.temp_table (
    session_id STRING,
    user_data STRING,
    expires_at TIMESTAMP
)
STORED AS TEXTFILE;

-- 8. 物化视图创建方式（Hive 3.0+）
CREATE MATERIALIZED VIEW dbname.materialized_view
COMMENT '物化视图示例'
STORED AS ORC
TBLPROPERTIES ('transactional'='true')
AS
SELECT
    dt,
    region,
    COUNT(DISTINCT user_id) AS unique_users,
    AVG(event_value) AS avg_value
FROM dbname.partitioned_table
GROUP BY dt, region;

-- 9. 动态分区表创建方式
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

CREATE TABLE dbname.dynamic_partition_table (
                                                id INT,
                                                name STRING,
                                                value DOUBLE
)
    PARTITIONED BY (year INT, month INT, day INT)
STORED AS PARQUET;

-- 10. 使用自定义SerDe创建表
CREATE TABLE dbname.custom_serde_table (
                                           log_time STRING,
                                           log_level STRING,
                                           message STRING,
                                           metadata MAP<STRING, STRING>
)
    ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
    'input.regex' = '([^ ]*) ([^ ]*) ([^ ]*) (\\{.*\\})',
    'output.format.string' = '%1$s %2$s %3$s %4$s'
)
STORED AS TEXTFILE;

-- 11. 使用HBase集成创建表
CREATE TABLE dbname.hbase_table (
                                    key INT,
                                    value STRING
)
    STORED BY 'org.apache.hadoop.hive.hbase.HBaseStorageHandler'
WITH SERDEPROPERTIES (
    'hbase.columns.mapping' = ':key,cf:val'
)
TBLPROPERTIES (
    'hbase.table.name' = 'hbase_table',
    'hbase.table.default.storage.type' = 'binary'
);

-- 12. 使用JSON格式创建表
CREATE TABLE dbname.json_table (
                                   id INT,
                                   json_data STRING
)
    ROW FORMAT SERDE 'org.apache.hive.hcatalog.data.JsonSerDe'
STORED AS TEXTFILE;

-- 13. 使用ORC格式创建表（带索引）
CREATE TABLE dbname.orc_indexed_table (
                                          id INT,
                                          name STRING,
                                          value DOUBLE,
                                          tags ARRAY<STRING>
)
    STORED AS ORC
TBLPROPERTIES (
    'orc.compress'='SNAPPY',
    'orc.create.index'='true',
    'orc.bloom.filter.columns'='id,name',
    'orc.bloom.filter.fpp'='0.05'
);

-- 14. 使用Parquet格式创建表（带统计信息）
CREATE TABLE dbname.parquet_table (
                                      id INT,
                                      event_time TIMESTAMP,
                                      metric_value DOUBLE,
                                      dimensions MAP<STRING, STRING>
)
    STORED AS PARQUET
TBLPROPERTIES (
    'parquet.compression'='GZIP',
    'parquet.enable.dictionary'='true',
    'parquet.dictionary.page.size'='1048576'
);

-- 15. 使用Avro格式创建表（带Schema）
CREATE TABLE dbname.avro_table
    ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.avro.AvroSerDe'
    STORED AS INPUTFORMAT 'org.apache.hadoop.hive.ql.io.avro.AvroContainerInputFormat'
    OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.avro.AvroContainerOutputFormat'
    TBLPROPERTIES (
                      'avro.schema.url'='hdfs:///schemas/user.avsc'
);

-- 16. 使用RCFile格式创建表
CREATE TABLE dbname.rcfile_table (
                                     id INT,
                                     data STRING,
                                     values ARRAY<DOUBLE>
)
    STORED AS RCFILE;

-- 17. 使用SequenceFile格式创建表
CREATE TABLE dbname.sequencefile_table (
                                           key INT,
                                           value STRING
)
    STORED AS SEQUENCEFILE;

-- 18. 使用自定义Input/OutputFormat创建表
CREATE TABLE dbname.custom_format_table (
                                            id INT,
                                            data STRING
)
    STORED AS INPUTFORMAT 'com.example.hive.MyInputFormat'
OUTPUTFORMAT 'com.example.hive.MyOutputFormat';

-- 19. 创建带视图的表
CREATE VIEW dbname.data_view AS
SELECT
    b.col_int AS id,
    b.col_string AS name,
    p.event_name,
    p.event_value
FROM dbname.basic_table b
         JOIN dbname.partitioned_table p ON b.col_bigint = p.user_id
WHERE p.dt = '2023-01-01';

-- 20. 创建带约束的表（Hive 2.1.0+）
CREATE TABLE dbname.constrained_table (
                                          id INT PRIMARY KEY DISABLE NOVALIDATE,
                                          name STRING NOT NULL,
                                          age INT CHECK (age > 0),
                                          email STRING UNIQUE DISABLE NOVALIDATE,
                                          department_id INT,
                                          CONSTRAINT fk_dept FOREIGN KEY (department_id) REFERENCES departments(id) DISABLE NOVALIDATE
);

-- 插入数据到基本表
INSERT INTO TABLE dbname.basic_table VALUES (
    127, 32767, 2147483647, 9223372036854775807,  -- 整数
    3.4028235E38, 1.7976931348623157E308, 1234.56, -- 浮点
    TRUE,                                          -- 布尔
    '示例字符串', '变长字符串', '定长',           -- 字符串
    CURRENT_DATE, CURRENT_TIMESTAMP,               -- 日期时间
    INTERVAL '1-2' YEAR TO MONTH,                  -- 间隔
    CAST('binary data' AS BINARY),                 -- 二进制
    ARRAY('item1', 'item2', 'item3'),             -- 数组
    MAP('key1', 1, 'key2', 2),                    -- 映射
    NAMED_STRUCT('name', 'John', 'age', 30, 'address', '123 Main St'), -- 结构体
    CREATE_UNION(0, 123, NULL, NULL)               -- 联合类型
);

-- 添加分区
ALTER TABLE dbname.partitioned_table ADD PARTITION (dt='2023-01-01', region='north');
ALTER TABLE dbname.partitioned_table ADD PARTITION (dt='2023-01-01', region='south');

-- 动态分区插入
INSERT INTO TABLE dbname.dynamic_partition_table PARTITION(year, month, day)
SELECT id, name, value, YEAR(CURRENT_DATE), MONTH(CURRENT_DATE), DAY(CURRENT_DATE)
FROM dbname.basic_table;

-- 创建函数
CREATE TEMPORARY FUNCTION my_udf AS 'com.example.hive.MyUDF';
CREATE FUNCTION dbname.my_function AS 'com.example.hive.MyFunction' USING JAR 'hdfs:///libs/hive-udf.jar';

-- 创建索引（Hive 3.0+）
CREATE INDEX idx_user_id ON TABLE dbname.partitioned_table (user_id)
    AS 'COMPACT' WITH DEFERRED REBUILD;
ALTER INDEX idx_user_id ON dbname.partitioned_table REBUILD;

-- 创建角色和授权
CREATE ROLE analyst;
GRANT SELECT ON dbname.basic_table TO ROLE analyst;
GRANT ROLE analyst TO USER hive_user;