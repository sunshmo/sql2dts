import { parseTables } from './core/parse';
import { baseType, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const b = baseType(rawType);
	if (
		isBase(rawType, [
			'number',
			'float',
			'integer',
			'decimal',
			'numeric',
			'real',
			'double precision',
			'binary_float',
			'binary_double',
		])
	)
		return 'number';
	if (
		isBase(rawType, [
			'char',
			'varchar2',
			'nvarchar2',
			'nchar',
			'clob',
			'nclob',
			'long',
			'xml',
			'json',
			'rowid',
			'urowid',
		])
	)
		return 'string';
	if (
		b.startsWith('date') ||
		b.startsWith('timestamp') ||
		b.startsWith('interval')
	)
		return 'string';
	if (isBase(rawType, ['boolean'])) return 'boolean';
	if (isBase(rawType, ['blob', 'raw', 'long raw', 'bfile'])) return 'Buffer';
	return 'any';
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	return renderTables(
		parseTables(sql, { onWarning: options.onWarning }),
		mapType,
		options,
		{
			optionalFields: true,
		},
	);
}
