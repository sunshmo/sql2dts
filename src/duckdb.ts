import { parseTables, splitTopLevelArgs } from './core/parse';
import { innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const structInner =
		innerOf(rawType, 'struct', '(', ')') ??
		innerOf(rawType, 'struct', '<', '>');
	if (structInner !== undefined) {
		const fields = splitTopLevelArgs(structInner).map((f) => {
			const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
			if (!m) return undefined;
			return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
		});
		return `{ ${fields.filter(Boolean).join('; ')} }`;
	}
	const mapInner =
		innerOf(rawType, 'map', '(', ')') ?? innerOf(rawType, 'map', '<', '>');
	if (mapInner) {
		const parts = splitTopLevelArgs(mapInner);
		if (parts.length >= 2)
			return `Record<${mapType(parts[0])}, ${mapType(parts.slice(1).join(', '))}>`;
	}
	const unionInner = innerOf(rawType, 'union', '(', ')');
	if (unionInner !== undefined) {
		const types = splitTopLevelArgs(unionInner).map((f) => {
			const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
			return mapType(m ? m[2] : f);
		});
		return [...new Set(types)].join(' | ') || 'any';
	}
	const listInner = innerOf(rawType, 'list', '(', ')');
	if (listInner !== undefined) return `${mapType(listInner)}[]`;
	if (
		isBase(rawType, [
			'tinyint',
			'smallint',
			'integer',
			'int',
			'bigint',
			'hugeint',
			'utinyint',
			'usmallint',
			'uinteger',
			'ubigint',
			'float',
			'double',
			'decimal',
			'numeric',
			'real',
		])
	)
		return 'number';
	if (isBase(rawType, ['bool', 'boolean'])) return 'boolean';
	if (isBase(rawType, ['varchar', 'text', 'string', 'char', 'uuid']))
		return 'string';
	if (
		isBase(rawType, [
			'date',
			'time',
			'timestamp',
			'timestamp_tz',
			'timestamp_s',
			'timestamp_ms',
			'timestamp_ns',
			'interval',
		])
	)
		return 'string';
	if (isBase(rawType, ['blob', 'bytea', 'bitstring'])) return 'Uint8Array';
	if (isBase(rawType, ['json'])) return 'any';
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
