export interface ExactNumericTypes {
  Id: number;
  BigIntColumn?: number;
  IntColumn?: number;
  SmallIntColumn?: number;
  TinyIntColumn?: number;
  BitColumn?: boolean;
  DecimalColumn?: number;
  NumericColumn?: number;
  MoneyColumn?: number;
  SmallMoneyColumn?: number;
}

export interface ApproximateNumericTypes {
  Id: number;
  FloatColumn1?: number;
  FloatColumn2?: number;
  RealColumn?: number;
}

export interface DateTimeTypes {
  Id: number;
  DateColumn?: string;
  TimeColumn?: string;
  DateTimeColumn?: string;
  DateTime2Column?: string;
  SmallDateTimeColumn?: string;
  DateTimeOffsetColumn?: string;
  YearColumn?: any; // Computed column
}

export interface CharacterStringTypes {
  Id: number;
  CharColumn?: string;
  VarCharColumn?: string;
  VarCharMaxColumn?: string;
  TextColumn?: string; // Legacy type, prefer VARCHAR(MAX)
}

export interface UnicodeStringTypes {
  Id: number;
  NCharColumn?: string;
  NVarCharColumn?: string;
  NVarCharMaxColumn?: string;
  NTextColumn?: string; // Legacy type, prefer NVARCHAR(MAX)
}

export interface BinaryStringTypes {
  Id: number;
  BinaryColumn?: Buffer;
  VarBinaryColumn?: Buffer;
  VarBinaryMaxColumn?: Buffer;
  ImageColumn?: Buffer; // Legacy type, prefer VARBINARY(MAX)
}

export interface SpecialTypes {
  Id: number;
  RowVersionColumn?: Buffer;
  UniqueIdentifierColumn?: string;
  SqlVariantColumn?: any;
  HierarchyIdColumn?: any;
  GeometryColumn?: any;
  GeographyColumn?: any;
  XmlColumn?: string;
  JsonColumn?: string;
}

export interface TemporalTypes {
  Id: number;
  ProductName: string;
  Price: number;
  ValidFrom: string;
  ValidTo: string;
}

export interface FileStreamTypes {
  Id?: string;
  FileName: string;
  FileData?: Buffer;
  FileSize?: any; // Computed column
}

export interface SparseTypes {
  Id: number;
  RegularColumn: string;
  SparseColumn1?: string;
  SparseColumn2?: number;
  SparseColumn3?: string;
  AllSparseColumns?: string;
}

export interface PersonNode {
  Id: number;
  Name: string;
  Age?: number;
}

export interface FriendEdge {
  Since?: string;
}

export interface PartitionedTable {
  Id: number;
  EventDate: string;
  EventData?: string;
}

export interface DatabaseTypeSummary {
  TableName: string;
  ColumnName: string;
  DataType: string;
  max_length?: any;
  precision?: any;
  scale?: any;
  is_nullable?: any;
  is_identity?: any;
  is_computed?: any;
}
