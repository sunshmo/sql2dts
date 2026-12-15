import pkg from '../package.json' with { type: 'json' };
import { generate as generateForAthena } from './athena';
import { generate as generateForBigquery } from './bigquery';
import { generate as generateForCassandra } from './cassandra';
import { generate as generateForClickhouse } from './clickhouse';
import { generate as generateForCockroachdb } from './cockroachdb';
import type { GenerateOptions } from './core/types';
import { generate as generateForDuckdb } from './duckdb';
import { generate as generateForFlink } from './flink';
import { generate as generateForHive } from './hive';
import { generate as generateForIbmdb2 } from './ibmdb2';
import { generate as generateForMariadb } from './mariadb';
import { generate as generateForMysql } from './mysql';
import { generate as generateForNeo4j } from './neo4j';
import { generate as generateForOracle } from './oracle';
import { generate as generateForPostgre } from './postgre';
import { generate as generateForPresto } from './presto';
import { generate as generateForRedshift } from './redshift';
import { generate as generateForSnowflake } from './snowflake';
import { generate as generateForSpanner } from './spanner';
import { generate as generateForSqlite } from './sqlite';
import { generate as generateForSqlserver } from './sqlserver';

export type { GenerateOptions, ParsedColumn, ParsedTable } from './core/types';
export { Sql2DtsError } from './core/types';
export const VERSION: string = pkg.version;

export {
	generateForAthena,
	generateForBigquery,
	generateForCassandra,
	generateForClickhouse,
	generateForCockroachdb,
	generateForDuckdb,
	generateForFlink,
	generateForHive,
	generateForIbmdb2,
	generateForMariadb,
	generateForMysql,
	generateForNeo4j,
	generateForOracle,
	generateForPostgre,
	generateForPresto,
	generateForRedshift,
	generateForSnowflake,
	generateForSpanner,
	generateForSqlite,
	generateForSqlserver,
};

export const DIALECTS = {
	athena: generateForAthena,
	bigquery: generateForBigquery,
	cassandra: generateForCassandra,
	clickhouse: generateForClickhouse,
	cockroachdb: generateForCockroachdb,
	duckdb: generateForDuckdb,
	flink: generateForFlink,
	hive: generateForHive,
	ibmdb2: generateForIbmdb2,
	mariadb: generateForMariadb,
	mysql: generateForMysql,
	neo4j: generateForNeo4j,
	oracle: generateForOracle,
	postgre: generateForPostgre,
	presto: generateForPresto,
	redshift: generateForRedshift,
	snowflake: generateForSnowflake,
	spanner: generateForSpanner,
	sqlite: generateForSqlite,
	sqlserver: generateForSqlserver,
} as const;

export type DialectName = keyof typeof DIALECTS;

const DIALECT_ALIASES: Record<string, DialectName> = {
	postgres: 'postgre',
	postgresql: 'postgre',
	pg: 'postgre',
	mssql: 'sqlserver',
	db2: 'ibmdb2',
};

export function resolveDialect(name: string): DialectName | undefined {
	const key = name.trim().toLowerCase();
	if (key in DIALECTS) return key as DialectName;
	return DIALECT_ALIASES[key];
}

export function generate(
	sql: string,
	dialect = 'mysql',
	options: GenerateOptions = {},
): string {
	const resolved = resolveDialect(dialect);
	if (!resolved) {
		throw new Error(
			`Unknown database dialect: ${dialect}. Supported: ${Object.keys(DIALECTS).join(', ')}`,
		);
	}
	return DIALECTS[resolved](sql, options);
}
