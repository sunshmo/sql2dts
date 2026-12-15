-- 创建键空间（类似数据库）
CREATE KEYSPACE IF NOT EXISTS dbname
WITH REPLICATION = {
  'class': 'SimpleStrategy',
  'replication_factor': 3
};

USE dbname;

-- 创建表（包含所有Cassandra数据类型）
CREATE TABLE users (
                       user_id UUID PRIMARY KEY,
                       username TEXT,
                       age INT,
                       height FLOAT,
                       is_active BOOLEAN,
                       registration_date TIMESTAMP,
                       last_login TIMESTAMP,
                       address MAP<TEXT, TEXT>,                  -- 键值对映射
                       phone_numbers SET<TEXT>,                  -- 唯一值集合
                       skills LIST<TEXT>,                        -- 有序列表
                       metadata BLOB,                            -- 二进制数据
                       scores FROZEN<LIST<FLOAT>>,               -- 冻结集合
                       login_history LIST<FROZEN<MAP<TEXT, TIMESTAMP>>>, -- 复杂嵌套类型
                       coordinates TUPLE<FLOAT, FLOAT>           -- 元组
) WITH comment = '用户表'
      AND compaction = { 'class': 'LeveledCompactionStrategy' }
      AND compression = { 'sstable_compression': 'LZ4Compressor' };

-- 创建二级索引
CREATE INDEX ON users (username);
CREATE INDEX ON users (is_active);
CREATE INDEX ON users (KEYS(address));      -- 对map键创建索引

-- 创建物化视图
CREATE MATERIALIZED VIEW user_by_age AS
SELECT * FROM users
WHERE age IS NOT NULL AND user_id IS NOT NULL
    PRIMARY KEY (age, user_id);

-- 插入数据
INSERT INTO users (
    user_id, username, age, height, is_active,
    registration_date, address, phone_numbers,
    skills, metadata, coordinates
) VALUES (
             uuid(), 'johndoe', 30, 175.5, true,
             toTimestamp(now()),
             { 'street': '123 Main St', 'city': 'New York' },
             { '+1234567890', '+1987654321' },
             [ 'Java', 'Python', 'SQL' ],
             textAsBlob('Some binary data'),
             (40.7128, -74.0060)
         );