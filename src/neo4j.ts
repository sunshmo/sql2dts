import { renderTables } from './core/render';
import type { GenerateOptions, ParsedColumn, ParsedTable } from './core/types';

function inferType(value: string): string {
	const v = value.trim();
	if (/^(['"]).*\1$/.test(v)) return 'string';
	if (/^-?\d+$/.test(v)) return 'number';
	if (/^-?\d+\.\d+$/.test(v)) return 'number';
	if (/^(true|false)$/i.test(v)) return 'boolean';
	if (/^date\s*\(\s*(['"]).*\1\s*\)$/i.test(v)) return 'string';
	if (/^datetime\s*\(/i.test(v)) return 'string';
	if (/^point\s*\(/i.test(v)) return 'Record<string, any>';
	if (v.startsWith('[')) {
		const first = v.slice(1).trim();
		const inner =
			first.startsWith("'") || first.startsWith('"')
				? 'string'
				: /^\d/.test(first)
					? 'number'
					: 'any';
		return `${inner}[]`;
	}
	return 'any';
}

function parseCypher(cypher: string): ParsedTable[] {
	const entities: ParsedTable[] = [];
	const add = (
		label: string | undefined,
		properties: string,
		fallback: string,
	) => {
		const columns: ParsedColumn[] = [];
		const propRe =
			/([\w$]+)\s*:\s*('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|-?\d+(?:\.\d+)?|true|false|null|date\s*\([^)]*\)|datetime\s*\([^)]*\)|point\s*\((?:\{[^}]*\}|[^)]*)\)|\[[^\]]*\])/gi;
		for (const m of properties.matchAll(propRe)) {
			if (!columns.some((c) => c.name === m[1])) {
				columns.push({
					name: m[1],
					rawType: m[2],
					tsType: inferType(m[2]),
					isNullable: false,
				});
			}
		}
		if (columns.length) entities.push({ name: label || fallback, columns });
	};
	for (const m of cypher.matchAll(/\(:?(\w+)?\s*{([^}]*)}\)/g))
		add(m[1], m[2], 'UnnamedNode');
	for (const m of cypher.matchAll(/\[:?(\w+)?\s*{([^}]*)}\]/g))
		add(m[1], m[2], 'UnnamedRelationship');
	return entities;
}

export function generate(
	cypher: string,
	options: GenerateOptions = {},
): string {
	return renderTables(parseCypher(cypher), () => 'any', options, {
		optionalFields: false,
	});
}
