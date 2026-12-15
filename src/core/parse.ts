import type { ParsedColumn, ParsedTable } from './types';

export interface ParseTablesOptions {
	allowView?: boolean;
	/** 'last': keep only final name segment (bigquery/clickhouse/...); 'full': keep dotted name */
	tableNameMode?: 'last' | 'full';
	createPattern?: RegExp;
	onWarning?: (message: string) => void;
}

const CONSTRAINT_LINE =
	/^(primary\s+key|unique|key|index|constraint|foreign\s+key|foreign|check|exclude|period\s+(system_time|for)|partitioned\s+by|partition\s+by|row\s+format|stored\s+as|location|tblproperties|with\s+serdeproperties|clustered\s+by|distribute\s+by|sort\s+by|watermark|like|using)\b/i;

const TYPE_CONTINUATIONS = new Set([
	'precision',
	'varying',
	'with',
	'without',
	'unsigned',
	'zerofill',
]);

function isSpace(ch: string): boolean {
	return ch === ' ' || ch === '\t' || ch === '\n' || ch === '\r' || ch === '\f';
}

interface ScanResult {
	end: number;
	inner: string;
}

/** Find balanced (...) starting at sql[start]==='(', respecting quotes and -- / /* *\/ comments. */
function scanBalanced(sql: string, start: number): ScanResult | undefined {
	let depth = 0;
	let quote: string | undefined;
	for (let i = start; i < sql.length; i++) {
		const ch = sql[i];
		const next = sql[i + 1];
		if (quote) {
			if (ch === quote) {
				if (next === quote) i++;
				else quote = undefined;
			} else if (ch === '\\' && quote !== '`') i++;
			continue;
		}
		if (ch === "'" || ch === '"' || ch === '`') {
			quote = ch;
			continue;
		}
		if (ch === '-' && next === '-') {
			const nl = sql.indexOf('\n', i);
			i = nl === -1 ? sql.length : nl;
			continue;
		}
		if (ch === '/' && next === '*') {
			const close = sql.indexOf('*/', i + 2);
			i = close === -1 ? sql.length : close + 1;
			continue;
		}
		if (ch === '(') depth++;
		else if (ch === ')') {
			depth--;
			if (depth === 0) return { end: i, inner: sql.slice(start + 1, i) };
		}
	}
	return undefined;
}

function readIdentifier(
	sql: string,
	start: number,
): { value: string; end: number } | undefined {
	let i = start;
	while (i < sql.length && isSpace(sql[i])) i++;
	if (i >= sql.length) return undefined;
	const ch = sql[i];
	if (ch === '`' || ch === '"' || ch === '[') {
		const close = ch === '[' ? ']' : ch;
		const end = sql.indexOf(close, i + 1);
		if (end === -1) return undefined;
		return { value: sql.slice(i + 1, end), end: end + 1 };
	}
	const m = /^[\w$]+/.exec(sql.slice(i));
	if (!m) return undefined;
	return { value: m[0], end: i + m[0].length };
}

function readQualifiedName(
	sql: string,
	start: number,
): { parts: string[]; end: number } | undefined {
	const first = readIdentifier(sql, start);
	if (!first) return undefined;
	const parts = [first.value];
	let i = first.end;
	for (;;) {
		let j = i;
		while (j < sql.length && isSpace(sql[j])) j++;
		if (sql[j] !== '.') break;
		const next = readIdentifier(sql, j + 1);
		if (!next) break;
		parts.push(next.value);
		i = next.end;
	}
	return { parts, end: i };
}

interface ColumnSegment {
	text: string;
	lineComment?: string;
}

/** Split a column-list body on top-level commas (respecting (), <>, [], quotes).
 *  Trailing `-- comment` on the same line as a column is captured; standalone comments are dropped. */
export function splitColumns(body: string): ColumnSegment[] {
	const segments: ColumnSegment[] = [];
	let buf = '';
	let comment: string | undefined;
	let paren = 0;
	let angle = 0;
	let bracket = 0;
	let quote: string | undefined;
	const flush = () => {
		segments.push({ text: buf, lineComment: comment });
		buf = '';
		comment = undefined;
	};
	for (let i = 0; i < body.length; i++) {
		const ch = body[i];
		const next = body[i + 1];
		if (quote) {
			buf += ch;
			if (ch === quote) {
				if (next === quote) {
					buf += next;
					i++;
				} else quote = undefined;
			} else if (ch === '\\' && quote !== '`') {
				if (i + 1 < body.length) buf += body[++i];
			}
			continue;
		}
		if (ch === "'" || ch === '"' || ch === '`') {
			quote = ch;
			buf += ch;
			continue;
		}
		if (ch === '-' && next === '-') {
			const nl = body.indexOf('\n', i);
			const text = nl === -1 ? body.slice(i + 2) : body.slice(i + 2, nl);
			const trimmedBuf = buf.replace(/\s+$/, '');
			// only a trailing comment (column text on this line) attaches; standalone section comments drop
			const lastNl = trimmedBuf.lastIndexOf('\n');
			const onSameLineAsText =
				trimmedBuf.length > 0 &&
				(lastNl === -1 || trimmedBuf.slice(lastNl + 1).trim().length > 0);
			if (onSameLineAsText && !comment) comment = text.trim();
			if (nl === -1) break;
			i = nl - 1;
			buf += '\n';
			continue;
		}
		if (ch === '/' && next === '*') {
			const close = body.indexOf('*/', i + 2);
			i = close === -1 ? body.length : close + 1;
			buf += ' ';
			continue;
		}
		if (ch === '(') paren++;
		else if (ch === ')') paren--;
		else if (ch === '<') angle++;
		else if (ch === '>') angle = Math.max(0, angle - 1);
		else if (ch === '[') bracket++;
		else if (ch === ']') bracket = Math.max(0, bracket - 1);
		if (ch === ',' && paren === 0 && angle === 0 && bracket === 0) {
			flush();
			continue;
		}
		buf += ch;
	}
	if (buf.trim() || comment) flush();
	return segments;
}

