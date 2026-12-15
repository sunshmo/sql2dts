export interface DbnameBasicTable {
  number_int?: number; // 整数类型(同INT, INT4, BIGINT, INT8)
  number_float?: number; // 浮点数类型(同FLOAT4, FLOAT8, DOUBLE, REAL)
  number_decimal?: number; // 精确小数(10,2)
  number_numeric?: number; // 数值类型(同DECIMAL)
  string_varchar?: string; // 变长字符串(1-16,777,216字节)
  string_char?: string; // 定长字符串(1-16,777,216字节)
  string_text?: string; // 文本类型(同VARCHAR)
  string_binary?: Buffer; // 二进制数据(最大8MB)
  string_varbinary?: Buffer; // 变长二进制数据(最大8MB)
  boolean_col?: boolean; // 布尔值(TRUE/FALSE)
  date_col?: string; // 日期(0001-01-01到9999-12-31)
  time_col?: string; // 时间(00:00:00到23:59:59.999999999)
  datetime_col?: string; // 日期时间(同TIMESTAMP_NTZ)
  timestamp_ntz?: string; // 不带时区的时间戳
  timestamp_ltz?: string; // 本地时区的时间戳
  timestamp_tz?: string; // 带时区的时间戳
  variant_col?: Record<string, any>; // 半结构化数据(JSON, XML等)
  object_col?: Record<string, any>; // 键值对对象
  array_col?: any[]; // 数组类型
  geography_col?: string; // 地理空间数据(WGS84)
  uuid_col?: any; // UUID类型
  id: number; // 主键约束
  unique_col?: string; // 唯一约束
  not_null_col: string; // 非空约束
  default_col?: string; // 默认值
  generated_col?: string; // 生成列
  tagged_col?: string; // 带标签的列
  new_column?: string; // 新增列
}

export interface DbnameTempTable {
  session_id?: string;
  user_data?: Record<string, any>;
  expires_at?: string;
}

export interface DbnameExternalS3Table {
  id?: number;
  name?: string;
  date?: string;
}

export interface DbnameCtasTable {
  id?: number;
  string_varchar?: string;
  date_col?: string;
  customer_id?: any;
  load_time?: any;
}

export interface DbnameLikeTable {
  number_int?: number; // 整数类型(同INT, INT4, BIGINT, INT8)
  number_float?: number; // 浮点数类型(同FLOAT4, FLOAT8, DOUBLE, REAL)
  number_decimal?: number; // 精确小数(10,2)
  number_numeric?: number; // 数值类型(同DECIMAL)
  string_varchar?: string; // 变长字符串(1-16,777,216字节)
  string_char?: string; // 定长字符串(1-16,777,216字节)
  string_text?: string; // 文本类型(同VARCHAR)
  string_binary?: Buffer; // 二进制数据(最大8MB)
  string_varbinary?: Buffer; // 变长二进制数据(最大8MB)
  boolean_col?: boolean; // 布尔值(TRUE/FALSE)
  date_col?: string; // 日期(0001-01-01到9999-12-31)
  time_col?: string; // 时间(00:00:00到23:59:59.999999999)
  datetime_col?: string; // 日期时间(同TIMESTAMP_NTZ)
  timestamp_ntz?: string; // 不带时区的时间戳
  timestamp_ltz?: string; // 本地时区的时间戳
  timestamp_tz?: string; // 带时区的时间戳
  variant_col?: Record<string, any>; // 半结构化数据(JSON, XML等)
  object_col?: Record<string, any>; // 键值对对象
  array_col?: any[]; // 数组类型
  geography_col?: string; // 地理空间数据(WGS84)
  uuid_col?: any; // UUID类型
  id: number; // 主键约束
  unique_col?: string; // 唯一约束
  not_null_col: string; // 非空约束
  default_col?: string; // 默认值
  generated_col?: string; // 生成列
  tagged_col?: string; // 带标签的列
}

export interface DbnamePartitionedTable {
  id?: number;
  event_name?: string;
  event_time?: string;
  event_value?: number;
  country_code?: string;
}

export interface DbnameTempView {
  number_int?: number; // 整数类型(同INT, INT4, BIGINT, INT8)
  number_float?: number; // 浮点数类型(同FLOAT4, FLOAT8, DOUBLE, REAL)
  number_decimal?: number; // 精确小数(10,2)
  number_numeric?: number; // 数值类型(同DECIMAL)
  string_varchar?: string; // 变长字符串(1-16,777,216字节)
  string_char?: string; // 定长字符串(1-16,777,216字节)
  string_text?: string; // 文本类型(同VARCHAR)
  string_binary?: Buffer; // 二进制数据(最大8MB)
  string_varbinary?: Buffer; // 变长二进制数据(最大8MB)
  boolean_col?: boolean; // 布尔值(TRUE/FALSE)
  date_col?: string; // 日期(0001-01-01到9999-12-31)
  time_col?: string; // 时间(00:00:00到23:59:59.999999999)
  datetime_col?: string; // 日期时间(同TIMESTAMP_NTZ)
  timestamp_ntz?: string; // 不带时区的时间戳
  timestamp_ltz?: string; // 本地时区的时间戳
  timestamp_tz?: string; // 带时区的时间戳
  variant_col?: Record<string, any>; // 半结构化数据(JSON, XML等)
  object_col?: Record<string, any>; // 键值对对象
  array_col?: any[]; // 数组类型
  geography_col?: string; // 地理空间数据(WGS84)
  uuid_col?: any; // UUID类型
  id: number; // 主键约束
  unique_col?: string; // 唯一约束
  not_null_col: string; // 非空约束
  default_col?: string; // 默认值
  generated_col?: string; // 生成列
  tagged_col?: string; // 带标签的列
  new_column?: string; // 新增列
}
