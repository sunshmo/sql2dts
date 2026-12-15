import { generateInterfaceName } from '../util/generate-interface-name';
import type {
	DialectDefaults,
	GenerateOptions,
	ParsedColumn,
	ParsedTable,
	TypeMapper,
} from './types';
import { Sql2DtsError } from './types';

/** Lower-cased type with any `(args)` / `<args>` / `[...]` stripped: `varchar(255)` -> `varchar`, `double precision` stays. */
export function baseType(rawType: string): string {
	const t = rawType.toLowerCase().trim();
	const cut = t.search(/[<([]/);
	return (cut === -1 ? t : t.slice(0, cut)).replace(/\s+/g, ' ').trim();
}

export function isBase(rawType: string, names: string[]): boolean {
	return names.includes(baseType(rawType));
}

/** If rawType is `prefix<inner>` / `prefix(inner)` / `prefix[inner]`, return inner. */
export function innerOf(
	rawType: string,
	prefix: string,
	open: string,
	close: string,
): string | undefined {
	const t = rawType.trim();
	const head = `${prefix}${open}`;
	if (!t.toLowerCase().startsWith(head.toLowerCase())) return undefined;
	if (!t.endsWith(close)) return undefined;
	return t.slice(head.length, -close.length).trim();
}

export function toCamelCase(name: string): string {
	const prefix = name.startsWith('_') ? '_' : '';
	const parts = name.split('_').filter(Boolean);
	if (parts.length === 0) return name;
	const first = parts[0].charAt(0).toLowerCase() + parts[0].slice(1);
	const rest = parts
		.slice(1)
		.map((p) => p.charAt(0).toUpperCase() + p.slice(1));
	return prefix + first + rest.join('');
}

function escapeEnumValue(v: string): string {
	return `'${v.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
}

const DATE_BASES = new Set([
	'date',
	'time',
	'timestamp',
	'timestamptz',
	'timestamp_ltz',
	'timestamp_ntz',
	'timestamp_tz',
	'timestamp with time zone',
	'timestamp without time zone',
	'time with time zone',
	'time without time zone',
	'timetz',
	'datetime',
	'datetime2',
	'smalldatetime',
	'datetimeoffset',
]);

const BIGINT_BASES = new Set([
	'bigint',
	'bigserial',
	'int64',
	'int8',
	'long',
	'serial8',
	'serial',
]);

function isDateLike(rawType: string): boolean {
	const b = baseType(rawType);
	return DATE_BASES.has(b) || b.startsWith('timestamp');
}

function isBigLike(rawType: string): boolean {
	return BIGINT_BASES.has(baseType(rawType));
}

export function mapColumnType(
	col: ParsedColumn,
	mapper: TypeMapper,
	options: GenerateOptions,
): string {
	if (col.enumValues?.length) {
		return col.enumValues.map(escapeEnumValue).join(' | ');
	}
	if (col.tsType) return col.tsType;
	const custom = options.customTypes ?? options.udtTypeMapping;
	if (custom) {
		const hit =
			custom[col.rawType.toLowerCase()] ?? custom[baseType(col.rawType)];
		if (hit) return hit;
	}
	// generic array containers: T[], ARRAY<T>, ARRAY(T)
	const raw = col.rawType.trim();
	const arrayInner =
		innerOf(raw, 'array', '<', '>') ??
		innerOf(raw, 'array', '(', ')') ??
		(/\[\s*\]\s*$/.test(raw)
			? raw.replace(/\[\s*\]\s*$/, '').trim()
			: undefined);
	if (arrayInner !== undefined && arrayInner !== raw) {
		const innerCol: ParsedColumn = {
			...col,
			rawType: arrayInner,
			tsType: undefined,
			enumValues: undefined,
		};
		return `${mapColumnType(innerCol, mapper, options)}[]`;
	}
	let tsType = mapper(col.rawType);
	if (options.dateType === 'Date' && isDateLike(col.rawType)) tsType = 'Date';
	else if (options.bigInt && tsType === 'number' && isBigLike(col.rawType))
		tsType = options.bigInt;
	if (options.binaryType && (tsType === 'Buffer' || tsType === 'Uint8Array'))
		tsType = options.binaryType;
	return tsType;
}

function needsQuotes(name: string): boolean {
	return !/^[A-Za-z_$][\w$]*$/.test(name);
}

export function renderTables(
	tables: ParsedTable[],
	mapper: TypeMapper,
	options: GenerateOptions = {},
	defaults: DialectDefaults = {},
): string {
	if (options.strict && tables.length === 0) {
		throw new Sql2DtsError('No CREATE TABLE definitions found in SQL input.');
	}
	const camelCase = options.camelCase ?? defaults.camelCase ?? false;
	const optionalFields =
		options.optionalFields ?? defaults.optionalFields ?? true;
	const nullStyle = options.nullStyle ?? 'optional';
	const commentStyle = options.commentStyle ?? 'line';
	const ns = options.namespace;
	const exportKw = ns ? '' : 'export ';

	// enum type aliases (deduped by value set)
	const aliasByValues = new Map<string, string>();
	const aliasDecls: string[] = [];
	const usedNames = new Set<string>();
	const uniqueName = (base: string, label: string): string => {
		let name = base;
		let i = 2;
		while (usedNames.has(name)) name = `${base}${i++}`;
		if (name !== base)
			options.onWarning?.(
				`Duplicate ${label} name "${base}" renamed to "${name}".`,
			);
		usedNames.add(name);
		return name;
	};
	if (options.enumStyle === 'alias') {
		for (const table of tables) {
			for (const col of table.columns) {
				if (!col.enumValues?.length) continue;
				const key = col.enumValues.join('\0');
				if (!aliasByValues.has(key)) {
					const alias = uniqueName(
						`${generateInterfaceName(col.name)}Enum`,
						'enum type',
					);
					aliasByValues.set(key, alias);
					aliasDecls.push(
						`${exportKw}type ${alias} = ${col.enumValues.map(escapeEnumValue).join(' | ')};`,
					);
				}
			}
		}
	}
	const columnType = (col: ParsedColumn): string => {
		if (options.enumStyle === 'alias' && col.enumValues?.length) {
			return (
				aliasByValues.get(col.enumValues.join('\0')) ??
				mapColumnType(col, mapper, options)
			);
		}
		return mapColumnType(col, mapper, options);
	};

	const blocks: string[] = [];
	for (const table of tables) {
		const lines: string[] = [];
		if (table.meta?.length) {
			lines.push('/**');
			for (const m of table.meta) lines.push(` * ${sanitizeComment(m)}`);
			lines.push(' */');
		}
		const ifaceName = uniqueName(
			generateInterfaceName(table.name),
			'interface',
		);
		lines.push(`${exportKw}interface ${ifaceName} {`);
		const usedFields = new Set<string>();
		for (const col of table.columns) {
			let fieldName = camelCase ? toCamelCase(col.name) : col.name;
			if (usedFields.has(fieldName)) {
				const original = fieldName;
				let i = 2;
				while (usedFields.has(`${fieldName}${i}`)) i++;
				fieldName = `${fieldName}${i}`;
				options.onWarning?.(
					`Duplicate field "${original}" in interface ${ifaceName} renamed to "${fieldName}".`,
				);
			}
			usedFields.add(fieldName);
			let tsType = columnType(col);
			const useNull =
				nullStyle !== 'optional' &&
				col.isNullable &&
				!col.isPrimary &&
				!/\|\s*null\s*$/.test(tsType);
			if (useNull) tsType = `${tsType} | null`;
			const optional =
				nullStyle !== 'null-union' &&
				optionalFields &&
				!col.isPrimary &&
				(col.isNullable || col.defaultValue !== undefined)
					? '?'
					: '';
			const readonly =
				options.readonlyFields === true ||
				(options.readonlyFields === 'primary' && col.isPrimary)
					? 'readonly '
					: '';
			const name = needsQuotes(fieldName)
				? JSON.stringify(fieldName)
				: fieldName;
			const comment = col.comment ? sanitizeComment(col.comment) : undefined;
			if (comment && commentStyle === 'jsdoc') {
				lines.push('  /**');
				lines.push(`   * ${comment}`);
				lines.push('   */');
			}
			const trailing =
				comment && commentStyle === 'line' ? ` // ${comment}` : '';
			lines.push(`  ${readonly}${name}${optional}: ${tsType};${trailing}`);
		}
		lines.push('}');
		blocks.push(lines.join('\n'));
	}

	if (blocks.length === 0) return '';
	const all = [...aliasDecls, ...blocks];
	if (ns) {
		return `declare namespace ${ns} {\n${all.join('\n\n')}\n}`;
	}
	return all.join('\n\n');
}

function sanitizeComment(c: string): string {
	return c
		.replace(/\s*\n\s*/g, ' ')
		.replace(/\*\//g, '* /')
		.trim();
}
