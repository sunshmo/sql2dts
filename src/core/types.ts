export interface GenerateOptions {
	namespace?: string;
	camelCase?: boolean;
	optionalFields?: boolean;
	/** how nullability is expressed: `?` (default), `| null`, or both */
	nullStyle?: 'optional' | 'null-union' | 'both';
	/** column comment rendering: trailing `//` (default) or JSDoc block above the field */
	commentStyle?: 'line' | 'jsdoc';
	/** inline enum unions (default) or emitted named type aliases */
	enumStyle?: 'union' | 'alias';
	/** prefix fields with `readonly`; `'primary'` = primary-key columns only */
	readonlyFields?: boolean | 'primary';
	/** throw instead of returning '' when no tables are parsed */
	strict?: boolean;
	dateType?: 'string' | 'Date';
	bigInt?: 'number' | 'bigint' | 'string';
	binaryType?: string;
	customTypes?: Record<string, string>;
	/** @deprecated alias of customTypes */
	udtTypeMapping?: Record<string, string>;
	/** invoked for recoverable problems (duplicate names, skipped views, orphan ALTER statements) */
	onWarning?: (message: string) => void;
}

export class Sql2DtsError extends Error {
	constructor(message: string) {
		super(message);
		this.name = 'Sql2DtsError';
	}
}

export interface ParsedColumn {
	name: string;
	rawType: string;
	/** preset TS type (neo4j inferred / container types); skips dialect mapper */
	tsType?: string;
	isNullable: boolean;
	isPrimary?: boolean;
	isUnique?: boolean;
	isAutoIncrement?: boolean;
	comment?: string;
	enumValues?: string[];
	defaultValue?: string;
	/** source table/column for view & CTAS columns inferred from a SELECT list (internal) */
	refTable?: string;
	refColumn?: string;
}

export interface ParsedTable {
	name: string;
	columns: ParsedColumn[];
	/** lines rendered as JSDoc above the interface */
	meta?: string[];
	/** raw text after the closing ')' of CREATE TABLE, up to ';' */
	suffix?: string;
	kind?: 'table' | 'view';
}

export interface DialectDefaults {
	camelCase?: boolean;
	optionalFields?: boolean;
}

export type TypeMapper = (rawType: string) => string;
