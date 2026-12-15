#!/usr/bin/env node
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import process from 'node:process';
import { parseArgs } from 'node:util';
import pkg from '../package.json' with { type: 'json' };
import { DIALECTS, resolveDialect } from '../src/index';

const HELP = `Usage: sql2dts <input.sql|-> [options]

Options:
  -d, --database <name>   Database dialect: ${Object.keys(DIALECTS).join(', ')} (default: mysql)
  -o, --output <path>     Output .d.ts path (default: <dialect>.d.ts)
      --namespace <name>  Wrap interfaces in declare namespace <name>
  -c, --camel-case        Convert field names to camelCase
      --stdout            Write .d.ts to stdout instead of a file
      --strict            Fail when no CREATE TABLE definitions can be parsed
  -v, --version           Show version
  -h, --help              Show this help
`;

function fail(message: string): never {
	console.error(`❌ ${message}`);
	process.exit(1);
}

let values: Record<string, string | boolean | undefined>;
let positionals: string[];
try {
	const parsed = parseArgs({
		args: process.argv.slice(2),
		allowPositionals: true,
		options: {
			database: { type: 'string', short: 'd' },
			output: { type: 'string', short: 'o' },
			namespace: { type: 'string' },
			'camel-case': { type: 'boolean', short: 'c', default: false },
			stdout: { type: 'boolean', default: false },
			strict: { type: 'boolean', default: false },
			version: { type: 'boolean', short: 'v', default: false },
			help: { type: 'boolean', short: 'h', default: false },
		},
	});
	values = parsed.values;
	positionals = parsed.positionals;
} catch (e) {
	fail(e instanceof Error ? e.message : String(e));
}

if (values.help) {
	console.log(HELP);
	process.exit(0);
}
if (values.version) {
	console.log(pkg.version);
	process.exit(0);
}
if (positionals.length !== 1) {
	fail(`Expected exactly one input SQL file.\n\n${HELP}`);
}

const dialectArg = (values.database as string | undefined) ?? 'mysql';
const dialect = resolveDialect(dialectArg);
if (!dialect) {
	fail(
		`Unknown database dialect: ${dialectArg}. Supported: ${Object.keys(DIALECTS).join(', ')}`,
	);
}

const inputArg = positionals[0];
let sql: string;
if (inputArg === '-') {
	sql = readFileSync(0, 'utf-8');
} else {
	if (!existsSync(inputArg)) fail(`SQL file not found: ${inputArg}`);
	sql = readFileSync(inputArg, 'utf-8');
}

let dts: string;
try {
	dts = DIALECTS[dialect](sql, {
		namespace: values.namespace as string | undefined,
		camelCase: values['camel-case'] ? true : undefined,
		strict: values.strict ? true : undefined,
		onWarning: (message) => console.error(`⚠️ ${message}`),
	});
} catch (e) {
	fail(e instanceof Error ? e.message : String(e));
}
if (!dts.trim()) {
	fail('No TypeScript definitions generated from SQL (no CREATE TABLE found).');
}

if (values.stdout || values.output === '-') {
	console.log(dts);
} else {
	const output = (values.output as string | undefined) ?? `${dialect}.d.ts`;
	const dir = dirname(output);
	if (dir && dir !== '.') mkdirSync(dir, { recursive: true });
	writeFileSync(output, dts.endsWith('\n') ? dts : `${dts}\n`);
	console.log(`✅ Generated .d.ts saved to: ${resolve(output)}`);
}
