# sql2dts

A command-line tool that converts SQL files into TypeScript type definition (.d.ts) files that support multiple database types. Can also be used in the browser.


## Installation

```bash
npm install -g sql2dts
```



## Usage

- [cli](#cli)
- [esm](#esm)
- [browser](#browser)



### cli

```bash
sql2dts <input.sql> [options]
```

**Parameters**

- `<input.sql>`: Required, path to the SQL file to convert (`-` reads from stdin)
- `-d, --database <name>`: Optional, specifies database type (default: 'mysql'; aliases: `postgres`/`postgresql`/`pg` → `postgre`, `mssql` → `sqlserver`, `db2` → `ibmdb2`)
- `-o, --output <path>`: Optional, specifies output file path (default: '<database>.d.ts'; `-o -` prints to stdout)
- `--namespace <name>`: Wrap interfaces in `declare namespace <name>`
- `-c, --camel-case`: Convert field names to camelCase (always on for MySQL)
- `--stdout`: Write generated definitions to stdout
- `--strict`: Fail (with `Sql2DtsError`) when no tables can be parsed; recoverable problems (duplicate names, skipped `SELECT *` views, orphan `ALTER TABLE`) are reported as `⚠️` warnings on stderr, or via the `onWarning` option in the API
- `-v, --version`, `-h, --help`

Exits non-zero for an unknown dialect, a missing input file, or when no `CREATE TABLE` definitions can be parsed. Output directories are created automatically.

**Supported Database Types**

Currently supported database types include:

- athena
- bigquery
- cassandra
- clickhouse
- cockroachdb
- duckdb
- flink
- hive
- ibmdb2
- mariadb
- mysql (default)
- neo4j
- oracle
- postgre
- presto
- redshift
- snowflake
- spanner
- sqlite
- sqlserver


**Examples**

1. Basic usage:
```bash
sql2dts schema.sql
```
Reads schema.sql and generates mysql.d.ts type definitions.



2. Specify database type:
```bash
sql2dts schema.sql -d postgre
```
Generates type definitions for PostgreSQL in the current directory.


3. Full usage:

```bash
sql2dts test/mysql.sql -o types/database.d.ts -d postgres --namespace DbName
```
Saves generated types to `types/database.d.ts`.

4. Absolute path:

```bash
sql2dts test/mysql.sql -o /path/to/abc.ts -d mysql
```

Saves generated types to `/path/to/abc.ts`.

5. Print to stdout / pipe:

```bash
sql2dts schema.sql -d postgres --stdout | head
cat schema.sql | sql2dts - -d sqlite
```


### esm

```js
import { generateForMysql } from 'sql2dts';

const sql = 'DROP TABLE IF EXISTS `file`;\n' +
  'CREATE TABLE `file` (\n' +
  '  `id` CHAR(36) NOT NULL,\n' +
  '  `filename` varchar(255) NOT NULL,\n' +
  '  PRIMARY KEY (`id`),\n' +
  ') ENGINE=InnoDB AUTO_INCREMENT=500 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;'

console.log(generateForMysql(sql));
console.log(generateForMysql(sql, { namespace: 'DbName' }));
```

All dialects accept the same `GenerateOptions`; there is also a generic entry point:

```js
import { generate, DIALECTS } from 'sql2dts';

generate(sql, 'postgres', { camelCase: true });
generate(sql, 'mysql', {
  dateType: 'Date',        // 'string' (default) | 'Date'
  bigInt: 'bigint',        // 'number' (default) | 'bigint' | 'string'
  binaryType: 'Uint8Array',// override Buffer/Uint8Array mapping
  customTypes: { geometry: 'string' },
  optionalFields: false,   // never emit `?`
});
```

| Option | Values | Default | Effect |
| --- | --- | --- | --- |
| `namespace` | string | — | Wrap interfaces in `declare namespace` |
| `camelCase` | boolean | `true` for MySQL, `false` otherwise | Convert field names to camelCase |
| `optionalFields` | boolean | dialect-dependent (see below) | Emit `?` for nullable/defaulted columns (except primary keys) |
| `nullStyle` | `'optional'` \| `'null-union'` \| `'both'` | `'optional'` | How nullability is expressed |
| `commentStyle` | `'line'` \| `'jsdoc'` | `'line'` | Column comment rendering |
| `enumStyle` | `'union'` \| `'alias'` | `'union'` | Inline unions or emitted `export type` aliases (deduped by value set) |
| `readonlyFields` | `boolean` \| `'primary'` | `false` | Prefix fields with `readonly` |
| `strict` | boolean | `false` | Throw `Sql2DtsError` when no tables are parsed |
| `dateType` | `'string'` \| `'Date'` | `'string'` | Date/time column mapping |
| `bigInt` | `'number'` \| `'bigint'` \| `'string'` | `'number'` | Mapping for bigint-family types |
| `binaryType` | string | dialect default (`Buffer`/`Uint8Array`) | Override binary mapping |
| `customTypes` | `Record<string, string>` | — | Map custom/UDT type names to TS types |
| `onWarning` | `(msg: string) => void` | — | Recoverable-problem notifications |

Notes: primary-key columns are never optional; for MySQL field names are camelCased by default (override with `camelCase: false`); index information (SQLite/SQLServer/CockroachDB) is emitted as a JSDoc comment above the interface. `ALTER TABLE ... ADD/DROP COLUMN`, `COMMENT ON COLUMN/TABLE`, explicit-column-list views and PostgreSQL `CREATE TYPE ... AS ENUM` are also understood. Further options: `nullStyle: 'null-union' | 'both'` (emit `| null` instead of/in addition to `?`), `commentStyle: 'jsdoc'`, `enumStyle: 'alias'` (emit named type aliases), `readonlyFields: true | 'primary'`, `strict: true` (throw when no tables are found). See `CHANGELOG.md` for the 0.1.0 breaking changes.


output Example:
```ts
interface File {
  id: string;
  filename: string;
}
```

Output Example (With Namespace):
```ts
namespace DbName {
  interface File {
    id: string;
    filename: string;
  }
}
```


### limitations

- This is a DDL text parser, not a full SQL engine: it does not execute SQL, resolve database functions, or validate that referenced tables/columns exist.
- Views and `CREATE TABLE ... AS SELECT` without an explicit column list are inferred from plain column/alias SELECT items; `SELECT *` expands when a single source table is defined in the same file, otherwise it is skipped with a warning. Inferred columns inherit the source column's type when available, otherwise `any`. `CAST(expr AS type)` is honored.
- Computed/generated columns without an explicit type, and dialect-specific types with no mapping (e.g. PostGIS geometry), become `any` unless you provide `customTypes`.
- `ALTER TABLE` actions other than `ADD/DROP/MODIFY/RENAME COLUMN` and table rename are ignored.
- Input is read into memory as a whole; very large dumps work but use RAM proportional to file size. Run `npm run bench` for rough throughput numbers (~1ms per typical schema file).

### browser

Need to introduce static resources

```html
<script src="https://unpkg.com/sql2dts"></script>
```

How to use it in browser.
```js
sql2dts.generateForMysql(sql);
```

