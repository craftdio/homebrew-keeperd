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

Docker is not installed by this Formula. Install and start Docker Desktop or another compatible Docker runtime separately for schema replay. KeepERD 0.1.9 supports PostgreSQL, MySQL, MariaDB, SQLite, SQL Server, CockroachDB, Oracle, and ClickHouse. Even SQLite schema replay uses an isolated temporary container, separate from the local SQLite workspace. PostgreSQL remains the default; choose an engine in the Sync interface or pass `--database=ENGINE` to `keeperd init` or `keeperd sync`. See the [supported engines and runtime requirements](https://github.com/craftdio/keeperd/blob/main/tools/local-erd/README.md#supported-schema-inputs).

SQL Server replay requires an x86-64 Docker host and explicit acceptance of Microsoft's terms through `KEEPERD_ACCEPT_SQLSERVER_EULA=Y`. Oracle requires up to 3 GiB memory and its first startup can take several minutes. The formula does not download or start database images during installation.

## AI business maps

With a compatible authenticated Codex, Claude Code or Antigravity CLI, KeepERD 0.1.9 arranges schemas and newly added tables automatically by default. Generated SQL/DBML/empty diagrams can receive a full business map. Imported or manually arranged diagrams keep existing positions and colors; only genuinely new tables move. Business ownership/color and spatial topics are independent, so related tables can sit together while keeping different ownership colors. New responsibilities may create new groups.

Open **Domain layout** to choose a connection and its available model, review a complete ERD preview and refine that actual preview with follow-up requests before applying. User guidance is passed unchanged without a separate relevance gate, and the conversation lasts only while the dialog is open. Full names appear inside preview tables when space and zoom allow; execution details show actual public CLI progress. Opening the dialog pauses background arrangement.

Use your own OpenAI/Anthropic/Gemini API key or an installed, authenticated supported CLI. API keys alone are not automatically selected; an explicit saved repository API selection can be used. Disable **Arrange schemas and new tables automatically** to opt out, or set `KEEPERD_AI_CLI=0` to disable CLI discovery/execution. Schema/layout metadata can be sent automatically through a ready selected connection; row values, field defaults and note text are not sent. Original user requirements are not saved for later automatic Sync. No shared AI key is included. Installation or GUI login alone does not guarantee CLI inference access; provider charges, account limits and retention policies apply.

See the [0.1.9 release notes](https://github.com/craftdio/keeperd/releases/tag/v0.1.9) for input budgets, explicit save recovery and compatibility. Existing native migration replay and diagnostic behavior are unchanged from 0.1.8. Semantic classification and crossing reduction remain heuristic, not universal correctness guarantees.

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
