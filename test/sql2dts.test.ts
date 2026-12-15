import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';
import {
	DIALECTS,
	generate,
	generateForBigquery,
	generateForCassandra,
	generateForClickhouse,
	generateForDuckdb,
	generateForMysql,
	generateForPostgre,
	generateForSqlite,
	resolveDialect,
	Sql2DtsError,
	VERSION,
} from '../src/index.ts';

const root = fileURLToPath(new URL('..', import.meta.url));

test('mysql: IF NOT EXISTS, schema-qualified name, no trailing semicolon', () => {
	const out = generateForMysql(
		'CREATE TABLE IF NOT EXISTS mydb.users (id BIGINT PRIMARY KEY, user_name VARCHAR(50) NOT NULL)',
	);
	assert.match(out, /interface MydbUsers/);
	assert.match(out, /id: number;/);
	assert.match(out, /userName: string;/);
});

test('mysql: nested parens, enum with comma inside value, CHECK constraint', () => {
	const out = generateForMysql(
		"CREATE TABLE t (id INT NOT NULL, price DECIMAL(10,2) DEFAULT 0, status ENUM('a,b','c') DEFAULT 'a,b', CHECK (price > 0)) ENGINE=InnoDB;",
	);
	assert.match(out, /price\?: number;/);
	assert.match(out, /status\?: 'a,b' \| 'c';/);
	assert.doesNotMatch(out, /CHECK/);
});

test('point type is not number (word-boundary type matching)', () => {
	const out = generateForPostgre('CREATE TABLE t (p POINT, i INT NOT NULL);');
	assert.match(out, /p\?: any;/);
	assert.match(out, /i: number;/);
});

