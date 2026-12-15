-- 创建数据库
CREATE DATABASE dbname;

-- 使用数据库
USE dbname;

-- 1. 基本表创建方式（包含所有Spanner数据类型）
CREATE TABLE dbname.basic_table (
    -- 整数类型
                                    id INT64 NOT NULL,                               -- 64位整数
                                    int_col INT64,                                   -- 64位整数(同INT, BIGINT)
                                    small_int_col INT64,                             -- 通常使用INT64表示所有整数

    -- 浮点类型
                                    float_col FLOAT64,                               -- 64位浮点数(同DOUBLE)
                                    numeric_col NUMERIC,                             -- 精确小数(38位精度, 9位小数)

    -- 布尔类型
                                    bool_col BOOL,                                   -- TRUE/FALSE

    -- 字符串类型
                                    string_col STRING(MAX),                          -- 可变长度字符串(最大10MB)
                                    fixed_string_col STRING(100),                    -- 固定长度字符串(1-2621440字节)
                                    bytes_col BYTES(MAX),                            -- 二进制数据(最大10MB)

    -- 日期时间类型
                                    date_col DATE,                                   -- 日期(0001-01-01到9999-12-31)
                                    timestamp_col TIMESTAMP,                         -- 时间戳(精度微秒)

    -- 数组类型
                                    int_array_col ARRAY<INT64>,                      -- 整数数组
                                    string_array_col ARRAY<STRING(100)>,             -- 字符串数组
                                    bool_array_col ARRAY<BOOL>,                      -- 布尔数组
                                    timestamp_array_col ARRAY<TIMESTAMP>,            -- 时间戳数组

    -- JSON类型
                                    json_col JSON,                                   -- JSON数据(Spanner 5.0+)

    -- 提交时间戳（特殊列）
                                    last_updated TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp=true),

    -- 主键定义
                                    PRIMARY KEY (id)
) PRIMARY KEY (id);

-- 2. 创建带有外键的表
CREATE TABLE dbname.related_table (
                                      related_id INT64 NOT NULL,
                                      basic_id INT64 NOT NULL,
                                      description STRING(MAX),
                                      created_at TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp=true),

    -- 主键和外键约束
                                      PRIMARY KEY (related_id),
                                      CONSTRAINT fk_basic_table FOREIGN KEY (basic_id) REFERENCES dbname.basic_table (id)
);

-- 3. 创建带有索引的表
CREATE TABLE dbname.indexed_table (
                                      user_id INT64 NOT NULL,
                                      username STRING(100) NOT NULL,
                                      email STRING(100),
                                      signup_date DATE,
                                      active BOOL,

                                      PRIMARY KEY (user_id)
);

-- 创建二级索引
CREATE INDEX idx_indexed_table_username ON dbname.indexed_table (username);

-- 创建唯一索引
CREATE UNIQUE INDEX idx_indexed_table_email ON dbname.indexed_table (email);

-- 4. 创建交错表（INTERLEAVE）
CREATE TABLE dbname.interleaved_table (
                                          basic_id INT64 NOT NULL,
                                          interleaved_id INT64 NOT NULL,
                                          data STRING(MAX),
                                          created_at TIMESTAMP NOT NULL OPTIONS (allow_commit_timestamp=true),

                                          PRIMARY KEY (basic_id, interleaved_id)
) INTERLEAVE IN PARENT dbname.basic_table ON DELETE CASCADE;

-- 5. 创建变更流（Change Stream）
CREATE CHANGE STREAM dbname.all_changes
FOR ALL OPTIONS (
    retention_period = '7d',
    value_capture_type = 'NEW_ROW'
);

-- 6. 创建表的变更流
CREATE CHANGE STREAM dbname.basic_table_changes
FOR dbname.basic_table, dbname.related_table
OPTIONS (
    retention_period = '3d'
);

-- 7. 创建视图
CREATE VIEW dbname.active_users AS
SELECT user_id, username, email
FROM dbname.indexed_table
WHERE active = TRUE;