/** Split on top-level commas inside a type argument list, respecting (), <>, [], quotes. */
export function splitTopLevelArgs(str: string): string[] {
	const parts: string[] = [];
	let buf = '';
	let paren = 0;
	let angle = 0;
	let bracket = 0;
	let quote: string | undefined;
	for (let i = 0; i < str.length; i++) {
		const ch = str[i];
		const next = str[i + 1];
		if (quote) {
			buf += ch;
			if (ch === quote) {
				if (next === quote) buf += str[++i];
				else quote = undefined;
			}
			continue;
		}
		if (ch === "'" || ch === '"' || ch === '`') {
			quote = ch;
			buf += ch;
			continue;
		}
		if (ch === '(') paren++;
		else if (ch === ')') paren--;
		else if (ch === '<') angle++;
		else if (ch === '>') angle = Math.max(0, angle - 1);
		else if (ch === '[') bracket++;
		else if (ch === ']') bracket = Math.max(0, bracket - 1);
		if (ch === ',' && paren === 0 && angle === 0 && bracket === 0) {
			parts.push(buf.trim());
			buf = '';
			continue;
		}
		buf += ch;
	}
	if (buf.trim()) parts.push(buf.trim());
	return parts;
}

function unquote(lit: string): string {
	const t = lit.trim();
	const q = t[0];
	if ((q === "'" || q === '"') && t[t.length - 1] === q && t.length >= 2) {
		return t.slice(1, -1).replace(q === "'" ? /''/g : /""/g, q);
	}
	return t;
}

function parseEnumValues(typeRaw: string): string[] | undefined {
	const base = typeRaw.toLowerCase();
	if (!/^(enum|set)\b/.test(base) && !/^enum8?\b/.test(base)) return undefined;
	const open = typeRaw.indexOf('(');
	if (open === -1) return undefined;
	const scanned = scanBalanced(typeRaw, open);
	if (!scanned) return undefined;
	return splitTopLevelArgs(scanned.inner)
		.map((v) => unquote(v.split(/\s*=\s*/)[0].trim()))
		.filter((v) => v.length > 0);
}

function parseComment(rest: string, lineComment?: string): string | undefined {
	const m =
		rest.match(/\bcomment\s*=\s*'((?:[^']|'')*)'/i) ??
		rest.match(/\bcomment\s+'((?:[^']|'')*)'/i) ??
		rest.match(/\bcomment\s+"((?:[^"]|"")*)"/i) ??
		rest.match(/\boptions\s*\(\s*description\s*=\s*"((?:[^"]|"")*)"/i) ??
		rest.match(/\boptions\s*\(\s*description\s*=\s*'((?:[^']|'')*)'/i);
	if (m)
		return m[1].replace(/''/g, "'").replace(/""/g, '"').trim() || undefined;
	return lineComment || undefined;
}

function parseDefault(rest: string): string | undefined {
	const m = rest.match(
		/\bdefault\s+('(?:[^']|'')*'|"(?:[^"]|"")*"|\([^)]*\)|[^\s,]+)/i,
	);
	if (!m) return undefined;
	return unquote(m[1].replace(/\s+on\s+commit.*$/i, '').trim());
}

/** Read a type token starting at `start` in a column definition. */
function readTypeToken(
	seg: string,
	start: number,
): { rawType: string; end: number } | undefined {
	let i = start;
	while (i < seg.length && isSpace(seg[i])) i++;
	const ident = readIdentifier(seg, i);
	if (!ident) return undefined;
	i = ident.end;
	let rawType = seg.slice(start, i).trim();
	const consumeGroup = (open: string, close: string) => {
		let j = i;
		while (j < seg.length && isSpace(seg[j])) j++;
		if (seg[j] !== open) return false;
		let depth = 0;
		let quote: string | undefined;
		for (; j < seg.length; j++) {
			const c = seg[j];
			if (quote) {
				if (c === quote) quote = undefined;
				continue;
			}
			if (c === "'" || c === '"' || c === '`') quote = c;
			else if (c === open) depth++;
			else if (c === close) {
				depth--;
				if (depth === 0) {
					rawType += seg.slice(i, j + 1).trim();
					i = j + 1;
					return true;
				}
			}
		}
		return false;
	};
	consumeGroup('(', ')');
	// angle-bracket generic, only before any paren group was consumed as part of same token check order-independent:
	if (!rawType.includes('(')) consumeGroup('<', '>');
	consumeGroup('[', ']');
	// multi-word continuations: precision / varying / with|without time zone / unsigned / zerofill
	for (;;) {
		let j = i;
		while (j < seg.length && isSpace(seg[j])) j++;
		const wordM = /^[\w$]+/.exec(seg.slice(j));
		if (!wordM) break;
		const word = wordM[0].toLowerCase();
		if (!TYPE_CONTINUATIONS.has(word)) break;
		rawType += ` ${seg.slice(j, j + wordM[0].length)}`;
		i = j + wordM[0].length;
		if (word === 'with' || word === 'without') {
			let k = i;
			while (k < seg.length && isSpace(seg[k])) k++;
			const w2 = /^[\w$]+/.exec(seg.slice(k));
			if (w2 && w2[0].toLowerCase() === 'time') {
				rawType += ` ${seg.slice(k, k + w2[0].length)}`;
				i = k + w2[0].length;
				let l = i;
				while (l < seg.length && isSpace(seg[l])) l++;
				const w3 = /^[\w$]+/.exec(seg.slice(l));
				if (w3 && w3[0].toLowerCase() === 'zone') {
					rawType += ` ${seg.slice(l, l + w3[0].length)}`;
					i = l + w3[0].length;
				}
			}
		}
		consumeGroup('(', ')');
	}
	return { rawType: rawType.replace(/\s+/g, ' ').trim(), end: i };
}

