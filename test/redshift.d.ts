export interface BasicDataTypes {
  id: number;
  smallint_col?: number;
  integer_col?: number;
  bigint_col?: number;
  decimal_col?: number;
  numeric_col?: number;
  real_col?: number;
  double_col?: number;
  boolean_col?: boolean;
  char_col?: string;
  varchar_col?: string;
  date_col?: string;
  timestamp_col?: string;
  timestamptz_col?: string;
  time_col?: string;
  timetz_col?: string; // 带时区的时间
}

export interface AdvancedDataTypes {
  id: number;
  geometry_col?: any;
  hllsketch_col?: any;
  super_col?: any;
  varbyte_col?: any; // 二进制数据
}

export interface DistributedData {
  customer_id: number;
  order_id: number;
  order_date: string;
  product_id?: number;
  quantity?: number;
  amount?: number;
}

export interface ExternalS3Data {
  id?: number;
  name?: string;
  value?: number;
}

export interface CompressedData {
  id?: number;
  description?: string;
  category?: string;
  price?: number;
  quantity?: number;
  is_active?: boolean;
  created_at?: string;
}

export interface TempSessionData {
  session_id?: string;
  user_data?: any;
  expires_at?: string;
}

export interface PartitionedData {
  id?: number;
  region?: string;
  metric_date?: string;
  value?: number;
}

export interface JsonData {
  id: number;
  doc_id?: string;
  json_data?: any;
  created_at?: string;
}

export interface ArrayData {
  id: number;
  tags?: any;
  values?: any;
  dimensions?: any; // 多维数组
}

export interface DataSummary {
  id?: number;
  description?: string;
  amount?: number;
  customer_name?: any;
}
