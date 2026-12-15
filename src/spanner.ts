import { parseTables, splitTopLevelArgs } from './core/parse';
import { baseType, innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

const STRUCT_BASES = new Set([
	'int64',
	'float64',
	'numeric',
	'number',
	'bool',
	'string',
	'json',
	'date',
	'timestamp',
	'bytes',
	'struct',
	'array',
]);

function mapType(rawType: string): string {
	const arrayInner = innerOf(rawType, 'array', '<', '>');
	if (arrayInner !== undefined) return `${mapType(arrayInner)}[]`;
	const structInner = innerOf(rawType, 'struct', '<', '>');
	if (structInner !== undefined) {
		const fields = splitTopLevelArgs(structInner);
		const named = fields.map((f) => {
			const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
			if (!m || STRUCT_BASES.has(m[1].toLowerCase().replace(/"/g, '')))
				return undefined;
			return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
		});
		if (named.every(Boolean) && named.length > 0) {
			return `{ ${named.join('; ')} }`;
		}
		return `[${fields.map((f) => mapType(f.trim())).join(', ')}]`;
	}
	if (isBase(rawType, ['int64', 'float64', 'numeric', 'number']))
		return 'number';
	if (isBase(rawType, ['bool'])) return 'boolean';
	if (isBase(rawType, ['string', 'json'])) return 'string';
	if (isBase(rawType, ['date']) || baseType(rawType).startsWith('timestamp'))
		return 'string';
	if (isBase(rawType, ['bytes'])) return 'Buffer';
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
