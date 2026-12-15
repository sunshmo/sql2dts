import { parseIndexes, parseTables } from './core/parse';
import { isBase, renderTables } from './core/render';
import type { GenerateOptions, ParsedTable } from './core/types';

function mapType(rawType: string): string {
	if (
		isBase(rawType, [
			'int',
			'bigint',
			'smallint',
			'tinyint',
			'decimal',
			'numeric',
			'float',
			'real',
			'money',
			'smallmoney',
		])
	)
		return 'number';
	if (
		isBase(rawType, ['varchar', 'char', 'text', 'nvarchar', 'nchar', 'ntext'])
	)
		return 'string';
	if (isBase(rawType, ['bit'])) return 'boolean';
	if (
		isBase(rawType, [
			'datetime',
			'smalldatetime',
			'datetime2',
			'datetimeoffset',
			'date',
			'time',
			'timestamp',
		])
	)
		return 'string';
	if (isBase(rawType, ['uniqueidentifier', 'xml', 'json'])) return 'string';
	if (
		isBase(rawType, [
			'binary',
			'varbinary',
			'image',
			'rowversion',
			'timestamp_rowversion',
		])
	)
		return 'Buffer';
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
		withIndexes(
			sql,
			parseTables(sql, { tableNameMode: 'last', onWarning: options.onWarning }),
		),
		mapType,
		options,
		{
			optionalFields: true,
		},
	);
}
