-- 创建数据库
CREATE DATABASE IF NOT EXISTS dbname;

USE dbname;

-- 1. 基本表创建方式（包含所有Flink SQL数据类型）
CREATE TABLE dbname.basic_table (
    -- 基本类型
                                    f_boolean BOOLEAN COMMENT '布尔类型: TRUE/FALSE',
                                    f_tinyint TINYINT COMMENT '1字节整数(-128~127)',
                                    f_smallint SMALLINT COMMENT '2字节整数(-32768~32767)',
                                    f_int INT COMMENT '4字节整数(-2147483648~2147483647)',
                                    f_bigint BIGINT COMMENT '8字节整数(-9223372036854775808~9223372036854775807)',
                                    f_float FLOAT COMMENT '4字节单精度浮点数',
                                    f_double DOUBLE COMMENT '8字节双精度浮点数',
                                    f_decimal DECIMAL(10, 2) COMMENT '精确小数(10,2)',

    -- 时间类型
                                    f_date DATE COMMENT '日期类型(YYYY-MM-DD)',
                                    f_time TIME COMMENT '时间类型(HH:MM:SS)',
                                    f_timestamp TIMESTAMP(3) COMMENT '时间戳类型(YYYY-MM-DD HH:MM:SS.fff)',
                                    f_timestamp_ltz TIMESTAMP_LTZ(3) COMMENT '本地时区时间戳',
                                    f_interval INTERVAL YEAR TO MONTH COMMENT '年月间隔',
                                    f_interval_day INTERVAL DAY TO SECOND COMMENT '日时间隔',

    -- 字符串类型
                                    f_char CHAR(10) COMMENT '定长字符串(10字符)',
                                    f_varchar VARCHAR(100) COMMENT '变长字符串(最大100字符)',
                                    f_string STRING COMMENT '不限长度字符串',

    -- 二进制类型
                                    f_binary BINARY(100) COMMENT '二进制数据(最大100字节)',
                                    f_bytes BYTES COMMENT '不限长度二进制',

    -- 复杂类型
                                    f_array ARRAY<INT> COMMENT '整数数组',
                                    f_map MAP<STRING, INT> COMMENT '字符串到整数的映射',
                                    f_multiset MULTISET<STRING> COMMENT '字符串多重集合',
                                    f_row ROW<name STRING, age INT, address ROW<city STRING, zip STRING>> COMMENT '行类型',
                                    f_raw RAW('com.example.MyClass', 'com.example.MySerializer') COMMENT '原始类型',

    -- 元数据列
                                    `metadata` STRING METADATA COMMENT '元数据列',
                                    `metadata_json` STRING METADATA FROM 'json' COMMENT 'JSON格式元数据',

    -- 计算列
                                    computed_col AS f_int * 2 COMMENT '计算列',

    -- 水印定义
                                    WATERMARK FOR f_timestamp AS f_timestamp - INTERVAL '5' SECOND COMMENT '水印策略'
) COMMENT '包含所有Flink SQL数据类型的表'
WITH (
    'connector' = 'filesystem',
    'path' = 'file:///tmp/basic_table',
    'format' = 'json'
);

-- 2. 创建Kafka源表
CREATE TABLE dbname.kafka_source (
                                     user_id BIGINT,
                                     item_id BIGINT,
                                     behavior STRING,
                                     ts TIMESTAMP(3),
                                     WATERMARK FOR ts AS ts - INTERVAL '5' SECOND
) WITH (
      'connector' = 'kafka',
      'topic' = 'user_behavior',
      'properties.bootstrap.servers' = 'kafka:9092',
      'properties.group.id' = 'flink-group',
      'scan.startup.mode' = 'earliest-offset',
      'format' = 'json'
      );

-- 3. 创建JDBC维表
CREATE TABLE dbname.jdbc_dim_table (
                                       id INT,
                                       name STRING,
                                       description STRING,
                                       PRIMARY KEY (id) NOT ENFORCED
) WITH (
      'connector' = 'jdbc',
      'url' = 'jdbc:mysql://mysql:3306/dbname',
      'table-name' = 'dim_table',
      'username' = 'user',
      'password' = 'password',
      'lookup.cache.max-rows' = '1000',
      'lookup.cache.ttl' = '60s'
      );

