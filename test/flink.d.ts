export interface DbnameBasicTable {
  f_boolean?: boolean; // 布尔类型: TRUE/FALSE
  f_tinyint?: number; // 1字节整数(-128~127)
  f_smallint?: number; // 2字节整数(-32768~32767)
  f_int?: number; // 4字节整数(-2147483648~2147483647)
  f_bigint?: number; // 8字节整数(-9223372036854775808~9223372036854775807)
  f_float?: number; // 4字节单精度浮点数
  f_double?: number; // 8字节双精度浮点数
  f_decimal?: number; // 精确小数(10,2)
  f_date?: string; // 日期类型(YYYY-MM-DD)
  f_time?: string; // 时间类型(HH:MM:SS)
  f_timestamp?: string; // 时间戳类型(YYYY-MM-DD HH:MM:SS.fff)
  f_timestamp_ltz?: string; // 本地时区时间戳
  f_interval?: any; // 年月间隔
  f_interval_day?: any; // 日时间隔
  f_char?: string; // 定长字符串(10字符)
  f_varchar?: string; // 变长字符串(最大100字符)
  f_string?: string; // 不限长度字符串
  f_binary?: Buffer; // 二进制数据(最大100字节)
  f_bytes?: Buffer; // 不限长度二进制
  f_array?: number[]; // 整数数组
  f_map?: { [key: string]: number }; // 字符串到整数的映射
  f_multiset?: string[]; // 字符串多重集合
  f_row?: { name: string; age: number; address: { city: string; zip: string } }; // 行类型
  f_raw?: any; // 原始类型
  metadata?: string; // 元数据列
  metadata_json?: string; // JSON格式元数据
  computed_col?: any; // 计算列
}

export interface DbnameKafkaSource {
  user_id?: number;
  item_id?: number;
  behavior?: string;
  ts?: string;
}

export interface DbnameJdbcDimTable {
  id: number;
  name?: string;
  description?: string;
}

export interface DbnameEsSink {
  user_id: number;
  item_count?: number;
  category?: string;
  window_start: string;
  window_end?: string;
}

export interface DbnameHiveTable {
  dt?: string;
  hour?: string;
  user_id?: number;
  item_id?: number;
  behavior?: string;
}

export interface DbnameTempTable {
  id?: number;
  name?: string;
  value?: number;
}

export interface DbnameUpsertKafka {
  user_id: number;
  item_count?: number;
  category?: string;
}

export interface DbnameHbaseTable {
  rowkey: string;
  family1?: { col1: number; col2: string };
  family2?: { col1: number; col2: number };
}

export interface DbnameJdbcSink {
  user_id: number;
  item_count?: number;
  window_start: string;
  window_end?: string;
}

export interface DbnameFsTable {
  id?: number;
  name?: string;
  value?: number;
  event_time?: string;
}

export interface DbnamePrintTable {
  id?: number;
  name?: string;
  value?: number;
}

export interface DbnameCustomConnectorTable {
  id?: number;
  data?: string;
  event_time?: string;
}

export interface DbnameUserBehaviorView {
  user_id?: number;
  item_id?: number;
  behavior?: string;
  window_start?: any;
  behavior_count?: any;
}

export interface DbnameTempView {
  user_id?: number;
  item_id?: number;
  behavior?: string;
  ts?: string;
}

export interface DbnameHiveCatalogTable {
  user_id?: number;
  item_id?: number;
  behavior?: string;
  dt?: string;
  hour?: string;
}

export interface DbnameCdcSource {
  id: number;
  name?: string;
  description?: string;
  update_time?: string;
}
