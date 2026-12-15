export interface NumericTypes {
  num_id: number;
  small_int?: number;
  integer_col?: number;
  big_int?: number;
  decimal_col?: number;
  numeric_col?: number;
  float_col?: number;
  real_col?: number;
  double_col?: number;
  binary_float?: number;
  binary_double?: number;
}

export interface CharacterTypes {
  char_id: number;
  char_col?: string;
  varchar_col?: string;
  varchar2_col?: string;
  nchar_col?: string;
  nvarchar_col?: string;
  long_col?: string;
  clob_col?: string;
  nclob_col?: string;
}

export interface DatetimeTypes {
  date_id: number;
  date_col?: string;
  timestamp_col?: string;
  timestamp_tz?: string;
  timestamp_ltz?: string;
  interval_ym?: string;
  interval_ds?: string;
}

export interface BinaryTypes {
  binary_id: number;
  raw_col?: Buffer;
  long_raw?: string;
  blob_col?: Buffer;
  bfile_col?: Buffer;
}

export interface RowidTypes {
  rowid_id: number;
  rowid_col?: string;
  urowid_col?: string;
}

export interface XmlJsonTypes {
  xml_id: number;
  xml_col?: any;
  json_col?: string;
}

export interface SpatialTypes {
  spatial_id: number;
  sdo_geometry?: any;
  sdo_point?: any;
  sdo_elem_info?: any;
  sdo_ordinates?: any;
}

export interface ObjectTypes {
  obj_id: number;
  address_col?: any;
  created_date?: string;
}

export interface NestedTableTypes {
  cust_id: number;
  cust_name?: string;
  phones?: any;
}

export interface VarrayTypes {
  student_id: number;
  student_name?: string;
  test_scores?: any;
}

export interface PartitionedData {
  trans_id: number;
  trans_date: string;
  amount?: number;
  region?: string;
}

export interface ExternalTable {
  id?: number;
  name?: string;
  value?: number;
}

export interface TypeSummary {
  table_name?: any;
  column_name?: any;
  data_type?: any;
  data_length?: any;
  data_precision?: any;
  data_scale?: any;
}
