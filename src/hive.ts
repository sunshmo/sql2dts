import { parseTables, splitTopLevelArgs } from './core/parse';
import { innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const nullable = innerOf(rawType, 'nullable', '<', '>');
	if (nullable !== undefined) return `${mapType(nullable)} | null`;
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
	const unionInner =
		innerOf(rawType, 'uniontype', '<', '>') ??
		innerOf(rawType, 'union', '<', '>');
	if (unionInner !== undefined) {
		const types = splitTopLevelArgs(unionInner).map((f) => {
			const idx = f.indexOf(':');
			return mapType(idx === -1 ? f : f.slice(idx + 1));
		});
		return [...new Set(types)].join(' | ') || 'any';
	}
	if (
		isBase(rawType, [
			'tinyint',
			'smallint',
			'int',
			'bigint',
			'float',
			'double',
			'decimal',
		])
	)
		return 'number';
	if (isBase(rawType, ['boolean'])) return 'boolean';
	if (isBase(rawType, ['char', 'varchar', 'string'])) return 'string';
	if (isBase(rawType, ['timestamp', 'date'])) return 'string';
	if (isBase(rawType, ['binary'])) return 'Uint8Array';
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
