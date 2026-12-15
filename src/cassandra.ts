import { parseTables, splitTopLevelArgs } from './core/parse';
import { innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const frozen = innerOf(rawType, 'frozen', '<', '>');
	if (frozen !== undefined) return mapType(frozen);
	const tuple = innerOf(rawType, 'tuple', '<', '>');
	if (tuple !== undefined)
		return `[${splitTopLevelArgs(tuple).map(mapType).join(', ')}]`;
	const list =
		innerOf(rawType, 'list', '<', '>') ?? innerOf(rawType, 'set', '<', '>');
	if (list !== undefined) return `${mapType(list)}[]`;
	const mapInner = innerOf(rawType, 'map', '<', '>');
	if (mapInner) {
		const parts = splitTopLevelArgs(mapInner);
		if (parts.length >= 2)
			return `{ [key: ${mapType(parts[0])}]: ${mapType(parts.slice(1).join(', '))} }`;
	}
	if (
		isBase(rawType, [
			'int',
			'bigint',
			'varint',
			'smallint',
			'tinyint',
			'decimal',
			'double',
			'float',
			'counter',
			'number',
		])
	)
		return 'number';
	if (
		isBase(rawType, [
			'text',
			'varchar',
			'ascii',
			'inet',
			'uuid',
			'timeuuid',
			'duration',
		])
	)
		return 'string';
	if (isBase(rawType, ['boolean'])) return 'boolean';
	if (isBase(rawType, ['timestamp', 'date', 'time'])) return 'string';
	if (isBase(rawType, ['blob'])) return 'Buffer';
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
