import { parseIndexes, parseTables } from './core/parse';
import { baseType, isBase, renderTables } from './core/render';
import type { GenerateOptions, ParsedTable } from './core/types';

function mapType(rawType: string): string {
	const b = baseType(rawType);
	if (
		isBase(rawType, [
			'int',
			'int2',
			'int4',
			'int8',
			'integer',
			'smallint',
			'bigint',
			'decimal',
			'numeric',
			'float4',
			'float8',
			'float',
			'double',
			'real',
			'serial',
			'serial4',
			'serial8',
		])
	)
		return 'number';
	if (isBase(rawType, ['bool', 'boolean'])) return 'boolean';
	if (isBase(rawType, ['varchar', 'char', 'text', 'string', 'name']))
		return 'string';
	if (
		b.startsWith('timestamp') ||
		b.startsWith('date') ||
		b.startsWith('time') ||
		isBase(rawType, ['interval'])
	)
		return 'string';
	if (isBase(rawType, ['uuid', 'inet', 'cidr'])) return 'string';
	if (isBase(rawType, ['json', 'jsonb'])) return 'any';
	if (isBase(rawType, ['bytes', 'bytea'])) return 'Uint8Array';
	if (isBase(rawType, ['bit'])) return 'number';
	if (isBase(rawType, ['oid'])) return 'number';
	return 'any';
}

function withIndexes(sql: string, tables: ParsedTable[]): ParsedTable[] {
	const byTable = parseIndexes(sql);
	return tables.map((table) => {
		const short = table.name.toLowerCase().split('.').pop() ?? '';
		const idxs =
			byTable.get(table.name.toLowerCase()) ?? byTable.get(short) ?? [];
		return idxs.length
			? {
					...table,
					meta: [
						...(table.meta ?? []),
						...idxs.map((i) => `Index: ${i.name} (${i.columns.join(', ')})`),
					],
				}
			: table;
	});
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	return renderTables(
		withIndexes(sql, parseTables(sql, { onWarning: options.onWarning })),
		mapType,
		options,
		{
			optionalFields: true,
		},
	);
}
