# Homebrew Tap for KeepERD

KeepERD is an independent, unofficial fork based on [ChartDB](https://github.com/chartdb/chartdb). It is not affiliated with or endorsed by ChartDB.

This tap installs the prebuilt, immutable KeepERD runtime asset published by the [official KeepERD GitHub Release](https://github.com/craftdio/keeperd). Homebrew does not rebuild the frontend during installation. The formula installs the exact official Node.js 26.12.1 runtime privately with SHA-256-pinned resources for macOS/Linux on ARM64/x64. It does not replace or depend on the user's system Node. SQLite storage requires this exact runtime.

## Install

```sh
brew tap craftdio/keeperd
brew install keeperd
```

## Use

```sh
keeperd init
keeperd start
```

Docker is not installed by this Formula. Install and start Docker Desktop or another compatible Docker runtime separately for schema replay. KeepERD 0.1.8 supports PostgreSQL, MySQL, MariaDB, SQLite, SQL Server, CockroachDB, Oracle, and ClickHouse. Even SQLite schema replay uses an isolated temporary container, separate from the local SQLite workspace. PostgreSQL remains the default; choose an engine in the Sync interface or pass `--database=ENGINE` to `keeperd init` or `keeperd sync`. See the [supported engines and runtime requirements](https://github.com/craftdio/keeperd/blob/main/tools/local-erd/README.md#supported-schema-inputs).

SQL Server replay requires an x86-64 Docker host and explicit acceptance of Microsoft's terms through `KEEPERD_ACCEPT_SQLSERVER_EULA=Y`. Oracle requires up to 3 GiB memory and its first startup can take several minutes. The formula does not download or start database images during installation.

## AI business maps

Open Domain layout to choose a connection and an available model, generate a complete ERD preview, refine it and apply explicitly. Use your own OpenAI/Anthropic/Gemini API key or an installed, authenticated supported Codex/Claude Code/Antigravity CLI. No shared AI key is included. GUI login or installation alone does not guarantee CLI account access; the app displays unavailable connections and guidance. Provider charges and account limits belong to your selected connection. Row data is not sent.

KeepERD 0.1.8 also improves native Atlas/Flyway/Alembic replay, explicit database-detection feedback and JSON layout import. See the [0.1.8 release notes](https://github.com/craftdio/keeperd/releases/tag/v0.1.8) for compatibility and validation limits.

New unexpected errors are reported automatically through a packaged public Sentry ingestion DSN, independently of requested AI operations, with no in-app reporting toggle. Reports exclude schema/SQL, repository identifiers, user paths and credentials. Sentry receives the connection IP and may derive location; configured scrubbing removes stored IP/identity fields. Operators can disable external reporting for a process with `KEEPERD_SENTRY_DSN=''`. See the [diagnostic contract](https://github.com/craftdio/keeperd/blob/v0.1.8/tools/local-erd/DIAGNOSTICS.md). No management token is distributed.

## Upgrade

```sh
keeperd stop
brew update
brew upgrade craftdio/keeperd/keeperd
keeperd --version
keeperd start
```

On macOS the formula uses system/Command Line Tools Git rather than upgrading shared Homebrew Git as a direct dependency. Linux retains the Git formula dependency; both platforms retain GitHub CLI. This does not change global Git settings or remove a separately installed Git, and unrelated applications may still request credential permissions.

Homebrew Git installed only as an older dependency may become eligible for later automatic removal. To preserve it during this upgrade, use `HOMEBREW_NO_AUTOREMOVE=1 brew upgrade craftdio/keeperd/keeperd`; manage your preferred Git installation separately. See [Homebrew's environment options](https://docs.brew.sh/Manpage#environment).

Keep the original browser address/port for the first upgraded visit so existing IndexedDB data can migrate automatically. Each original browser/profile must visit once; originals are preserved. The latest complete ERD is selected by its saved timestamp. See the [migration and recovery guide](https://github.com/craftdio/keeperd/blob/main/tools/local-erd/SQLITE.md).

## Maintainers

After publishing a KeepERD GitHub Release, run **Actions → Update KeepERD Formula → Run workflow** with `main` selected. Other branches are rejected. Enter the version without `v` (for example, `0.1.3`). The workflow checks the maintainer's GitHub identity, verifies the release archive against its published checksum, then installs and tests the updated Formula on macOS ARM64 and Intel. Pull requests run the same read-only validation for the maintainer; only manual runs publish a version branch. Validation and branch creation use the same `main` commit from the start of the run. Only after those checks pass does it commit the Formula to a `formula/keeperd-vX.Y.Z` branch. Review the branch and open a pull request manually before merging it into `main`.

Only `EunjinWoo` is authorized to start or re-run this workflow. In addition to the workflow's actor check, keep the repository Actions execution policy scoped to `.github/workflows/update-formula.yml` with `EunjinWoo` as its sole allowed actor. The repository's default `GITHUB_TOKEN` permissions remain read-only; only the final branch-update job requests write access. GitHub Actions does not need permission to create or approve pull requests.

To update the Formula locally instead:

```sh
./scripts/update-formula.sh X.Y.Z
ruby -c Formula/keeperd.rb
```

The updater also reads the exact Node engine from the verified release archive and rejects a formula whose four runtime resources use another version. A Node upgrade requires explicitly updating all resource URLs/checksums and rerunning the installation and SQLite persistence tests.

The current installation matrix verifies macOS ARM64 and Intel. Linux dependencies are resolved with `--os=linux` on those runners; actual Linux installation is outside this matrix.
