export interface NumericTypes {
  id: number;
  integer_column?: number;
  real_column?: number;
  numeric_column?: number;
  boolean_column?: boolean;
  decimal_column?: number; // Decimal (stored as TEXT, REAL, or INTEGER)
}

export interface TextTypes {
  id: number;
  text_column?: string;
  varchar_column?: string;
  char_column?: string;
  clob_column?: string;
  name_column?: any; // Name type (treated as TEXT)
}

export interface BlobTypes {
  id: number;
  blob_column?: Buffer;
  bytea_column?: any; // Alternative name for BLOB
}

export interface DatetimeTypes {
  id: number;
  date_column?: string;
  time_column?: string;
  datetime_column?: string;
  timestamp_column?: string; // Timestamp (stored as TEXT, REAL, or INTEGER)
}

export interface TypeAffinityDemo {
  id: number;
  any_data_column?: any;
  numeric_affinity?: number;
  integer_affinity?: number;
  real_affinity?: number;
  text_affinity?: string;
  blob_affinity?: Buffer; // BLOB affinity
}

export interface Customers {
  customer_id: number;
  name: string;
  email?: string;
  created_at?: string;
}

export interface Orders {
  order_id: number;
  customer_id?: number;
  order_date?: string;
  total_amount?: number;
  notes?: string;
}

export interface ConstrainedTypes {
  id: number;
  unique_text?: string;
  not_null_text: string;
  default_number?: number;
  check_positive?: number;
  collate_text?: string;
}

export interface GeneratedColumns {
  id: number;
  width?: number;
  height?: number;
  area?: number;
}

export interface RowidBehavior {
  description?: string;
  value?: number;
}
