# Contributing

## Setup

Requires Node >= 20 (see `.nvmrc`) and pnpm (via Corepack: `corepack enable`).

```bash
pnpm install
git config core.hooksPath .githooks   # optional: pre-commit lint + typecheck
```

## Commands

| Command            | Description                                  |
| ------------------ | -------------------------------------------- |
| `pnpm test`        | Unit tests + per-dialect golden snapshots    |
| `pnpm run lint`    | Biome check over `src bin test scripts`      |
| `pnpm run typecheck` | `tsc --noEmit` (strict)                    |
| `pnpm run format`  | Biome format                                 |
| `pnpm run build`   | Format + build `dist/` and `dist-bin/`       |
| `pnpm run bench`   | Parse all test fixtures repeatedly, report timings |

## Golden snapshots

`test/<dialect>.sql` / `test/<dialect>.d.ts` pairs are locked by snapshot tests. After an intentional parser/renderer change, regenerate and review the diff carefully:

```bash
for f in test/*.sql; do d=$(basename "$f" .sql); npx tsx bin/index.ts "$f" -o "test/$d.d.ts" -d "$d" || exit 1; done
git diff test/
```

Never hand-edit goldens; always regenerate them from the generator.

## Architecture

- `src/core/parse.ts` — shared scanner-based SQL parser (tables, views, CTAS, ALTER, COMMENT ON, CREATE TYPE).
- `src/core/render.ts` — shared `.d.ts` renderer and option handling (`nullStyle`, `enumStyle`, …).
- `src/core/types.ts` — `GenerateOptions`, parsed model, `Sql2DtsError`.
- `src/<dialect>.ts` — thin per-dialect type mappers on top of the core.
- `src/index.ts` — named exports, `DIALECTS` registry, `generate()`, `VERSION`.
- `bin/index.ts` — CLI (static imports; no dynamic `require`).

## Releasing

Bump `version` in `package.json`, update `CHANGELOG.md`, then push a `vX.Y.Z` tag matching the version. The Release workflow re-runs all checks, installs the packed tarball as a smoke test, and publishes to npm with provenance via **Trusted Publishing** (OIDC — no long-lived token; the npm package's Trusted Publisher must be bound to this repo and the `release.yml` workflow). Manual runs of the workflow only do a `npm pack --dry-run`.
