import { parseTables, splitTopLevelArgs } from './core/parse';
import { baseType, innerOf, isBase, renderTables } from './core/render';
import type { GenerateOptions, ParsedTable } from './core/types';

function mapType(rawType: string): string {
	const t = rawType.trim();
	const nested = innerOf(t, 'nested', '(', ')');
	if (nested !== undefined) {
		const fields = splitTopLevelArgs(nested)
			.map((f) => {
				const m = f.trim().match(/^([\w"]+)\s+(.+)$/);
				if (!m) return undefined;
				return `${m[1].replace(/"/g, '')}: ${mapType(m[2])}`;
			})
			.filter(Boolean);
		return `{ ${fields.join('; ')} }[]`;
	}
	const nullable = innerOf(t, 'nullable', '(', ')');
	if (nullable !== undefined) return `${mapType(nullable)} | null`;
	const lowCard = innerOf(t, 'lowcardinality', '(', ')');
	if (lowCard !== undefined) return mapType(lowCard);
	const mapInner = innerOf(t, 'map', '(', ')');
	if (mapInner) {
		const parts = splitTopLevelArgs(mapInner);
		if (parts.length >= 2)
			return `{ [key: ${mapType(parts[0])}]: ${mapType(parts.slice(1).join(', '))} }`;
	}
	const tuple = innerOf(t, 'tuple', '(', ')');
	if (tuple !== undefined)
		return `[${splitTopLevelArgs(tuple).map(mapType).join(', ')}]`;
	const b = baseType(t);
	if (b.startsWith('enum')) return 'string';
	if (
		isBase(t, [
			'int8',
			'int16',
			'int32',
			'int64',
			'int128',
			'int256',
			'uint8',
			'uint16',
			'uint32',
			'uint64',
			'uint128',
			'uint256',
			'float32',
			'float64',
			'decimal32',
			'decimal64',
			'decimal128',
			'decimal256',
			'decimal',
			'int',
			'float',
		])
	)
		return 'number';
	if (isBase(t, ['string', 'fixedstring', 'uuid', 'ipv4', 'ipv6']))
		return 'string';
	if (b.startsWith('datetime') || isBase(t, ['date', 'date32']))
		return 'string';
	if (isBase(t, ['bool', 'boolean'])) return 'boolean';
	return 'any';
}

function withMeta(tables: ParsedTable[]): ParsedTable[] {
	return tables.map((table) => {
		const s = table.suffix ?? '';
		const meta: string[] = [];
		const comment = s.match(/\bcomment\s+'([^']+)'/i)?.[1];
		const engine = s.match(/\bengine\s*=\s*([^\s(\n]+)/i)?.[1];
		const orderBy = s.match(/\border\s+by\s*\(([^)]+)\)/i)?.[1];
		const pk =
			s.match(/\bprimary\s+key\s+([^\s(\n;]+)/i)?.[1] ??
			s.match(/\bprimary\s+key\s*\(([^)]+)\)/i)?.[1];
		const settings = s.match(/\bsettings\s+([^\n;]+)/i)?.[1];
		if (comment) meta.push(comment);
		if (engine) meta.push(`ENGINE = ${engine}`);
		if (orderBy) meta.push(`ORDER BY (${orderBy})`);
		if (pk) meta.push(`PRIMARY KEY (${pk})`);
		if (settings) meta.push(`SETTINGS ${settings.trim()}`);
		return meta.length ? { ...table, meta } : table;
	});
}

export function generate(sql: string, options: GenerateOptions = {}): string {
	const tables = withMeta(
		parseTables(sql, { tableNameMode: 'last', onWarning: options.onWarning }),
	);
	return renderTables(tables, mapType, options, { optionalFields: false });
}