function parseColumnSegment(seg: ColumnSegment): ParsedColumn | undefined {
	const text = seg.text.trim();
	if (!text || CONSTRAINT_LINE.test(text)) return undefined;
	// `PRIMARY KEY (a, b)` table-level handled by caller; here it is filtered above
	const nameIdent = readIdentifier(text, 0);
	if (!nameIdent) return undefined;
	// keywords that start a constraint, never a column name
	if (
		/^(primary|unique|key|index|constraint|foreign|check|exclude|watermark|like|partitioned|partition)\b/i.test(
			nameIdent.value,
		)
	) {
		return undefined;
	}
	const typeTok = readTypeToken(text, nameIdent.end);
	if (!typeTok) {
		// bare column name with no type (explicit view column list: CREATE VIEW v (a, b) AS ...)
		if (text.slice(nameIdent.end).trim() === '') {
			return {
				name: nameIdent.value,
				rawType: 'any',
				isNullable: true,
				comment: seg.lineComment,
			};
		}
		return undefined;
	}
	const rest = text.slice(typeTok.end);
	// typeless computed column: `col AS (expr) STORED`
	const rawType = /^as$/i.test(typeTok.rawType) ? 'any' : typeTok.rawType;
	return {
		name: nameIdent.value,
		rawType,
		isNullable: !/\bnot\s+null\b/i.test(rest),
		isPrimary: /\bprimary\s+key\b/i.test(rest),
		isUnique: /\bunique\b/i.test(rest),
		isAutoIncrement:
			/\bauto_?increment\b/i.test(rest) ||
			/\bgenerated\s+(always|by\s+default)\s+as\s+identity\b/i.test(rest),
		comment: parseComment(rest, seg.lineComment),
		enumValues: parseEnumValues(rawType),
		defaultValue: parseDefault(rest),
	};
}

