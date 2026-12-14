# AI Bridge

Local AI Bridge integration for this fork (branch `ai-bridge-web`). The
harness talks to a locally running AI Bridge server
(`http://127.0.0.1:8080/v1`), which routes each request into a provider web
chat (DeepSeek, ChatGPT, Gemini, Grok, Qwen, Claude, Kimi, Mistral) through
the bridge browser extension, so harness subagents run on web AI providers
in parallel.

## What loads on open

- The web profile carries the `local-bridge` provider (display name
  **Local AI Bridge**) built into
  `packages/bundle/web-app/cordis.patch.yml`, so plain `dsh web` opens with
  the bridge provider available in the model picker and the `ai-bridge`
  agent preset selected by default for new sessions.
- `bridge.overlay.yml` declares the same provider for explicit
  `--patch` launches on any profile, plus the workspace-write sandbox
  policy. `bridge-task-headers.mjs` attaches the harness session id (and
  `x-bridge-client: harness`) to bridge requests only.

## Quick start

1. Start the local bridge (bridge server, computer-use service, and the
   browser extension signed in to the provider tabs). Its dashboard is at
   `http://127.0.0.1:8080/`.
2. Build this harness: `pnpm install`, then `pnpm run build:artifacts`
   (Node `^24.22.3 || >=26.13.1`).
3. Start the harness web UI with the start switch:

   ```
   ai-bridge\start-harness.cmd local    (or: hybrid, or no argument to choose)
   ```

   Local mode loads `BRIDGE_API_KEY` silently (environment first, then a
   nearby `.env`) so no key is typed into the harness. Hybrid injects
   nothing and follows the previous manual credential setup. Extra
   arguments are forwarded to `dsh web`.
4. In the web UI, select provider **Local AI Bridge** and a `*-web` model
   (for example `deepseek-web`).

## Files

- `start-harness.cmd` — Local/Hybrid start switch (`dsh web` launcher).
- `bridge.overlay.yml` — provider + sandbox-policy overlay for `--patch`.
- `bridge-task-headers.mjs` — session-id header plugin for bridge calls.

Keep the provider config and the headers plugin in sync with their copies
in `packages/bundle/web-app/` (`cordis.patch.yml` and
`bridge-task-headers.mjs`).
