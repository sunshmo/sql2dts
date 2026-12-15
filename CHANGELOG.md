# Changelog

## Unreleased

### Fixes

- PostgreSQL dollar-quoted strings (`$$...$$`, `$tag$...$tag$`) are masked during parsing, so DDL-looking text inside function bodies no longer produces phantom tables.
- View/CTAS column type resolution now iterates to a fixpoint and prefers resolved, non-view sources, so forward view chains (`v2 → v1 → base`) inherit correct types instead of `any`.
- `SELECT *` views/CTAS expand from a single same-file source table (multi-source/join stars are skipped with a warning); unresolved star placeholders no longer leave empty interfaces.
- `ALTER TABLE ... ALTER COLUMN x TYPE ...` / `SET DATA TYPE ...` now applies the new type (comments preserved).
- `CREATE TABLE x LIKE y` (standalone or inside the column list) and `PARTITION OF y` inherit columns from a same-file source table.

### Features

- PostgreSQL: `inet/cidr/macaddr/macaddr8/xml/tsvector/tsquery/jsonpath` map to `string`; range types map to `{ lower; upper }` (multirange to an array of that). ClickHouse `Nested(...)` maps to an object array. Snowflake `GEOGRAPHY` maps to `string`.

### Tooling

- Release workflow now publishes via npm Trusted Publishing (OIDC, no long-lived token) after verifying the packed tarball installs and runs; CI gained the same tarball smoke test.
- Upgraded `tsup` 8→9. TypeScript 7 and `@types/node` 26 were evaluated and deliberately **not** adopted: TS7 ships no compiler API (breaks the dts build even with the compat package), and Node 26 types would let the compiler accept APIs beyond the declared Node ≥20 engines.

## 0.1.0

### Breaking changes

- Parser rewritten on a shared core (`src/core/`): balanced-paren scanning replaces per-dialect regexes. Many previously truncated outputs are now complete (e.g. DuckDB, Snowflake, Athena).
- Primary-key columns are never optional (`?` is no longer emitted for them).
- Columns without `NOT NULL` now emit `?` for all dialects except ClickHouse/Neo4j (previously never). Use `optionalFields: false` to restore the old style.
- SQLite/SQLServer index info is emitted as a JSDoc comment instead of an invalid `export const indexes` in the `.d.ts`.
- Hive interfaces are now `export interface` (was `declare interface`), and Hive no longer emits blank comment lines or numeric pseudo-fields.
- Removed per-dialect subpath entry points (`sql2dts/mysql`, `sql2dts/dist/*`); use the named exports or `generate(sql, dialect, options)` from the package root. The published bundle is now a single entry point.

### Features

- Unified `GenerateOptions` for all 20 dialects: `namespace`, `camelCase`, `optionalFields`, `nullStyle` (`optional`/`null-union`/`both`), `commentStyle` (`line`/`jsdoc`), `enumStyle` (`union`/`alias`), `readonlyFields`, `strict`, `dateType`, `bigInt`, `binaryType`, `customTypes`.
- New entry points: `generate(sql, dialect, options)`, `DIALECTS` registry, `resolveDialect()` with aliases (`postgres`/`pg` → `postgre`, `mssql` → `sqlserver`, `db2` → `ibmdb2`).
- Parser now handles: `IF NOT EXISTS`, schema-qualified and hyphenated quoted names, missing trailing semicolon, nested parentheses, enums containing commas, `ALTER TABLE ... ADD/DROP/MODIFY/RENAME COLUMN` and table rename, `COMMENT ON COLUMN/TABLE`, PostgreSQL `CREATE TYPE ... AS ENUM`, `CREATE VIEW` with explicit column lists or plain SELECT-list inference, bracket-quoted indexes (SQLServer), and ignores commented-out DDL and CTAS.
- View/CTAS columns inferred from SELECT lists inherit the source column's type, enum values and nullability when the source table is defined in the same file; `CAST(expr AS type)` is honored. Recoverable problems are reported via the new `onWarning` option (CLI prints ⚠️ warnings), `strict` failures throw the new exported `Sql2DtsError`, and `VERSION` is exported. CI/audit hardening: release workflow with npm provenance, Dependabot, and a clean `pnpm audit` (devDependencies only; the runtime has zero dependencies).
- CLI: `--namespace`, `--camel-case`, `--stdout`, stdin input (`-`), `--version`, dialect validation, non-zero exit codes, automatic output directory creation.

### Fixes

- Cassandra primary keys no longer apply to every column; last column of a table is no longer dropped.
- `PRIMARY KEY` lines are no longer emitted as a `PRIMARY: any` field; type matching is word-boundary based (`point` is no longer `number`).

### Tooling

- Added test suite (`npm test`, 43 tests incl. per-dialect snapshots), `typecheck` (strict TS) and `lint` (Biome clean) scripts, CI workflow (Node 20/22), proper `exports`/`files`/`sideEffects` package fields. Node >= 20 required.