function pkNamesFrom(text: string): string[] {
	const m = text.match(/\bprimary\s+key\s*\(([^)]*)\)/i);
	if (!m) return [];
	return m[1]
		.split(',')
		.map(
			(s) =>
				s
					.trim()
					.replace(/^[`"[]|[`"\]]$/g, '')
					.split(/\s+/)[0],
		)
		.filter(Boolean);
}

/** Replace -- / # / block comments with spaces (same length), respecting string literals. */
function maskComments(sql: string): string {
	const chars = sql.split('');
	let quote: string | undefined;
	for (let i = 0; i < sql.length; i++) {
		const ch = sql[i];
		const next = sql[i + 1];
		if (quote) {
			if (ch === quote) {
				if (next === quote) i++;
				else quote = undefined;
			} else if (ch === '\\' && quote !== '`') i++;
			continue;
		}
		if (ch === "'" || ch === '"' || ch === '`') {
			quote = ch;
			continue;
		}
		if (ch === '$') {
			// PostgreSQL dollar-quoted string: $$...$$ or $tag$...$tag$
			const tagMatch = /^\$[A-Za-z_][A-Za-z0-9_]*\$|^\$\$/.exec(
				sql.slice(i, i + 64),
			);
			if (tagMatch) {
				const tag = tagMatch[0];
				const close = sql.indexOf(tag, i + tag.length);
				const end = close === -1 ? sql.length : close + tag.length;
				for (; i < end; i++) if (chars[i] !== '\n') chars[i] = ' ';
				i--;
				continue;
			}
		}
		if ((ch === '-' && next === '-') || ch === '#') {
			while (i < sql.length && sql[i] !== '\n') chars[i++] = ' ';
			i--;
			continue;
		}
		if (ch === '/' && next === '*') {
			const close = sql.indexOf('*/', i + 2);
			const end = close === -1 ? sql.length : close + 2;
			for (; i < end; i++) if (chars[i] !== '\n') chars[i] = ' ';
			i--;
		}
	}
	return chars.join('');
}

function cloneColumns(columns: ParsedColumn[]): ParsedColumn[] {
	return columns.map((c) => ({
		...c,
		enumValues: c.enumValues ? [...c.enumValues] : undefined,
	}));
}

export function parseTables(
	sql: string,
	options: ParseTablesOptions = {},
): ParsedTable[] {
	const allowView = options.allowView ?? true;
	const tables: ParsedTable[] = [];
	const masked = maskComments(sql);
	const nextStatementRe =
		/\b(?:create\s+(?:or\s+replace\s+|temporary\s+|external\s+)?(?:table|view|type)|alter\s+table|comment\s+on)\b/gi;
	const createRe =
		options.createPattern ??
		/\bcreate\s+(?:(?:or\s+replace|temporary|temp|external|unlogged|global|local|materialized)\s+)*(table|view)\s+(?:if\s+not\s+exists\s+)?/gi;
	for (const match of masked.matchAll(createRe)) {
		const kindWord = (match[1] ?? 'table').toLowerCase();
		if (kindWord === 'view' && !allowView) continue;
		let i = match.index + match[0].length;
		const qn = readQualifiedName(masked, i);
		if (!qn) continue;
		i = qn.end;
		while (i < masked.length && isSpace(masked[i])) i++;
		if (masked[i] !== '(') {
			// CREATE TABLE x LIKE y / PARTITION OF y: inherit columns from a same-file source table.
			{
				let stmtEnd = masked.indexOf(';', qn.end);
				if (stmtEnd === -1) stmtEnd = masked.length;
				nextStatementRe.lastIndex = qn.end;
				const nm2 = nextStatementRe.exec(masked);
				if (nm2 && nm2.index < stmtEnd) stmtEnd = nm2.index;
				const head = masked.slice(qn.end, stmtEnd);
				const inheritMatch =
					/^\s*like\s+/i.exec(head) ?? /^\s*partition\s+of\s+/i.exec(head);
				if (inheritMatch) {
					const srcQn = readQualifiedName(
						masked,
						qn.end + inheritMatch[0].length,
					);
					const source = srcQn
						? findTableByParts(tables, srcQn.parts)
						: undefined;
					if (source) {
						const parts =
							options.tableNameMode === 'last'
								? [
										qn.parts[qn.parts.length - 1]?.split('.').pop() ??
											qn.parts.join('.'),
									]
								: qn.parts;
						tables.push({
							name: parts.join('.'),
							columns: cloneColumns(source.columns),
							suffix: '',
							kind: kindWord === 'view' ? 'view' : 'table',
						});
					} else {
						options.onWarning?.(
							`CREATE TABLE ${qn.parts.join('.')}: source table ${srcQn?.parts.join('.') ?? '?'} not defined in this file; skipped.`,
						);
					}
					continue;
				}
			}
			// CREATE VIEW / CREATE TABLE ... AS SELECT (no column list): infer columns from the SELECT list.
			{
				const asRe = /\bas\s+select\b/gi;
				asRe.lastIndex = qn.end;
				const sm = asRe.exec(masked);
				if (sm && masked.slice(qn.end, sm.index).trim() === '') {
					const cols = parseSelectColumns(sql, masked, sm.index + sm[0].length);
					if (cols?.length) {
						const parts =
							options.tableNameMode === 'last'
								? [
										qn.parts[qn.parts.length - 1]?.split('.').pop() ??
											qn.parts.join('.'),
									]
								: qn.parts;
						tables.push({
							name: parts.join('.'),
							columns: cols,
							suffix: '',
							kind: kindWord === 'view' ? 'view' : 'table',
						});
					} else {
						options.onWarning?.(
							`Skipped ${kindWord} ${qn.parts.join('.')}: could not infer columns from SELECT (complex expressions or unknown source tables).`,
						);
					}
				}
			}
			continue;
		}
		const scanned = scanBalanced(masked, i);
		if (!scanned) continue;
		const body = sql.slice(i + 1, scanned.end);
		// suffix: up to ';' or next CREATE/ALTER/COMMENT statement (index-based, no slicing)
		let suffixEnd = masked.indexOf(';', scanned.end);
		if (suffixEnd === -1) suffixEnd = masked.length;
		nextStatementRe.lastIndex = scanned.end + 1;
		const nm = nextStatementRe.exec(masked);
		if (nm && nm.index < suffixEnd) suffixEnd = nm.index;
		const suffix = masked.slice(scanned.end + 1, suffixEnd).trim();

		const segments = splitColumns(body);
		const pkNames = new Set<string>();
		for (const seg of segments) {
			for (const n of pkNamesFrom(seg.text)) pkNames.add(n.toLowerCase());
		}
		for (const n of pkNamesFrom(suffix)) pkNames.add(n.toLowerCase());

		const columns: ParsedColumn[] = [];
		for (const seg of segments) {
			const trimmedSeg = seg.text.trim();
			const likeMatch = /^like\s+/i.exec(trimmedSeg);
			if (likeMatch) {
				const srcQn = readQualifiedName(trimmedSeg, likeMatch[0].length);
				const source = srcQn
					? findTableByParts(tables, srcQn.parts)
					: undefined;
				if (source) {
					columns.push(...cloneColumns(source.columns));
				} else {
					options.onWarning?.(
						`CREATE TABLE ${qn.parts.join('.')} LIKE ${srcQn?.parts.join('.') ?? '?'}: source table not defined in this file; skipped.`,
					);
				}
				continue;
			}
			const col = parseColumnSegment(seg);
			if (!col) continue;
			if (pkNames.has(col.name.toLowerCase())) col.isPrimary = true;
			columns.push(col);
		}
		if (columns.length === 0) continue;

		const parts =
			options.tableNameMode === 'last'
				? [
						qn.parts[qn.parts.length - 1]?.split('.').pop() ??
							qn.parts.join('.'),
					]
				: qn.parts;
		tables.push({
			name: parts.join('.'),
			columns,
			suffix,
			kind: kindWord === 'view' ? 'view' : 'table',
		});
	}
	applyAlterTables(sql, masked, tables, options);
	applyEnumTypes(masked, tables);
	resolveInferredColumns(tables, options.onWarning);
	applyCommentsOn(masked, tables);
	return tables.filter((t) => t.columns.length > 0);
}

/** Backfill types for view/CTAS columns that had a plain source-column reference. */
function resolveInferredColumns(
	tables: ParsedTable[],
	onWarning?: (message: string) => void,
): void {
	const isResolved = (c: ParsedColumn): boolean =>
		c.rawType !== 'any' || c.tsType !== undefined || !!c.enumValues?.length;
	const signature = (c: ParsedColumn): string =>
		[
			c.rawType,
			c.tsType ?? '',
			c.enumValues?.join('\0') ?? '',
			String(c.isNullable),
		].join('|');
	const matchByRef = (refTable: string): ParsedTable[] => {
		const refFull = refTable.toLowerCase();
		const refLast = refFull.split('.').pop() ?? refFull;
		return tables.filter(
			(t) =>
				t.name.toLowerCase() === refFull ||
				t.name.toLowerCase() === refLast ||
				t.name.toLowerCase().split('.').pop() === refLast,
		);
	};
	const findSource = (
		col: ParsedColumn,
		self: ParsedTable,
	): ParsedColumn | undefined => {
		const wanted = (col.refColumn ?? '').toLowerCase();
		const pick = (pool: ParsedColumn[]): ParsedColumn | undefined =>
			pool.find((c) => isResolved(c)) ??
			pool.find((c) => c.name.toLowerCase() === wanted);
		if (col.refTable) {
			const matched = matchByRef(col.refTable).filter((t) => t !== self);
			const pool = matched
				.flatMap((t) => t.columns)
				.filter((c) => c.name.toLowerCase() === wanted);
			const found = pick(pool);
			if (found) return found;
		}
		const ordered = [
			...tables.filter((t) => t !== self && t.kind !== 'view'),
			...tables.filter((t) => t !== self && t.kind === 'view'),
		];
		const pool = ordered
			.flatMap((t) => t.columns)
			.filter((c) => c.name.toLowerCase() === wanted);
		return pick(pool);
	};
	const expandStars = (): boolean => {
		let expanded = false;
		for (const table of tables) {
			for (let idx = table.columns.length - 1; idx >= 0; idx--) {
				const col = table.columns[idx];
				if (col?.refColumn !== '*') continue;
				const sources = (
					col.refTable ? matchByRef(col.refTable) : tables
				).filter((t) => t !== table);
				const source = sources[0];
				if (!source) continue;
				const clones = source.columns
					.filter((c) => c.refColumn !== '*')
					.map((c) => ({
						...c,
						enumValues: c.enumValues ? [...c.enumValues] : undefined,
						refTable: source.name,
						refColumn: c.refColumn ?? c.name,
					}));
				if (!clones.length) continue;
				table.columns.splice(idx, 1, ...clones);
				expanded = true;
			}
		}
		return expanded;
	};

	for (let pass = 0; pass <= tables.length + 1; pass++) {
		expandStars();
		let changed = false;
		for (const table of tables) {
			for (const col of table.columns) {
				if (!col.refColumn || col.refColumn === '*') continue;
				const source = findSource(col, table);
				if (!source || source === col) continue;
				const before = signature(col);
				col.rawType = source.rawType;
				col.enumValues = source.enumValues ? [...source.enumValues] : undefined;
				col.tsType = source.tsType;
				col.isNullable = source.isNullable;
				if (signature(col) !== before) changed = true;
			}
		}
		if (!changed) break;
	}
	// drop unresolved star placeholders
	for (const table of tables) {
		const unresolved = table.columns.filter((c) => c.refColumn === '*');
		if (unresolved.length) {
			onWarning?.(
				`Skipped SELECT * in ${table.name}: source table not defined in this file.`,
			);
		}
		table.columns = table.columns.filter((c) => c.refColumn !== '*');
	}
}

/** Infer view columns from a SELECT list; returns undefined when any item is not a plain column/alias. */
function parseSelectColumns(
	sql: string,
	masked: string,
	start: number,
): ParsedColumn[] | undefined {
	let stmtEnd = masked.indexOf(';', start);
	if (stmtEnd === -1) stmtEnd = masked.length;
	// find top-level FROM
	let depth = 0;
	let quote: string | undefined;
	let fromIdx = stmtEnd;
	for (let i = start; i < stmtEnd; i++) {
		const ch = masked[i];
		if (quote) {
			if (ch === quote) quote = undefined;
			continue;
		}
		if (ch === "'" || ch === '"' || ch === '`') quote = ch;
		else if (ch === '(') depth++;
		else if (ch === ')') depth--;
		else if (
			depth === 0 &&
			(ch === 'f' || ch === 'F') &&
			/\bfrom\b/i.test(masked.slice(i, i + 5)) &&
			!/[^\s(]/.test(masked[i - 1] ?? ' ')
		) {
			fromIdx = i;
			break;
		}
	}
	let listText = sql.slice(start, fromIdx).trim();
	listText = listText.replace(/^(distinct|all)\b\s*/i, '');
	if (!listText) return undefined;
	const items = splitTopLevelArgs(listText);
	if (!items.length) return undefined;
	// table alias -> written table name, from the FROM/JOIN clause
	const cleanIdent = (s: string) => s.trim().replace(/^[`"[]|[`"\]]$/g, '');
	const tableAliases = new Map<string, string>();
	let multiSource = false;
	if (fromIdx < stmtEnd) {
		const fromSeg = masked.slice(fromIdx, stmtEnd);
		const fromHead =
			fromSeg.split(
				/\b(?:where|group|order|limit|join|left|right|inner|cross|full)\b/i,
			)[0] ?? fromSeg;
		multiSource = fromHead.includes(',');
		const refRe =
			/\b(?:from|join)\s+((?:`[^`]+`|"[^"]+"|\[[^\]]+\]|[\w$-]+)(?:\s*\.\s*(?:`[^`]+`|"[^"]+"|\[[^\]]+\]|[\w$-]+))?)(?:\s+as\s+([`"[]?[\w$-]+[`"\]]?)|\s+(?!(?:on|join|left|right|inner|outer|cross|full|natural|where|group|order|limit|offset|using|union|intersect|except|window|fetch|for)\b)([`"[]?[\w$-]+[`"\]]?))?/gi;
		const stopWords = new Set([
			'on',
			'where',
			'group',
			'order',
			'limit',
			'offset',
			'join',
			'left',
			'right',
			'inner',
			'outer',
			'cross',
			'full',
			'natural',
			'using',
			'union',
			'intersect',
			'except',
			'window',
			'fetch',
			'for',
		]);
		for (const m of fromSeg.matchAll(refRe)) {
			const written = (m[1] ?? '')
				.split('.')
				.map((p) => cleanIdent(p))
				.join('.');
			if (!written) continue;
			tableAliases.set(written.toLowerCase(), written);
			const lastSeg = written.split('.').pop() ?? written;
			tableAliases.set(lastSeg.toLowerCase(), written);
			const alias = m[2] || m[3] ? cleanIdent(m[2] || m[3] || '') : '';
			if (alias && !stopWords.has(alias.toLowerCase())) {
				tableAliases.set(alias.toLowerCase(), written);
			}
		}
	}
	const plainParts = (expr: string): string[] | undefined => {
		const plain =
			/^(`[^`]+`|"[^"]+"|\[[^\]]+\]|[\w$-]+)(\s*\.\s*(`[^`]+`|"[^"]+"|\[[^\]]+\]|[\w$-]+))?$/.exec(
				expr.trim(),
			);
		if (!plain) return undefined;
		return expr
			.trim()
			.split('.')
			.map((s) => cleanIdent(s))
			.filter(Boolean);
	};
	const castType = (expr: string): string | undefined => {
		const t = expr.trim();
		if (!/^cast\s*\(/i.test(t)) return undefined;
		const open = t.indexOf('(');
		const scanned = scanBalanced(t, open);
		if (!scanned || t.slice(scanned.end + 1).trim() !== '') return undefined;
		const inner = t.slice(open + 1, scanned.end);
		const asMatches = [...inner.matchAll(/\bas\s+/gi)];
		const lastAs = asMatches[asMatches.length - 1];
		if (!lastAs) return undefined;
		const typeText = inner
			.slice(lastAs.index + lastAs[0].length)
			.replace(/\s+/g, ' ')
			.trim();
		return /^[\w$][\w\s()<>.,[\]-]*$/.test(typeText) ? typeText : undefined;
	};
	const columns: ParsedColumn[] = [];
	for (const rawItem of items) {
		const item = rawItem.trim();
		if (!item) return undefined;
		const starQualifier =
			item === '*'
				? undefined
				: /^(`[^`]+`|"[^"]+"|\[[^\]]+\]|[\w$-]+)\.\*$/.exec(item)?.[1];
		if (item === '*' || starQualifier !== undefined) {
			let written: string | undefined;
			if (starQualifier) {
				const q = cleanIdent(starQualifier);
				written = tableAliases.get(q.toLowerCase()) ?? q;
			} else {
				if (multiSource) return undefined;
				const sources = [...new Set(tableAliases.values())];
				if (sources.length !== 1) return undefined;
				written = sources[0];
			}
			columns.push({
				name: '*',
				rawType: 'any',
				isNullable: true,
				refTable: written,
				refColumn: '*',
			});
			continue;
		}
		let name: string | undefined;
		let refTable: string | undefined;
		let refColumn: string | undefined;
		let rawType = 'any';
		const asAlias = /\bas\s+[`"[]?([\w$-]+)[`"\]]?\s*$/i.exec(item);
		if (asAlias) {
			name = asAlias[1];
			const expr = item.slice(0, asAlias.index).trim();
			const cast = castType(expr);
			const parts = plainParts(expr);
			if (cast) rawType = cast;
			else if (parts && parts.length >= 1) {
				refColumn = parts[parts.length - 1];
				if (parts.length > 1) {
					const qualifier = parts[parts.length - 2] ?? '';
					refTable =
						tableAliases.get(qualifier.toLowerCase()) ??
						parts.slice(0, -1).join('.');
				}
			}
		} else {
			const parts = plainParts(item);
			const fnAlias = item.includes('(')
				? /\)\s+([`"[]?[\w$-]+[`"\]]?)\s*$/.exec(item)
				: null;
			if (parts) {
				name = parts[parts.length - 1];
				refColumn = parts[parts.length - 1];
				if (parts.length > 1) {
					const qualifier = parts[parts.length - 2] ?? '';
					refTable =
						tableAliases.get(qualifier.toLowerCase()) ??
						parts.slice(0, -1).join('.');
				}
			} else if (fnAlias?.[1]) {
				name = fnAlias[1].replace(/^[`"[]|[`"\]]$/g, '');
				const expr = item.slice(0, fnAlias.index).trim();
				const cast = castType(expr);
				if (cast) rawType = cast;
			}
		}
		if (!name || !/^[\w$-]+$/.test(name)) return undefined;
		columns.push({ name, rawType, isNullable: true, refTable, refColumn });
	}
	return columns;
}

function findTableByParts(
	tables: ParsedTable[],
	parts: string[],
): ParsedTable | undefined {
	const full = parts.join('.').toLowerCase();
	const last =
		(parts[parts.length - 1] ?? '').split('.').pop()?.toLowerCase() ?? '';
	return (
		tables.find((t) => t.name.toLowerCase() === full) ??
		tables.find((t) => t.name.toLowerCase() === last)
	);
}

const ALTER_ACTION =
	/^(alter|rename|set|modify|comment|owner|enable|disable|cluster|attach|detach|validate|inherit|of)\b/i;

function applyAlterTables(
	sql: string,
	masked: string,
	tables: ParsedTable[],
	options: ParseTablesOptions,
): void {
	const re = /\balter\s+table\s+(?:if\s+exists\s+)?/gi;
	for (const match of masked.matchAll(re)) {
		const qn = readQualifiedName(masked, match.index + match[0].length);
		if (!qn) continue;
		let stmtEnd = masked.indexOf(';', qn.end);
		if (stmtEnd === -1) stmtEnd = masked.length;
		const restMasked = masked.slice(qn.end, stmtEnd);
		let table = findTableByParts(tables, qn.parts);
		const ensureTable = (): ParsedTable => {
			if (!table) {
				const parts =
					options.tableNameMode === 'last'
						? [
								qn.parts[qn.parts.length - 1]?.split('.').pop() ??
									qn.parts.join('.'),
							]
						: qn.parts;
				table = { name: parts.join('.'), columns: [] };
				tables.push(table);
				options.onWarning?.(
					`ALTER TABLE ${qn.parts.join('.')} has no matching CREATE TABLE; placeholder interface created.`,
				);
			}
			return table;
		};
		const upsert = (col: ParsedColumn) => {
			const t = ensureTable();
			const idx = t.columns.findIndex(
				(c) => c.name.toLowerCase() === col.name.toLowerCase(),
			);
			if (idx >= 0) {
				const existing = t.columns[idx];
				if (existing && !col.comment && existing.comment)
					col.comment = existing.comment;
				t.columns[idx] = col;
			} else t.columns.push(col);
		};
		const dropColumn = (name: string) => {
			if (!table) return;
			table.columns = table.columns.filter(
				(c) => c.name.toLowerCase() !== name.toLowerCase(),
			);
		};

		// ADD COLUMN (a TYPE, b TYPE) parenthesized list form
		const addList = /^\s*add\s+(?:column\s+)?(?:if\s+not\s+exists\s+)?\(/i.exec(
			restMasked,
		);
		if (addList) {
			const openIdx = qn.end + addList[0].length - 1;
			const scanned = scanBalanced(masked, openIdx);
			if (scanned) {
				for (const seg of splitColumns(sql.slice(openIdx + 1, scanned.end))) {
					const col = parseColumnSegment(seg);
					if (col) upsert(col);
				}
			}
			continue;
		}

		const segments = splitColumns(sql.slice(qn.end, stmtEnd));
		let sawAdd = false;
		for (const seg of segments) {
			const rawText = seg.text.trim();
			if (!rawText) continue;
			const renameCol =
				/^rename\s+(?:column\s+)?[`"[]?([\w$]+)[`"\]]?\s+to\s+[`"[]?([\w$]+)/i.exec(
					rawText,
				);
			if (renameCol && table) {
				const target = table.columns.find(
					(c) => c.name.toLowerCase() === (renameCol[1] ?? '').toLowerCase(),
				);
				if (target) target.name = renameCol[2] ?? target.name;
				continue;
			}
			const renameTable = /^rename\s+to\s+/i.exec(rawText);
			if (renameTable && table) {
				const nqn = readQualifiedName(rawText, renameTable[0].length);
				if (nqn) {
					const parts =
						options.tableNameMode === 'last'
							? [
									nqn.parts[nqn.parts.length - 1]?.split('.').pop() ??
										nqn.parts.join('.'),
								]
							: nqn.parts;
					table.name = parts.join('.');
				}
				continue;
			}
			const commentCol =
				/^comment\s+(?:column\s+)?[`"[]?([\w$]+)[`"\]]?\s+'((?:[^']|'')*)'/i.exec(
					rawText,
				);
			if (commentCol && table) {
				const target = table.columns.find(
					(c) => c.name.toLowerCase() === (commentCol[1] ?? '').toLowerCase(),
				);
				if (target) target.comment = unquote(commentCol[2] ?? '');
				continue;
			}
			const modifyMatch = /^modify\s+(?:column\s+)?/i.exec(rawText);
			if (modifyMatch) {
				const col = parseColumnSegment({
					text: rawText.slice(modifyMatch[0].length).trim(),
					lineComment: seg.lineComment,
				});
				// `MODIFY COLUMN x SET TAG (...)` has no type part; skip those
				if (col && !/^set$/i.test(col.rawType)) upsert(col);
				continue;
			}
			const alterCol =
				/^alter\s+(?:column\s+)?[`"[]?([\w$]+)[`"\]]?\s+(.+)$/i.exec(rawText);
			if (alterCol) {
				let typeText = (alterCol[2] ?? '').trim();
				typeText = typeText
					.replace(/^(?:set\s+data\s+type|type)\s+/i, '')
					.trim();
				if (!typeText || /^(set|drop)\b/i.test(typeText)) continue;
				const col = parseColumnSegment({
					text: `${alterCol[1]} ${typeText}`,
					lineComment: seg.lineComment,
				});
				if (col) upsert(col);
				continue;
			}
			const dropMatch =
				/^drop\s+(?:column\s+)?(?:if\s+exists\s+)?[`"[]?([\w$]+)/i.exec(
					rawText,
				);
			if (
				/^drop\b/i.test(rawText) &&
				dropMatch &&
				!/^drop\s+(constraint|primary|foreign|unique|index|key|check)/i.test(
					rawText,
				)
			) {
				dropColumn(dropMatch[1] ?? '');
				continue;
			}
			const addMatch = /^add\s+(?:column\s+)?(?:if\s+not\s+exists\s+)?/i.exec(
				rawText,
			);
			let text = rawText;
			if (addMatch) {
				text = rawText.slice(addMatch[0].length).trim();
				sawAdd = true;
			} else if (
				!sawAdd ||
				ALTER_ACTION.test(rawText) ||
				/^(add|drop|rename)\s/i.test(rawText)
			) {
				continue;
			}
			const col = parseColumnSegment({ text, lineComment: seg.lineComment });
			if (col) upsert(col);
		}
	}
}

function applyEnumTypes(masked: string, tables: ParsedTable[]): void {
	const types = new Map<string, string[]>();
	const re = /\bcreate\s+type\s+/gi;
	for (const match of masked.matchAll(re)) {
		const qn = readQualifiedName(masked, match.index + match[0].length);
		if (!qn) continue;
		const asRe = /\bas\s+enum\s*\(/gi;
		asRe.lastIndex = qn.end;
		const m = asRe.exec(masked);
		if (!m || m.index - qn.end > 40) continue;
		const open = m.index + m[0].length - 1;
		const scanned = scanBalanced(masked, open);
		if (!scanned) continue;
		const values = splitTopLevelArgs(scanned.inner)
			.map((v) => unquote(v.trim()))
			.filter(Boolean);
		const typeName = (qn.parts[qn.parts.length - 1] ?? '').toLowerCase();
		if (typeName && values.length) types.set(typeName, values);
	}
	if (!types.size) return;
	for (const table of tables) {
		for (const col of table.columns) {
			if (col.enumValues?.length) continue;
			const base = col.rawType
				.toLowerCase()
				.trim()
				.split(/[\s(<[]/)[0]
				?.split('.')
				.pop();
			if (base && types.has(base)) col.enumValues = types.get(base);
		}
	}
}

function applyCommentsOn(masked: string, tables: ParsedTable[]): void {
	const ident = '(?:`[^`]+`|"[^"]+"|\\[[^\\]]+\\]|[\\w$]+)';
	const re = new RegExp(
		`\\bcomment\\s+on\\s+(column|table)\\s+(${ident}(?:\\s*\\.\\s*${ident})*)\\s+is\\s+('(?:[^']|'')*')`,
		'gi',
	);
	for (const m of masked.matchAll(re)) {
		const kind = (m[1] ?? '').toLowerCase();
		const parts = (m[2] ?? '')
			.split('.')
			.map((p) => p.trim().replace(/^[`"[]|[`"\]]$/g, ''))
			.filter(Boolean);
		const value = unquote(m[3] ?? '');
		if (!value) continue;
		if (kind === 'table') {
			const table = findTableByParts(tables, parts);
			if (table) table.meta = [value, ...(table.meta ?? [])];
		} else {
			const colName = parts.pop();
			const table = findTableByParts(tables, parts);
			const col = table?.columns.find(
				(c) => c.name.toLowerCase() === (colName ?? '').toLowerCase(),
			);
			if (col) col.comment = value;
		}
	}
}

/** Parse CREATE INDEX statements and group column names by (normalized) table name. */
export function parseIndexes(
	sql: string,
): Map<string, { name: string; columns: string[] }[]> {
	const map = new Map<string, { name: string; columns: string[] }[]>();
	const ident = '(?:`[^`]+`|"[^"]+"|\\[[^\\]]+\\]|[\\w$]+)';
	const re = new RegExp(
		`\\bcreate\\s+(?:unique\\s+)?index\\s+(?:if\\s+not\\s+exists\\s+)?(${ident}(?:\\s*\\.\\s*${ident})*)\\s+on\\s+(${ident}(?:\\s*\\.\\s*${ident})*)\\s*\\(([^)]*)\\)`,
		'gi',
	);
	for (const m of sql.matchAll(re)) {
		const clean = (s: string) => s.replace(/[`"[\]]/g, '');
		const indexName =
			clean(m[1] ?? '')
				.split('.')
				.pop() ?? m[1];
		const tableName = clean(m[2] ?? '').trim();
		const cols = (m[3] ?? '')
			.split(',')
			.map((c) => clean(c.trim().split(/\s+/)[0] ?? ''))
			.filter(Boolean);
		const keys = new Set([
			tableName.toLowerCase(),
			tableName.split('.').pop()?.toLowerCase() ?? '',
		]);
		for (const key of keys) {
			if (!key) continue;
			const arr = map.get(key) ?? [];
			arr.push({ name: indexName, columns: cols });
			map.set(key, arr);
		}
	}
	return map;
}
