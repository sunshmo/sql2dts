import { parseTables } from './core/parse';
import { baseType, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const b = baseType(rawType);
	if (
		isBase(rawType, [
			'string',
			'varchar',
			'char',
			'text',
			'nvarchar',
			'nchar',
			'geography',
		])
	)
		return 'string';
	if (
		isBase(rawType, [
			'number',
			'decimal',
			'numeric',
			'int',
			'integer',
			'bigint',
			'smallint',
			'tinyint',
			'double',
			'float',
			'float4',
			'float8',
			'real',
		])
	)
		return 'number';
	if (isBase(rawType, ['boolean'])) return 'boolean';
	if (
		b.startsWith('timestamp') ||
		isBase(rawType, ['date', 'datetime', 'time'])
	)
		return 'string';
	if (isBase(rawType, ['variant', 'object'])) return 'Record<string, any>';
	if (isBase(rawType, ['binary', 'varbinary'])) return 'Buffer';
	if (isBase(rawType, ['array'])) return 'any[]';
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
