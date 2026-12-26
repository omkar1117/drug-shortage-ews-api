# Drug-Shortage Early Warning System

This system collects public FDA and related drug data and ranks drug families by their risk of a future shortage.
A web UI shows the ranked watchlist, the evidence behind it, and a chat backed by a local Ollama model.
Everything runs on one machine: a gateway and six services over a shared Postgres, plus two sibling services for
FDA warning letters (WarnSync) and recalls (RecallSync).

This parent repo ties the parts together. Each of the four folders below is its own git repo.

## Parts

| Part | Purpose | Local ports |
|---|---|---|
| `drug-shortage-ews-api/` | Backend: data loading, Airflow jobs, models, API gateway and services | gateway 8000, services 8101-8106, Postgres 5432, Airflow 8080, MLflow 5001 |
| `drug-shortage-ews-ui/` | Web UI (React, Vite) | 5173 |
| `warnsync-service/` | Collects FDA warning letters; REST and MCP | 8090 (Postgres 5433, Redis 6380) |
| `recallsync-service/` | Collects FDA drug recalls; REST and MCP | REST 8093, MCP 8094 (Postgres 5434) |
| `stack-mode.sh` | Stops or starts the background containers to save memory: `lite`, `full`, `status` | |
| `.mcp.json` | Registers the local MCP servers for Claude Code | |
| `STATUS.md` | Build status and history | |

Ollama runs on the host at port 11434. The ports above are bound to `127.0.0.1`.

## How the API uses WarnSync

- **REST:** the `warning_letters` connector in `drug-shortage-ews-api` reads letters from WarnSync at `WARNSYNC_BASE_URL`
  (port 8090, paths under `/api/v1`). It signs in with `WARNSYNC_EMAIL` and `WARNSYNC_PASSWORD`, or uses `WARNSYNC_API_TOKEN`.
- **MCP:** clients such as Claude Code connect to `http://127.0.0.1:8090/mcp/`. The connector does not use MCP.

## Setup

You need Docker with Compose, [uv](https://docs.astral.sh/uv/), Ollama, Node 20 and pnpm. All four folders must be present
(see [Nested repos](#nested-repos)).

1. Create the env files from their templates and fill them in. Never commit them.

   | Copy | To | Must be set |
   |---|---|---|
   | `drug-shortage-ews-api/.env.example` | `drug-shortage-ews-api/.env` | `EWS_DB_PASSWORD`, `EWS_DATABASE_URL` (same password), `EWS_RO_PASSWORD`, `EWS_INGEST_PASSWORD` |
   | `warnsync-service/deploy/.env.example` | `warnsync-service/deploy/.env` | every variable in the template |
   | `recallsync-service/.env.example` | `recallsync-service/.env` | `POSTGRES_PASSWORD`, `RECALLSYNC_DATABASE_URL` (same password) |

   Leave `AIRFLOW_PASSWORD` empty; `make up` generates it.

2. With Ollama running, install the dependencies and start everything:

   ```bash
   ollama pull qwen2.5:7b-instruct
   ollama pull nomic-embed-text
   (cd drug-shortage-ews-ui && pnpm install)
   cd drug-shortage-ews-api
   uv sync
   make up-all     # WarnSync, RecallSync, the API stack and the UI, then a health check
   make migrate    # create or update the database tables
   ```

3. Open <http://127.0.0.1:5173>. A new database is empty until data is loaded; see the runbook.

4. To load warning letters, create a WarnSync viewer user and put its login in the API `.env`
   (see [WarnSync local setup](warnsync-service/LOCAL.md)).

`make up-all` does not create WarnSync's daily scheduler (`beat`), which needs the Compose profile `full`. The start command
in the same WarnSync guide includes it.

## Everyday commands

Run these in `drug-shortage-ews-api/`:

| Command | What it does |
|---|---|
| `make up-all` / `make down-all` | Start / stop everything except Ollama (data is kept) |
| `make health` | Check every part |
| `make lite` / `make full` | Stop / restart Airflow, MLflow and the WarnSync and RecallSync background containers |
| `make up` / `make down` | Start / stop the API stack only |
| `make up-ui` / `make down-ui` | Start / stop the UI only |
| `make test` / `make lint` | Unit tests / code checks |

## Nested repos

The parent stores only a pointer to one commit in each nested repo. To record a change:

1. Commit inside the nested repo.
2. If it has a remote, push that commit **before** you push the parent. Otherwise other clones cannot fetch it.
3. In the parent, run `git add <folder>` (for example `git add warnsync-service`) and commit.

`git add <folder>` does not pick up uncommitted work inside that folder.

Only `warnsync-service` has an entry in `.gitmodules` (branch `drug-shortage-ews`). In a fresh clone, fetch it with:

```bash
git submodule update --init warnsync-service
```

This works only if the recorded commit has been pushed to the WarnSync repo. The other three folders are pointers without a
URL, so a fresh clone leaves them empty and you need to get them separately.

## More documentation

These links work in a local checkout where the nested folders are present.

- API: [README](drug-shortage-ews-api/README.md), [architecture](drug-shortage-ews-api/docs/ARCHITECTURE.md),
  [operations runbook](drug-shortage-ews-api/docs/ops/RUNBOOK.md), [connectors](drug-shortage-ews-api/docs/CONNECTORS.md),
  [decisions](drug-shortage-ews-api/docs/DECISIONS.md)
- UI: [README](drug-shortage-ews-ui/README.md)
- WarnSync: [README](warnsync-service/README.md), [local setup](warnsync-service/LOCAL.md),
  [operations](warnsync-service/docs/OPERATIONS.md)
- RecallSync: [local setup](recallsync-service/LOCAL.md)
- [Build status](STATUS.md)
