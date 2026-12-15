# Security Policy

## Supported Versions

Only the latest published minor release receives security fixes.

## Reporting a Vulnerability

sql2dts has **no runtime dependencies** and never executes the SQL it parses; it is a pure text-to-text converter. The CLI only reads the input file you specify and writes the output file you specify.

Please report vulnerabilities privately via [GitHub Security Advisories](https://github.com/sunshmo/sql2dts/security/advisories/new) instead of opening a public issue. Include:

- Affected version and dialect(s)
- A minimal SQL input that reproduces the issue (crash, hang, incorrect output treated as a security boundary, etc.)
- Impact assessment if you have one

You should receive an acknowledgement within a few days. Fixes are released as patch versions with changelog entries.
