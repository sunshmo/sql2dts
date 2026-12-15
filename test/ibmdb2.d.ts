export interface NumericTypes {
  id: number;
  smallint_col?: number;
  int_col?: number;
  bigint_col?: number;
  decimal_col?: number;
  numeric_col?: number;
  real_col?: number;
  double_col?: number;
  decfloat16_col?: number;
  decfloat34_col?: number;
}

export interface CharacterTypes {
  id: number;
  char_col?: string;
  varchar_col?: string;
  clob_col?: string;
  graphic_col?: string;
  vargraphic_col?: string;
  dbclob_col?: string;
  binary_col?: Buffer;
  varbinary_col?: Buffer;
  blob_col?: Buffer;
}

export interface DatetimeTypes {
  id: number;
  date_col?: string;
  time_col?: string;
  timestamp_col?: string;
  timestamp_tz_col?: any;
}

export interface XmlTypes {
  id: number;
  xml_col?: string;
  json_col?: string;
}

export interface SpatialTypes {
  id: number;
  st_point?: any;
  st_linestring?: any;
  st_polygon?: any;
  st_multipoint?: any;
  st_multilinestring?: any;
  st_multipolygon?: any;
  st_geometry?: any;
}

export interface SpecialTypes {
  id: number;
  rowid_col?: string;
  uuid_col?: string;
  boolean_col?: boolean;
  cursor_col?: any;
}

export interface UdtTypes {
  id: number;
  email?: any;
  completion?: any;
}

export interface PartitionedTable {
  id: number;
  region: string;
  sales?: number;
  sale_date: string;
}

export interface LobOptions {
  id: number;
  resume?: string;
  photo?: Buffer;
  video_file?: Buffer;
}

export interface CompressedTable {
  id: number;
  description?: string;
  data?: string;
}

export interface TemporalTable {
  id: number;
  product_name: string;
  price: number;
  sys_start: string;
  sys_end: string;
  trans_start?: string;
}

export interface SequenceUsage {
  id: number;
  seq_value?: number;
}

export interface IndexOrganized {
  id: number;
  name?: string;
  value?: number;
}

export interface MqtTable {
  region: string;
  total_sales?: number;
  sale_count?: number;
}

export interface CombinedView {
  id?: number;
  smallint_col?: number;
  varchar_col?: string;
  timestamp_col?: string;
}
