import { parseTables, splitTopLevelArgs } from './core/parse';
import { innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const mapInner =
		innerOf(rawType, 'map', '<', '>') ?? innerOf(rawType, 'map', '(', ')');
	if (mapInner) {
		const parts = splitTopLevelArgs(mapInner);
		if (parts.length >= 2)
			return `{ [key: ${mapType(parts[0])}]: ${mapType(parts.slice(1).join(', '))} }`;
	}
	const multi = innerOf(rawType, 'multiset', '<', '>');
	if (multi !== undefined) return `${mapType(multi)}[]`;
	const row =
		innerOf(rawType, 'row', '<', '>') ?? innerOf(rawType, 'row', '(', ')');
	if (row !== undefined) {
		const fields = splitTopLevelArgs(row).map((f) => {
			const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
			if (!m) return undefined;
			return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
		});
		return `{ ${fields.filter(Boolean).join('; ')} }`;
	}
	if (isBase(rawType, ['varchar', 'char', 'string'])) return 'string';
	if (isBase(rawType, ['boolean', 'bool'])) return 'boolean';
	if (
		isBase(rawType, [
			'tinyint',
			'smallint',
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
			'date',
			'time',
			'timestamp',
			'timestamp_ltz',
			'timestamp_tz',
		])
	)
		return 'string';
	if (isBase(rawType, ['binary', 'varbinary', 'bytes', 'blob']))
		return 'Buffer';
	return 'any';
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	return renderTables(
		parseTables(sql, { allowView: true, onWarning: options.onWarning }),
		mapType,
		options,
		{
			optionalFields: true,
		},
	);
}