-- 4. 创建Elasticsearch结果表
CREATE TABLE dbname.es_sink (
                                user_id BIGINT,
                                item_count BIGINT,
                                category STRING,
                                window_start TIMESTAMP(3),
                                window_end TIMESTAMP(3),
                                PRIMARY KEY (user_id, window_start) NOT ENFORCED
) WITH (
      'connector' = 'elasticsearch-7',
      'hosts' = 'http://elasticsearch:9200',
      'index' = 'user_behavior_agg',
      'document-id.key-delimiter' = '$',
      'sink.bulk-flush.max-actions' = '1000',
      'format' = 'json'
      );

-- 5. 创建Hive兼容表
CREATE TABLE dbname.hive_table (
                                   dt STRING,
                                   hour STRING,
                                   user_id BIGINT,
                                   item_id BIGINT,
                                   behavior STRING
) PARTITIONED BY (dt, hour) WITH (
    'connector' = 'hive',
    'hive-version' = '3.1.2',
    'hive-database' = 'dbname',
    'hive-table' = 'hive_table'
);

-- 6. 创建临时表（内存表）
CREATE TEMPORARY TABLE dbname.temp_table (
    id INT,
    name STRING,
    value DOUBLE
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '10',
    'fields.id.kind' = 'sequence',
    'fields.id.start' = '1',
    'fields.id.end' = '1000'
);

-- 7. 创建CTAS (CREATE TABLE AS SELECT) 表
CREATE TABLE dbname.ctas_table
    WITH (
        'connector' = 'filesystem',
        'path' = 'file:///tmp/ctas_table',
        'format' = 'parquet'
        ) AS
SELECT
    user_id,
    COUNT(*) AS behavior_count,
    TUMBLE_START(ts, INTERVAL '1' HOUR) AS window_start
FROM dbname.kafka_source
GROUP BY
    user_id,
    TUMBLE(ts, INTERVAL '1' HOUR);

