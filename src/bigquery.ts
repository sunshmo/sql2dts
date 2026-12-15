import { parseTables, splitTopLevelArgs } from './core/parse';
import { baseType, innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const arrayInner = innerOf(rawType, 'array', '<', '>');
	if (arrayInner !== undefined) return `${mapType(arrayInner)}[]`;
	const structInner = innerOf(rawType, 'struct', '<', '>');
	if (structInner) {
		const rawFields = splitTopLevelArgs(structInner);
		const fields = rawFields.map((f) => {
			const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
			if (!m) return undefined;
			return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
		});
		if (fields.every(Boolean) && fields.length > 0) {
			return `{ ${fields.join('; ')} }`;
		}
		// anonymous struct = tuple of field types
		return `[${rawFields.map((f) => mapType(f.trim())).join(', ')}]`;
	}
	const b = baseType(rawType);
	if (
		isBase(rawType, [
			'int64',
			'int32',
			'int16',
			'int8',
			'float64',
			'float32',
			'numeric',
			'bignumeric',
		])
	)
		return 'number';
	if (isBase(rawType, ['string'])) return 'string';
	if (isBase(rawType, ['bytes'])) return 'Buffer';
	if (isBase(rawType, ['bool'])) return 'boolean';
	if (isBase(rawType, ['date', 'datetime', 'time', 'timestamp']))
		return 'string';
	if (isBase(rawType, ['json'])) return 'Record<string, any>';
	void b;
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