test('options: namespace works for every dialect (duckdb/sqlite previously ignored)', () => {
	for (const gen of [
		DIALECTS.duckdb,
		DIALECTS.sqlite,
		DIALECTS.cassandra,
		DIALECTS.mysql,
	]) {
		const out = gen('CREATE TABLE t (id INT NOT NULL);', { namespace: 'Db' });
		assert.match(out, /^declare namespace Db \{/);
		assert.match(out, /\ninterface T \{/);
	}
});

test('options: camelCase override, dateType, bigInt, binaryType, customTypes', () => {
	const pg = generateForPostgre(
		'CREATE TABLE t (user_name TEXT NOT NULL, created_at TIMESTAMP, n BIGINT, data BYTEA, geo GEOMETRY_CUSTOM);',
		{
			camelCase: true,
			dateType: 'Date',
			bigInt: 'bigint',
			binaryType: 'Uint8Array',
			customTypes: { geometry_custom: 'string' },
		},
	);
	assert.match(pg, /userName: string;/);
	assert.match(pg, /createdAt\?: Date;/);
	assert.match(pg, /n\?: bigint;/);
	assert.match(pg, /data\?: Uint8Array;/);
	assert.match(pg, /geo\?: string;/);
});

test('cassandra: only PK column required, last column present, containers', () => {
	const out = generateForCassandra(
		'CREATE TABLE t (id uuid PRIMARY KEY, name text, scores list<float>, m map<text, int>, f frozen<list<float>>);',
	);
	assert.match(out, /id: string;/);
	assert.match(out, /name\?: string;/);
	assert.match(out, /scores\?: number\[\];/);
	assert.match(out, /f\?: number\[\];/);
});

test('sqlite: PRIMARY KEY not a column, indexes as JSDoc not const', () => {
	const out = generateForSqlite(
		'CREATE TABLE a (id INTEGER PRIMARY KEY, x TEXT);\nCREATE TABLE b (id INTEGER PRIMARY KEY, y TEXT);\nCREATE INDEX idx1 ON a (x);\nCREATE INDEX idx2 ON b (y);',
	);
	assert.doesNotMatch(out, /PRIMARY:/);
	assert.doesNotMatch(out, /export const indexes/);
	assert.match(out, /Index: idx1 \(x\)/);
	assert.match(out, /Index: idx2 \(y\)/);
});

test('clickhouse: Nullable(T) maps to T | null, fields required by default', () => {
	const out = generateForClickhouse(
		'CREATE TABLE t (id Int64, name Nullable(String), ENGINE = Memory);',
	);
	assert.match(out, /id: number;/);
	assert.match(out, /name: string \| null;/);
});

test('commented-out CREATE TABLE is ignored; CTAS SELECT * expands known source', () => {
	const out = generateForMysql(
		'-- CREATE TABLE ghost (id INT);\nCREATE TABLE real_t (id INT NOT NULL);\nCREATE TABLE ctas AS SELECT * FROM real_t;',
	);
	assert.match(out, /interface RealT/);
	assert.match(out, /interface Ctas \{\n\s{2}id: number;/);
	assert.doesNotMatch(out, /ghost/);
});

test('generic generate() and dialect resolution', () => {
	assert.equal(Object.keys(DIALECTS).length, 20);
	assert.equal(resolveDialect('postgres'), 'postgre');
	assert.equal(resolveDialect('PostgreSQL'), 'postgre');
	assert.match(
		generate('CREATE TABLE t (id INT NOT NULL);', 'sqlite'),
		/interface T/,
	);
	assert.throws(
		() => generate('CREATE TABLE t (id INT);', 'nope'),
		/Unknown database dialect/,
	);
});

for (const dialect of Object.keys(DIALECTS)) {
	test(`snapshot: ${dialect} test/${dialect}.sql matches test/${dialect}.d.ts`, () => {
		const sql = readFileSync(join(root, 'test', `${dialect}.sql`), 'utf-8');
		const golden = readFileSync(
			join(root, 'test', `${dialect}.d.ts`),
			'utf-8',
		).replace(/\n$/, '');
		assert.equal(DIALECTS[dialect as keyof typeof DIALECTS](sql), golden);
	});
}

test('alter table: ADD COLUMN (list and bare), DROP COLUMN, standalone ALTER creates table', () => {
	const out = generateForPostgre(
		'CREATE TABLE t (id INT NOT NULL, keep TEXT); ALTER TABLE t ADD COLUMN extra INT DEFAULT 0, ADD COLUMN note VARCHAR(9); ALTER TABLE t DROP COLUMN keep; ALTER TABLE ghost ADD COLUMN g BOOLEAN NOT NULL;',
	);
	assert.match(out, /extra\?: number;/);
	assert.match(out, /note\?: string;/);
	assert.doesNotMatch(out, /keep/);
	assert.match(out, /interface Ghost \{\n {2}g: boolean;/);
	const listForm = generateForPostgre(
		'CREATE TABLE t (id INT NOT NULL); ALTER TABLE t ADD COLUMN (a INT NOT NULL, b TEXT);',
	);
	assert.match(listForm, /a: number;/);
	assert.match(listForm, /b\?: string;/);
});

test('comment on column/table statements are applied', () => {
	const out = generateForPostgre(
		"CREATE TABLE t (id INT NOT NULL); COMMENT ON TABLE t IS '用户表'; COMMENT ON COLUMN t.id IS '主键';",
	);
	assert.match(out, /\/\*\*\n \* 用户表\n \*\//);
	assert.match(out, /id: number; \/\/ 主键/);
});

test('postgres CREATE TYPE AS ENUM applies to columns using the type', () => {
	const out = generateForPostgre(
		"CREATE TYPE mood AS ENUM ('happy','sad'); CREATE TABLE t (m mood NOT NULL, x TEXT);",
	);
	assert.match(out, /m: 'happy' \| 'sad';/);
});

test('create view with explicit column list is parsed for all dialects', () => {
	const out = generateForMysql(
		'CREATE VIEW v (id, name) AS SELECT id, name FROM users;',
	);
	assert.match(out, /export interface V/);
	assert.match(
		generateForMysql('CREATE VIEW v2 AS SELECT 1 AS x;'),
		/interface V2 \{\n\s{2}x\?: any;/,
	);
});

test('options: nullStyle, commentStyle jsdoc, readonlyFields, strict', () => {
	const sql =
		"CREATE TABLE t (id INT PRIMARY KEY, nick VARCHAR(9) COMMENT '昵称', req TEXT NOT NULL);";
	const base = generateForDuckdb(sql);
	assert.match(base, /nick\?: string;/);
	const nullUnion = generateForDuckdb(sql, { nullStyle: 'null-union' });
	assert.match(nullUnion, /nick: string \| null;/);
	assert.doesNotMatch(nullUnion, /nick\?/);
	const both = generateForDuckdb(sql, { nullStyle: 'both' });
	assert.match(both, /nick\?: string \| null;/);
	const jsdoc = generateForDuckdb(sql, { commentStyle: 'jsdoc' });
	assert.match(jsdoc, /\/\*\*\n {3}\* 昵称\n {3}\*\//);
	const ro = generateForDuckdb(sql, { readonlyFields: 'primary' });
	assert.match(ro, /readonly id:/);
	assert.throws(
		() => generateForDuckdb('SELECT 1;', { strict: true }),
		/No CREATE TABLE/,
	);
	assert.equal(generateForDuckdb('SELECT 1;'), '');
});

test('options: enumStyle alias dedupes identical value sets', () => {
	const out = generateForMysql(
		"CREATE TABLE a (s1 ENUM('x','y') NOT NULL, s2 ENUM('x','y')); CREATE TABLE b (s3 ENUM('x','y'));",
		{ enumStyle: 'alias' },
	);
	assert.match(out, /export type S1Enum = 'x' \| 'y';/);
	assert.equal((out.match(/type S1Enum/g) ?? []).length, 1);
	assert.match(out, /s1: S1Enum;/);
	assert.match(out, /s3\?: S1Enum;/);
});

test('name collisions are deduped for interfaces and camelCased fields', () => {
	const out = generateForMysql(
		'CREATE TABLE a.users (id INT NOT NULL); CREATE TABLE a_users (x INT NOT NULL); CREATE TABLE c (user_name TEXT, userName TEXT);',
	);
	assert.match(out, /interface AUsers \{/);
	assert.match(out, /interface AUsers2 \{/);
	assert.match(out, /userName\?: string;/);
	assert.match(out, /userName2\?: string;/);
});

test('alter table: RENAME COLUMN and RENAME TABLE', () => {
	const out = generateForPostgre(
		'CREATE TABLE t (id INT NOT NULL, old_name TEXT); ALTER TABLE t RENAME COLUMN old_name TO new_name; ALTER TABLE t RENAME TO users;',
	);
	assert.match(out, /interface Users/);
	assert.match(out, /new_name\?: string;/);
	assert.doesNotMatch(out, /old_name/);
});

test('views without column list: columns inferred from SELECT list; star and CTAS skipped', () => {
	const out = generateForPostgre(
		'CREATE VIEW v AS SELECT id, u.name AS user_name, count(*) AS cnt FROM users u; CREATE VIEW star AS SELECT * FROM t;',
	);
	assert.match(
		out,
		/interface V \{\n\s{2}id\?: any;\n\s{2}user_name\?: any;\n\s{2}cnt\?: any;/,
	);
	assert.doesNotMatch(out, /Star/);
	assert.match(
		generateForMysql('CREATE TABLE ctas AS SELECT id FROM t;'),
		/interface Ctas \{\n\s{2}id\?: any;/,
	);
});

test('edge inputs: BOM, CRLF, hyphenated quoted identifiers, reserved-word columns', () => {
	const out = generateForBigquery(
		'\uFEFFCREATE OR REPLACE TABLE `my-proj.my-ds.my-table` (\r\n  `select` STRING,\r\n  `user-id` INT64\r\n);',
	);
	assert.match(out, /interface MyTable/);
	assert.match(out, /select\?: string;/);
	assert.match(out, /"user-id"\?: number;/);
});

test('spanner STRUCT and bigquery anonymous struct become tuples; mysql SERIAL is number', () => {
	assert.match(
		DIALECTS.spanner('CREATE TABLE t (s STRUCT<INT64, STRING> NOT NULL);'),
		/s: \[number, string\];/,
	);
	assert.match(
		DIALECTS.bigquery(
			'CREATE OR REPLACE TABLE p.d.t (s STRUCT<ARRAY<INT64>>);',
		),
		/s\?: \[number\[\]\];/,
	);
	assert.match(
		generateForMysql('CREATE TABLE t (s SERIAL NOT NULL);'),
		/s: number;/,
	);
});

test('view and CTAS columns inherit source types, CAST types, and nullability', () => {
	const out = generateForPostgre(
		'CREATE TABLE users (id INT NOT NULL, name TEXT); CREATE VIEW v AS SELECT u.id, u.name AS user_name, CAST(u.id AS VARCHAR(20)) AS id_text, count(*) AS cnt FROM users u; CREATE TABLE copy_t AS SELECT id, name FROM users;',
	);
	assert.match(out, /interface V \{[\s\S]*?id: number;/);
	assert.match(out, /user_name\?: string;/);
	assert.match(out, /id_text\?: string;/);
	assert.match(out, /cnt\?: any;/);
	assert.match(out, /interface CopyT \{[\s\S]*?id: number;/);
});

test('warnings: duplicate names, skipped star view, orphan ALTER; VERSION and Sql2DtsError', () => {
	const warnings: string[] = [];
	const out = generateForMysql(
		'CREATE TABLE a.users (id INT NOT NULL); CREATE TABLE a_users (x INT); CREATE VIEW star AS SELECT * FROM missing_table; ALTER TABLE ghost ADD COLUMN g INT;',
		{ onWarning: (m) => warnings.push(m) },
	);
	assert.match(out, /interface AUsers2/);
	assert.ok(
		warnings.some((m) => m.includes('Duplicate interface name "AUsers"')),
	);
	assert.ok(warnings.some((m) => m.includes('Skipped SELECT *')));
	assert.ok(warnings.some((m) => m.includes('no matching CREATE TABLE')));
	const pkg = JSON.parse(readFileSync(join(root, 'package.json'), 'utf-8'));
	assert.equal(VERSION, pkg.version);
	assert.throws(
		() => generateForMysql('SELECT 1;', { strict: true }),
		Sql2DtsError,
	);
});

test('robustness: malformed inputs never throw (non-strict) and return a string', () => {
	const inputs = [
		'',
		'CREATE TABLE',
		'CREATE TABLE t (',
		'(((',
		'CREATE TABLE t (a );',
		'ALTER TABLE',
		'CREATE VIEW v AS SELECT',
		'CREATE TABLE t (id INT,',
		"CREATE TABLE t (s VARCHAR(9) DEFAULT 'unterminated);",
		'\u0000\uFFFD garbage ;;;',
	];
	for (const sql of inputs) {
		assert.equal(typeof generateForMysql(sql), 'string', JSON.stringify(sql));
		assert.equal(typeof DIALECTS.duckdb(sql), 'string', JSON.stringify(sql));
	}
});

test('performance: 3000-table schema parses quickly', () => {
	const parts: string[] = [];
	for (let i = 0; i < 3000; i++) {
		parts.push(
			`CREATE TABLE t${i} (id INT NOT NULL, name VARCHAR(50), amt DECIMAL(10,2), created_at TIMESTAMP);`,
		);
	}
	const started = performance.now();
	const out = generateForMysql(parts.join('\n'));
	const elapsed = performance.now() - started;
	assert.equal((out.match(/export interface/g) ?? []).length, 3000);
	assert.ok(elapsed < 5000, `took ${elapsed.toFixed(0)}ms`);
});

test('generated declarations compile under tsc --strict (never skipLibCheck)', () => {
	const dir = mkdtempSync(join(tmpdir(), 'sql2dts-tsc-'));
	const allOptionsSql =
		"CREATE TABLE t (id BIGINT PRIMARY KEY, status ENUM('a','b') NOT NULL, created_at TIMESTAMP, data BLOB, note TEXT COMMENT 'hi');";
	writeFileSync(
		join(dir, 'a.d.ts'),
		generateForMysql(allOptionsSql, {
			namespace: 'Db',
			enumStyle: 'alias',
			commentStyle: 'jsdoc',
			readonlyFields: true,
			nullStyle: 'both',
			dateType: 'Date',
			bigInt: 'bigint',
			binaryType: 'Uint8Array',
			strict: true,
		}),
	);
	writeFileSync(
		join(dir, 'b.d.ts'),
		generateForPostgre(
			'CREATE TABLE p (id SERIAL PRIMARY KEY, geo GEOMETRY_CUSTOM, tags TEXT[]);',
			{ customTypes: { geometry_custom: 'string' } },
		),
	);
	const goldens = Object.keys(DIALECTS).map((d) =>
		join(root, 'test', `${d}.d.ts`),
	);
	const tscBin = join(root, 'node_modules', '.bin', 'tsc');
	const r = spawnSync(
		tscBin,
		[
			'--noEmit',
			'--strict',
			'--skipLibCheck',
			'false',
			'--target',
			'es2022',
			'--module',
			'esnext',
			'--moduleResolution',
			'bundler',
			join(dir, 'a.d.ts'),
			join(dir, 'b.d.ts'),
			...goldens,
		],
		{ cwd: root, encoding: 'utf-8' },
	);
	assert.equal(r.status, 0, `${r.stdout}\n${r.stderr}`);
});

test('fuzz: deterministic random token soups never throw', () => {
	let seed = 123456789;
	const rand = () => {
		seed = (seed * 1103515245 + 12345) % 2147483648;
		return seed / 2147483648;
	};
	const tokens = [
		'CREATE',
		'TABLE',
		'VIEW',
		'ALTER',
		'INT',
		'TEXT',
		'(',
		')',
		',',
		';',
		'SELECT',
		'*',
		'AS',
		'`x`',
		"'a,b'",
		'--c\n',
		'/*x*/',
		'<',
		'>',
		'{',
		'}',
		"'",
		'"',
		'\\',
		'\n',
		'NULL',
		'PRIMARY KEY',
		"ENUM('a')",
		'`é`',
		'ADD COLUMN',
		'COMMENT ON',
		'CAST(',
		'/*',
		'*/',
		'#x\n',
	];
	const dialects = [
		DIALECTS.mysql,
		DIALECTS.postgre,
		DIALECTS.duckdb,
		DIALECTS.bigquery,
		DIALECTS.neo4j,
	];
	for (let i = 0; i < 300; i++) {
		const len = 1 + Math.floor(rand() * 60);
		let sql = '';
		for (let j = 0; j < len; j++) {
			sql += `${tokens[Math.floor(rand() * tokens.length)]} `;
		}
		for (const gen of dialects) {
			assert.equal(typeof gen(sql), 'string');
		}
	}
});

test('dollar-quoted function bodies do not produce phantom tables', () => {
	const out = generateForPostgre(
		'CREATE FUNCTION f() RETURNS void AS $$ CREATE TABLE fake (x INT); $$ LANGUAGE plpgsql; CREATE TABLE real_t (id INT NOT NULL); CREATE FUNCTION g() RETURNS void AS $body$ BEGIN CREATE TABLE fake2 (y INT); END; $body$ LANGUAGE plpgsql;',
	);
	assert.match(out, /interface RealT/);
	assert.doesNotMatch(out, /Fake/);
});

test('forward view chains resolve types; SELECT * expands known sources', () => {
	const out = generateForPostgre(
		'CREATE VIEW v2 AS SELECT id FROM v1; CREATE VIEW v1 AS SELECT id FROM users; CREATE TABLE users (id INT NOT NULL, name TEXT); CREATE VIEW star AS SELECT * FROM users;',
	);
	assert.match(out, /interface V2 \{\n\s{2}id: number;/);
	assert.match(out, /interface V1 \{\n\s{2}id: number;/);
	assert.match(
		out,
		/interface Star \{\n\s{2}id: number;\n\s{2}name\?: string;/,
	);
	const joinStar = generateForPostgre(
		'CREATE TABLE a (id INT NOT NULL); CREATE TABLE b (x INT NOT NULL); CREATE VIEW js AS SELECT * FROM a JOIN b ON a.id = b.x;',
	);
	assert.doesNotMatch(joinStar, /interface Js/);
});

test('alter column type changes apply (TYPE and SET DATA TYPE forms)', () => {
	const out = generateForPostgre(
		'CREATE TABLE t (x INT, y INT); ALTER TABLE t ALTER COLUMN x TYPE TEXT; ALTER TABLE t ALTER COLUMN y SET DATA TYPE VARCHAR(9);',
	);
	assert.match(out, /x\?: string;/);
	assert.match(out, /y\?: string;/);
});

test('LIKE and PARTITION OF inherit columns from same-file source tables', () => {
	const pg = generateForPostgre(
		'CREATE TABLE base (id INT NOT NULL, name TEXT); CREATE TABLE part_t PARTITION OF base DEFAULT;',
	);
	assert.match(pg, /interface PartT \{[\s\S]*?id: number;/);
	const my = generateForMysql(
		'CREATE TABLE base (id INT NOT NULL, name TEXT); CREATE TABLE copy1 LIKE base; CREATE TABLE copy2 (LIKE base, extra INT);',
	);
	assert.match(my, /interface Copy1 \{[\s\S]*?name\?: string;/);
	assert.match(my, /interface Copy2 \{[\s\S]*?extra\?: number;/);
});

test('p2 type mappings: pg network/xml/range, clickhouse Nested, snowflake geography', () => {
	const pg = generateForPostgre(
		'CREATE TABLE t (a INET, b XML, c TSVECTOR, d INT4RANGE, e TSTZMULTIRANGE);',
	);
	assert.match(pg, /a\?: string;/);
	assert.match(pg, /b\?: string;/);
	assert.match(pg, /c\?: string;/);
	assert.match(pg, /d\?: \{ lower: number; upper: number \};/);
	assert.match(pg, /e\?: \{ lower: string; upper: string \}\[\];/);
	const ch = DIALECTS.clickhouse(
		'CREATE TABLE t (n Nested(name String, val Int64));',
	);
	assert.match(ch, /n: \{ name: string; val: number \}\[\];/);
	const sf = DIALECTS.snowflake('CREATE TABLE t (g GEOGRAPHY);');
	assert.match(sf, /g\?: string;/);
});

function runCli(args: string[]) {
	const tsxCli = join(root, 'node_modules', 'tsx', 'dist', 'cli.mjs');
	return spawnSync(
		process.execPath,
		[tsxCli, join(root, 'bin', 'index.ts'), ...args],
		{
			cwd: mkdtempSync(join(tmpdir(), 'sql2dts-')),
			encoding: 'utf-8',
		},
	);
}

test('cli: unknown dialect exits nonzero and lists supported dialects', () => {
	const r = runCli([
		join(root, 'test', 'mysql.sql'),
		'-d',
		'bogus',
		'--stdout',
	]);
	assert.notEqual(r.status, 0);
	assert.match(r.stderr, /Unknown database dialect.*mysql/);
});

test('cli: missing file exits nonzero', () => {
	const r = runCli(['/nonexistent/nope.sql']);
	assert.notEqual(r.status, 0);
	assert.match(r.stderr, /not found/);
});

test('cli: --stdout, postgres alias, flags after positional', () => {
	const r = runCli([
		join(root, 'test', 'mysql.sql'),
		'-d',
		'postgres',
		'--stdout',
	]);
	assert.equal(r.status, 0, r.stderr);
	assert.match(r.stdout, /export interface User/);
});

test('cli: --namespace and no tables found exits nonzero', () => {
	const ok = runCli([
		join(root, 'test', 'mysql.sql'),
		'--stdout',
		'--namespace',
		'DbName',
	]);
	assert.equal(ok.status, 0, ok.stderr);
	assert.match(ok.stdout, /declare namespace DbName/);

	const empty = runCli(['-', '--strict']);
	assert.notEqual(empty.status, 0);
	assert.match(empty.stderr, /No CREATE TABLE/);
	const strictOk = runCli([
		join(root, 'test', 'mysql.sql'),
		'--stdout',
		'--strict',
	]);
	assert.equal(strictOk.status, 0, strictOk.stderr);
});