-- 8. 创建LIKE方式表（复制表结构）
CREATE TABLE dbname.like_table (
                                   LIKE dbname.basic_table (EXCLUDING OPTIONS)
WITH (
    'connector' = 'filesystem',
    'path' = 'file:///tmp/like_table',
    'format' = 'csv'
);

-- 9. 创建Upsert Kafka表
CREATE TABLE dbname.upsert_kafka (
                                     user_id BIGINT,
                                     item_count BIGINT,
                                     category STRING,
                                     PRIMARY KEY (user_id) NOT ENFORCED
) WITH (
      'connector' = 'upsert-kafka',
      'topic' = 'user_behavior_upsert',
      'properties.bootstrap.servers' = 'kafka:9092',
      'key.format' = 'json',
      'value.format' = 'json'
      );

-- 10. 创建HBase表
CREATE TABLE dbname.hbase_table (
                                    rowkey STRING,
                                    family1 ROW<col1 INT, col2 STRING>,
                                    family2 ROW<col1 DOUBLE, col2 BIGINT>,
                                    PRIMARY KEY (rowkey) NOT ENFORCED
) WITH (
      'connector' = 'hbase-2.2',
      'table-name' = 'flink_hbase_table',
      'zookeeper.quorum' = 'localhost:2181'
      );

-- 11. 创建JDBC结果表
CREATE TABLE dbname.jdbc_sink (
                                  user_id BIGINT,
                                  item_count BIGINT,
                                  window_start TIMESTAMP,
                                  window_end TIMESTAMP,
                                  PRIMARY KEY (user_id, window_start) NOT ENFORCED
) WITH (
      'connector' = 'jdbc',
      'url' = 'jdbc:mysql://mysql:3306/dbname',
      'table-name' = 'results',
      'username' = 'user',
      'password' = 'password',
      'sink.buffer-flush.max-rows' = '100',
      'sink.buffer-flush.interval' = '10s'
      );

-- 12. 创建文件系统表（多种格式）
CREATE TABLE dbname.fs_table (
                                 id INT,
                                 name STRING,
                                 value DOUBLE,
                                 event_time TIMESTAMP(3),
                                 WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
) WITH (
      'connector' = 'filesystem',
      'path' = 'file:///tmp/fs_table',
      'format' = 'parquet',
      'parquet.compression' = 'SNAPPY',
      'sink.rolling-policy.file-size' = '128MB',
      'sink.rolling-policy.rollover-interval' = '30 min'
      );

-- 13. 创建Print表（调试用）
CREATE TABLE dbname.print_table (
                                    id INT,
                                    name STRING,
                                    value DOUBLE
) WITH (
      'connector' = 'print'
      );

-- 14. 创建自定义连接器表
CREATE TABLE dbname.custom_connector_table (
                                               id INT,
                                               data STRING,
                                               event_time TIMESTAMP(3),
                                               WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
) WITH (
      'connector' = 'custom',
      'host' = 'localhost',
      'port' = '9090',
      'format' = 'json'
      );

-- 15. 创建视图
CREATE VIEW dbname.user_behavior_view AS
SELECT
    user_id,
    item_id,
    behavior,
    TUMBLE_START(ts, INTERVAL '1' HOUR) AS window_start,
    COUNT(*) AS behavior_count
FROM dbname.kafka_source
GROUP BY
    user_id,
    item_id,
    behavior,
    TUMBLE(ts, INTERVAL '1' HOUR);

-- 16. 创建临时视图
CREATE TEMPORARY VIEW dbname.temp_view AS
SELECT * FROM dbname.kafka_source WHERE behavior = 'buy';

-- 17. 创建Catalog表（Hive Catalog）
CREATE CATALOG hive_catalog WITH (
    'type' = 'hive',
    'hive-conf-dir' = '/opt/hive-conf'
);

USE CATALOG hive_catalog;

CREATE TABLE dbname.hive_catalog_table (
                                           user_id BIGINT,
                                           item_id BIGINT,
                                           behavior STRING,
                                           dt STRING,
                                           hour STRING
) PARTITIONED BY (dt, hour)
STORED AS PARQUET
TBLPROPERTIES (
    'parquet.compression' = 'SNAPPY'
);

-- 切换回默认catalog
USE CATALOG default_catalog;

-- 18. 创建函数
CREATE FUNCTION dbname.my_udf AS 'com.example.MyUDF';

CREATE TEMPORARY FUNCTION dbname.temp_udf AS 'com.example.TempUDF';

-- 19. 创建临时系统函数
CREATE TEMPORARY SYSTEM FUNCTION dbname.system_func AS 'com.example.SystemFunc';

-- 20. 创建带主键的表（CDC场景）
CREATE TABLE dbname.cdc_source (
                                   id INT,
                                   name STRING,
                                   description STRING,
                                   update_time TIMESTAMP(3),
                                   PRIMARY KEY (id) NOT ENFORCED
) WITH (
      'connector' = 'mysql-cdc',
      'hostname' = 'mysql',
      'port' = '3306',
      'username' = 'user',
      'password' = 'password',
      'database-name' = 'inventory',
      'table-name' = 'products',
      'scan.incremental.snapshot.enabled' = 'true'
      );

-- 插入数据示例（使用INSERT INTO）
INSERT INTO dbname.es_sink
SELECT
    user_id,
    COUNT(*) AS item_count,
    'all' AS category,
    TUMBLE_START(ts, INTERVAL '1' HOUR) AS window_start,
    TUMBLE_END(ts, INTERVAL '1' HOUR) AS window_end
FROM dbname.kafka_source
GROUP BY
    user_id,
    TUMBLE(ts, INTERVAL '1' HOUR);

-- 执行查询
SELECT * FROM dbname.user_behavior_view WHERE behavior_count > 10;

-- 设置表参数
ALTER TABLE dbname.kafka_source SET ('scan.startup.mode' = 'latest-offset');

-- 查看表定义
DESCRIBE dbname.basic_table;

-- 查看扩展表信息
DESCRIBE EXTENDED dbname.kafka_source;

-- 删除表
DROP TABLE IF EXISTS dbname.temp_table;

-- 删除视图
DROP VIEW IF EXISTS dbname.temp_view;

-- 删除函数
DROP FUNCTION IF EXISTS dbname.temp_udf;
