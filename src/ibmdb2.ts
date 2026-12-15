import { parseTables, splitTopLevelArgs } from './core/parse';
import { innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const mapInner = innerOf(rawType, 'map', '<', '>');
	if (mapInner) {
		const parts = splitTopLevelArgs(mapInner);
		if (parts.length >= 2)
			return `Record<${mapType(parts[0])}, ${mapType(parts.slice(1).join(', '))}>`;
	}
	const structInner = innerOf(rawType, 'struct', '<', '>');
	if (structInner !== undefined) {
		const fields = splitTopLevelArgs(structInner).map((f) => {
			const idx = f.indexOf(':');
			if (idx === -1) return undefined;
			return `${f.slice(0, idx).trim()}: ${mapType(f.slice(idx + 1))}`;
		});
		return `{ ${fields.filter(Boolean).join('; ')} }`;
	}
	if (
		isBase(rawType, [
			'tinyint',
			'smallint',
			'mediumint',
			'int',
			'bigint',
			'integer',
			'decimal',
			'numeric',
			'decfloat',
			'real',
			'double',
			'float',
		])
	)
		return 'number';
	if (
		isBase(rawType, [
			'char',
			'nchar',
			'nvarchar',
			'varchar',
			'graphic',
			'vargraphic',
			'clob',
			'dbclob',
			'nclob',
		])
	)
		return 'string';
	if (isBase(rawType, ['binary', 'varbinary', 'blob', 'longvarbinary']))
		return 'Buffer';
	if (isBase(rawType, ['date', 'time', 'timestamp'])) return 'string';
	if (isBase(rawType, ['boolean', 'bool'])) return 'boolean';
	if (isBase(rawType, ['rowid', 'uuid', 'uniqueidentifier', 'xml']))
		return 'string';
	if (isBase(rawType, ['json'])) return 'Record<string, any>';
	return 'any';
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	return renderTables(
		parseTables(sql, { tableNameMode: 'last', onWarning: options.onWarning }),
		mapType,
		options,
		{
			optionalFields: true,
		},
	);
}