-- 8. 创建带有生成列的表
CREATE TABLE dbname.generated_columns_table (
                                                id INT64 NOT NULL,
                                                first_name STRING(100),
                                                last_name STRING(100),
                                                full_name STRING(200) AS (COALESCE(first_name, '') || ' ' || COALESCE(last_name, '')) STORED,
                                                birth_date DATE,
                                                age INT64 AS (DATE_DIFF(CURRENT_DATE(), birth_date, YEAR)) STORED,

                                                PRIMARY KEY (id)
);

-- 9. 创建带有默认值的表
CREATE TABLE dbname.default_values_table (
                                             id INT64 NOT NULL,
                                             name STRING(100) DEFAULT 'Unknown',
                                             created_at TIMESTAMP DEFAULT (CURRENT_TIMESTAMP()),
                                             is_active BOOL DEFAULT TRUE,
                                             counter INT64 DEFAULT 0,

                                             PRIMARY KEY (id)
);

-- 10. 创建临时表（Spanner不支持真正的临时表，但可以创建会话级临时表）
-- 注意：Spanner没有真正的临时表，可以使用普通表并手动清理

-- 11. 创建带有TTL的表（自动删除过期数据）
CREATE TABLE dbname.ttl_table (
                                  id INT64 NOT NULL,
                                  data STRING(MAX),
                                  expire_time TIMESTAMP NOT NULL,

                                  PRIMARY KEY (id)
) TTL INTERVAL 30 DAY ON expire_time;

-- 插入数据示例
INSERT INTO dbname.basic_table (
    id, int_col, small_int_col, float_col, numeric_col, bool_col,
    string_col, fixed_string_col, bytes_col, date_col, timestamp_col,
    int_array_col, string_array_col, bool_array_col, timestamp_array_col,
    json_col, last_updated
) VALUES (
             1, 123456789, 12345, 3.1415926535, 123456789.987654321, TRUE,
             '这是一个字符串', '固定长度', b'bytes_data', '2023-01-01', CURRENT_TIMESTAMP(),
             [1, 2, 3, 4, 5], ['a', 'b', 'c'], [TRUE, FALSE, TRUE], [CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()],
             JSON '{"name": "John", "age": 30, "active": true}', PENDING_COMMIT_TIMESTAMP()
         );

-- 批量插入数据
INSERT INTO dbname.basic_table (
    id, int_col, string_col, date_col, last_updated
)
SELECT
    i,
    MOD(i, 1000),
    CONCAT('Item ', CAST(i AS STRING)),
    DATE_ADD(DATE '2023-01-01', INTERVAL i DAY),
    PENDING_COMMIT_TIMESTAMP()
FROM UNNEST(GENERATE_ARRAY(1, 1000)) AS i;

-- 更新数据
UPDATE dbname.basic_table
SET string_col = '更新后的字符串',
    last_updated = PENDING_COMMIT_TIMESTAMP()
WHERE id = 1;

-- 删除数据
DELETE FROM dbname.basic_table WHERE id = 100;

-- 修改表结构（添加列）
ALTER TABLE dbname.basic_table ADD COLUMN new_column STRING(100);

-- 修改表结构（修改列）
ALTER TABLE dbname.basic_table ALTER COLUMN new_column STRING(200);

-- 修改表结构（删除列）
ALTER TABLE dbname.basic_table DROP COLUMN new_column;

-- 创建索引（已有表）
CREATE INDEX idx_basic_table_date ON dbname.basic_table (date_col);

-- 创建存储索引（STROING INDEX）
CREATE INDEX idx_basic_table_string ON dbname.basic_table (string_col) STORING (bool_col, float_col);

-- 删除索引
DROP INDEX idx_basic_table_date;

-- 删除表
DROP TABLE dbname.related_table;

-- 删除变更流
DROP CHANGE STREAM dbname.basic_table_changes;

-- 删除数据库
-- 注意：在实际操作中，删除数据库通常使用gcloud或控制台
-- DROP DATABASE dbname;