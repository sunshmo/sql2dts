export interface BasicDataTypes {
  id?: number; // 唯一标识符
  int64_col?: number;
  int32_col?: number;
  int16_col?: number;
  int8_col?: number;
  float64_col?: number;
  float32_col?: number;
  numeric_col?: number;
  bignumeric_col?: number;
  bool_col?: boolean;
  string_col?: string;
  bytes_col?: Buffer;
  date_col?: string;
  datetime_col?: string;
  time_col?: string;
  timestamp_col?: string;
  geography_col?: any;
  json_col?: Record<string, any>;
}

export interface ComplexDataTypes {
  id?: number;
  int_array?: number[];
  string_array?: string[];
  struct_col?: { name: string; age: number; address: { street: string; city: string; zip: string } };
  array_of_structs?: { key: string; value: string }[];
  nested_array?: number[][];
  timestamp_range?: { start: string; end: string };
}

export interface PartitionedClustered {
  transaction_id?: number;
  user_id?: number;
  transaction_date?: string;
  amount?: number;
  category?: string;
  details?: Record<string, any>;
}

export interface TimeSeries {
  event_timestamp?: string;
  event_name?: string;
  user_id?: number;
  metrics?: { value: number; unit: string; tags: string[] };
  dimensions?: Record<string, any>;
}

export interface DefaultGenerated {
  id?: number;
  created_at?: string;
  updated_at?: string;
  data?: string;
  data_hash?: string;
  is_active?: boolean;
  metadata?: Record<string, any>;
}
