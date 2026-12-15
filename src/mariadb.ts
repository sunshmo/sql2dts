import { parseTables } from './core/parse';
import { baseType, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	if (
		isBase(rawType, [
			'tinyint',
			'serial',
			'smallint',
			'mediumint',
			'int',
			'integer',
			'bigint',
			'decimal',
			'float',
			'double',
			'numeric',
			'real',
		])
	)
		return 'number';
	if (
		isBase(rawType, [
			'char',
			'varchar',
			'text',
			'longtext',
			'mediumtext',
			'tinytext',
			'nchar',
			'varchar2',
		])
	)
		return 'string';
	if (
		baseType(rawType).startsWith('date') ||
		isBase(rawType, ['datetime', 'timestamp', 'time', 'year'])
	)
		return 'string';
	if (isBase(rawType, ['bool', 'boolean', 'bit'])) return 'boolean';
	if (
		isBase(rawType, [
			'binary',
			'varbinary',
			'blob',
			'longblob',
			'mediumblob',
			'tinyblob',
		])
	)
		return 'Buffer';
	if (isBase(rawType, ['json'])) return 'Record<string, any>';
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
