import { parseTables } from './core/parse';
import { baseType, innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions } from './core/types';

function mapType(rawType: string): string {
	const mapInner =
		innerOf(rawType, 'map', '<', '>') ?? innerOf(rawType, 'map', '(', ')');
	if (mapInner) {
		const parts = mapInner.split(/,(?![^<]*>)/);
		if (parts.length >= 2)
			return `Record<${mapType(parts[0])}, ${mapType(parts.slice(1).join(','))}>`;
	}
	const structInner = innerOf(rawType, 'struct', '<', '>');
	if (structInner) {
		const fields = structInner
			.split(/,\s*(?![^<]*>)/)
			.map((f) => {
				const m = f.trim().match(/^([\w"]+)\s*[:\s]\s*(.+)$/);
				if (!m) return undefined;
				return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
			})
			.filter(Boolean);
		return `{ ${fields.join('; ')} }`;
	}
	const b = baseType(rawType);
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
			'string',
			'char',
			'varchar',
			'text',
			'tinytext',
			'mediumtext',
			'longtext',
		])
	)
		return 'string';
	if (isBase(rawType, ['binary', 'varbinary', 'bytes'])) return 'Buffer';
	if (isBase(rawType, ['bool', 'boolean'])) return 'boolean';
	if (b.startsWith('date') || b.startsWith('time') || b.startsWith('timestamp'))
		return 'string';
	if (isBase(rawType, ['json'])) return 'Record<string, any>';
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
