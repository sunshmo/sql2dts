import { parseTables } from './core/parse';
import { baseType, innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const arr = innerOf(rawType, 'array', '[', ']');
	if (arr !== undefined) return `${mapType(arr)}[]`;
	const b = baseType(rawType);
	if (
		isBase(rawType, [
			'smallint',
			'integer',
			'int',
			'bigint',
			'decimal',
			'numeric',
			'real',
			'double precision',
			'float',
			'double',
		])
	)
		return 'number';
	if (isBase(rawType, ['char', 'varchar', 'text', 'bpchar'])) return 'string';
	if (isBase(rawType, ['boolean', 'bool'])) return 'boolean';
	if (isBase(rawType, ['bytea'])) return 'Buffer';
	if (b.startsWith('date') || b.startsWith('time') || b.startsWith('timestamp'))
		return 'string';
	if (isBase(rawType, ['json', 'jsonb'])) return 'Record<string, any>';
	if (isBase(rawType, ['uuid'])) return 'string';
	return 'any';
}

export function generate(
	sql: string,
	options: GenerateOptions = {},
	/** @deprecated pass via options.customTypes / options.udtTypeMapping */
	udtTypeMapping?: Record<string, string>,
): string {
	const opts: GenerateOptions = udtTypeMapping
		? {
				...options,
				customTypes: { ...(options.customTypes ?? {}), ...udtTypeMapping },
			}
		: options;
	return renderTables(
		parseTables(sql, { tableNameMode: 'last', onWarning: options.onWarning }),
		mapType,
		opts,
		{ optionalFields: true },
	);
}
