# Working on mcp-freesound

- Run commands from the repository root. `python mcp-freesound.py --version` checks the source launcher. The server requires Python 3.10+ and uses only the standard library at runtime.
- Keep stdout reserved for JSON-RPC when serving over stdio. Send logs and diagnostics to stderr.
- Keep test virtual environments and generated outputs under `test/`. See [test commands](test/README.md) for the suite, GUI and HTTP smoke tests, lint, and build. Use `-p no:cacheprovider` for pytest. If globally installed pytest plugins interfere, use a test virtual environment or set `PYTEST_DISABLE_PLUGIN_AUTOLOAD=1` for the test process.
- Use a fake Freesound client in offline tests. `python mcp-freesound.py check` makes a real API request using the existing local configuration. Keep API keys, bearer tokens, local configuration, and downloaded previews out of Git.
- Follow [CONTRIBUTING.md](CONTRIBUTING.md) for changes to user-facing behavior.

## Windows privileges

Run builds, tests, and filesystem operations with a standard Windows user token. Never use an elevated shell, `RunAs`, or an administrator process to create or modify workspace files, caches, temporary directories, or build outputs. If the session is elevated, switch to a non-elevated context or report the blocker. If access is denied, use a writable directory or disable the cache, preserving inherited ACLs. Codex sandbox authorization is separate from Windows elevation.
