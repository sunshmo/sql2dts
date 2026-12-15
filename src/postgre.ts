import { parseTables } from './core/parse';
import { baseType, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const b = baseType(rawType);
	if (isBase(rawType, ['serial', 'bigserial', 'smallserial'])) return 'number';
	if (isBase(rawType, ['uuid'])) return 'string';
	if (isBase(rawType, ['json', 'jsonb'])) return 'any';
	if (isBase(rawType, ['interval'])) return 'string';
	if (
		b.startsWith('timestamp') ||
		b.startsWith('time ') ||
		isBase(rawType, ['date', 'time', 'timetz', 'timestamptz'])
	)
		return 'string';
	if (isBase(rawType, ['bit', 'bit varying'])) return 'string';
	if (isBase(rawType, ['varchar', 'char', 'text'])) return 'string';
	if (isBase(rawType, ['boolean', 'bool'])) return 'boolean';
	if (isBase(rawType, ['bytea'])) return 'Buffer';
	if (
		isBase(rawType, [
			'int',
			'integer',
			'smallint',
			'bigint',
			'float',
			'float4',
			'float8',
			'double precision',
			'decimal',
			'numeric',
			'real',
			'money',
		])
	)
		return 'number';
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
