# pizote.extract

A local Docker app. Drop documents, extract the full text, and save complete text files in a mapped folder.

## Server

This client calls **Article brief** in [pilo.local.ai](https://github.com/PiloTracer/pilo.local.ai).

Extraction is `POST /v1/documents` on that server (`brief/server.py`). The local contract is `integration-server-aiepic-app.md`.

The server is reachable on the LAN or at `https://server.aiepic.app`. Copy `.env.example` to `.env.dev` or `.env.prd` and set `BRIEF_TOKEN` there. Those env files stay off git.

## Run

```bash
bin/start.sh dev
bin/start.sh prd start
```

`bin/start.sh dev` opens the menu. `bin/start.sh prd start` starts the production stack headless.

Text files land in `output/dev` or `output/prd`. Extracted files are gitignored.
