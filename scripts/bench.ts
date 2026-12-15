import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { DIALECTS } from '../src/index.ts';

const iterations = Number(process.env.BENCH_ITERATIONS ?? 50);
const testDir = join(fileURLToPath(new URL('..', import.meta.url)), 'test');
let totalMs = 0;
let totalBytes = 0;

for (const file of readdirSync(testDir)
	.filter((f) => f.endsWith('.sql'))
	.sort()) {
	const dialect = file.replace(/\.sql$/, '') as keyof typeof DIALECTS;
	const sql = readFileSync(join(testDir, file), 'utf-8');
	const started = performance.now();
	for (let i = 0; i < iterations; i++) DIALECTS[dialect](sql);
	const elapsed = performance.now() - started;
	totalMs += elapsed;
	totalBytes += sql.length;
	console.log(
		`${dialect.padEnd(12)} ${(sql.length / 1024).toFixed(1)} KiB  ${elapsed.toFixed(1)} ms / ${iterations} iters  ${(elapsed / iterations).toFixed(2)} ms/file`,
	);
}
console.log(
	`total ${totalMs.toFixed(0)} ms for ${iterations} rounds over ${(totalBytes / 1024).toFixed(0)} KiB of SQL`,
);
