import { parseTables } from './core/parse';
import { isBase, renderTables } from './core/render';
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
			'float',
			'double',
			'decimal',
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
			'tinytext',
			'mediumtext',
			'longtext',
			'uuid',
			'json',
			'enum',
			'set',
			'nchar',
			'nvarchar',
		])
	)
		return 'string';
	if (isBase(rawType, ['date', 'datetime', 'timestamp', 'time', 'year']))
		return 'string';
	if (isBase(rawType, ['bool', 'boolean', 'bit'])) return 'boolean';
	if (
		isBase(rawType, [
			'binary',
			'varbinary',
			'blob',
			'tinyblob',
			'mediumblob',
			'longblob',
			'bytea',
		])
	)
		return 'Buffer';
	return 'any';
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	return renderTables(
		parseTables(sql, { onWarning: options.onWarning }),
		mapType,
		options,
		{
			optionalFields: true,
			camelCase: true,
		},
	);
}
