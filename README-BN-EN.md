# NEXUS AI — Always-On Public Hosting Bundle

This bundle contains the complete NEXUS AI web app (including the two-way Voice Chat UI) and a same-origin Cloudflare Worker backend.

## What is fixed

- The public site calls its own `/api` routes. It no longer depends on a stale hard-coded Worker URL or a URL stored in a visitor's browser.
- Hosted visitors never probe `127.0.0.1` for Ollama. The Worker routes requests server-side: **Ollama hosted endpoint → Cloudflare Workers AI → Gemini**.
- API keys are never embedded into `public/index.html`. Use Cloudflare Worker Secrets.
- Normal `wrangler deploy` does not run any secret-delete command. Keep the Worker Secret bindings; do not replace them with plaintext `vars` using the same names.
- Cloudflare model IDs have been updated to current published model IDs and each route tries alternative models/providers.

## Required platform

- Cloudflare account with Workers enabled.
- Node.js LTS and npm on the computer used to deploy.
- Workers AI enabled/available on the Cloudflare account for the default fallback path.
- For Ollama, an Ollama Cloud API key or an Ollama server reachable from the public internet over HTTPS.
- For Gemini fallback, a Google Cloud Gemini Platform project, a project-bound API key with the needed role, and `GEMINI_PROJECT_ID` configured below.

## 1. Deploy the site and backend

1. Extract this ZIP.
2. Open Command Prompt/PowerShell in this folder (`NEXUS-AI-AlwaysOn-Hosting`).
3. Run `npm install`.
4. Run `npx wrangler login` and sign in to your Cloudflare account.
5. Review `wrangler.jsonc`. Default Ollama settings point to Ollama Cloud (`https://ollama.com`, model `gemma4:31b`). If using your own server, replace `OLLAMA_BASE_URL` and `OLLAMA_MODEL` with your public HTTPS endpoint and installed model name. Do not put API keys in this file.
6. Run `npx wrangler deploy`.
7. Open the `https://<worker-name>.<account-subdomain>.workers.dev` URL printed by Wrangler. The UI and `/api` backend share that origin.

## 2. Add API keys one time (server-side)

Run these commands in the same project folder. Wrangler prompts for each secret value; enter it only in the prompt:

```powershell
npx wrangler secret put OLLAMA_API_KEY
```

Only when enabling Gemini fallback: set `GEMINI_PROJECT_ID` in `wrangler.jsonc`, then run:

```powershell
npx wrangler secret put GEMINI_API_KEY
```

- `OLLAMA_API_KEY` is required for the default `https://ollama.com` endpoint. If `OLLAMA_BASE_URL` points to your own secured Ollama server, the server may accept a Bearer token using the same secret; configure that server/reverse proxy accordingly.
- `GEMINI_API_KEY` is optional because Workers AI is the fallback. To enable Gemini Hydrogen, set `GEMINI_PROJECT_ID` in `wrangler.jsonc` to your Google Cloud project ID, then set `GEMINI_API_KEY` as a secret. Use a standard project-bound Gemini Platform API key with the required Agent Platform role; a legacy AI Studio key may not authorize this endpoint.
- After adding a secret, Wrangler deploys a new Worker version. For subsequent code-only deployments, run `npx wrangler deploy`; do **not** run `wrangler secret delete`, do not put a blank `GEMINI_API_KEY`/`OLLAMA_API_KEY` under `vars`, and do not upload a secrets file that omits values you intend to replace.

Cloudflare keeps secret values encrypted and hides their values after you set them. Its documentation says secrets omitted from a secrets-file deployment are preserved from the previous version. This bundle's normal deploy command does not delete or reset secrets.

## 3. Ollama setup

### Option A — Ollama Cloud

The included defaults use `OLLAMA_BASE_URL=https://ollama.com`, `OLLAMA_MODEL=gemma4:31b`, and native `/api/chat`. Set `OLLAMA_API_KEY` as a Cloudflare Secret.

### Option B — Your own hosted Ollama

Run Ollama on an always-on VPS/dedicated server with an installed model and HTTPS endpoint (for example, `https://ollama.example.com`). Set `OLLAMA_BASE_URL` and `OLLAMA_MODEL` in `wrangler.jsonc`, then deploy. If your endpoint requires bearer authentication, set `OLLAMA_API_KEY` as a secret and configure the reverse proxy to validate it.

**Important:** `http://127.0.0.1:11434` or `http://localhost:11434` points to the device that opens the website. It cannot make your home PC's Ollama available to every public visitor. For public use, the Ollama service must run on a reachable server or use Ollama Cloud. If your PC is off, a PC-hosted Ollama will also be unavailable.

For an OpenAI-compatible Ollama endpoint, set `OLLAMA_API_FORMAT` to `openai` and provide `OLLAMA_BASE_URL` as the server base URL. The app supports the native `/api/chat` format by default.

## 4. Check status

After deployment, open:

- `/api/health` — shows which server providers are configured. It never returns secret values.
- `/api/models` — lists NEXUS model routes.

In the NEXUS AI dashboard, provider status now reflects the server-side Ollama/Workers AI/Gemini configuration, not each visitor's localhost Ollama.

## 5. Uptime, costs, and public access

No hosting provider, API, internet connection, or model service can guarantee 100% uptime. This bundle uses fallbacks, but if every configured provider is down, out of quota, inaccessible, or rejects the configured model, chat will show an error rather than pretend it is online.

Public users share your configured provider account and can create usage charges. The included per-isolate rate guard is best-effort, not a complete global quota. Before sharing publicly, configure Cloudflare rate limiting/AI Gateway spending limits and review provider billing/usage controls.

## 6. Voice assistant

The existing two-way Voice Chat is preserved. It needs HTTPS (provided by the deployed `workers.dev` URL), browser microphone permission, and a browser that supports SpeechRecognition and speechSynthesis (recent Chrome/Edge are the intended targets). Voice input uses the browser's speech recognition service; voice output uses the browser's speech synthesis.

## Notes

- Chat supports text/code in this hosted build. Image understanding in a chat message remains disabled; Image Studio uses the Workers AI image endpoint.
- Gemini model access and billing depend on the Google Cloud project, API enablement, key role, and location. This bundle calls the Gemini Platform Interactions API at `https://aiplatform.googleapis.com/v1/projects/{PROJECT}/locations/global/interactions` with `x-goog-api-key`; configure `GEMINI_PROJECT_ID`, `GEMINI_LOCATION`, `GEMINI_MODEL`, then store `GEMINI_API_KEY` as a Worker Secret. Google documents API-key auth for this endpoint and recommends application-default credentials for production; this optional API-key route is provided for simpler setup.
- Settings in the UI are not a place to enter public server credentials. Provider URLs/models live in `wrangler.jsonc`; private keys live in Cloudflare Secrets.
