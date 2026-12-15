import { parseIndexes, parseTables } from './core/parse';
import { isBase, renderTables } from './core/render';
import type { GenerateOptions, ParsedTable } from './core/types';

function mapType(rawType: string): string {
	if (
		isBase(rawType, [
			'integer',
			'int',
			'real',
			'float',
			'double',
			'numeric',
			'decimal',
		])
	)
		return 'number';
	if (isBase(rawType, ['text', 'varchar', 'char', 'clob'])) return 'string';
	if (isBase(rawType, ['blob'])) return 'Buffer';
	if (isBase(rawType, ['boolean', 'bool'])) return 'boolean';
	if (isBase(rawType, ['date', 'datetime', 'timestamp', 'time']))
		return 'string';
	return 'any';
}

function withIndexes(sql: string, tables: ParsedTable[]): ParsedTable[] {
	const byTable = parseIndexes(sql);
	return tables.map((table) => {
		const idxs = byTable.get(table.name.toLowerCase()) ?? [];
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
