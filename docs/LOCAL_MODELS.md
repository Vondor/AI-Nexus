# Local models and the model library

**Owner (D-019):** AI-Nexus supports local LLMs, and because it does, it needs a library.

**[reading]** "Library" here means a **model library inside the app**: a screen where the user sees which local models are on the machine, finds new ones, downloads, removes and picks them for a project or role, the way LM Studio's model catalog works. It does not mean a code library. The owner has not confirmed this reading (Q-025).

**[proposal, P-12]** Everything below is a proposal by Claude Code (2026-12-05). Nothing is decided beyond D-019, and no code builds on it before Q-014 and the questions below are answered.

## 1. The short version

- The app does not run models itself. It talks to a **local runner** the user already has, or installs with the app's help: LM Studio, Ollama or a llama.cpp server. (Owner, I-13: don't build what already exists.)
- **Chatting** with a local model goes through the one interface all of these runners share: the OpenAI-style local server (`/v1/chat/completions`, `/v1/models`). One adapter covers every runner (P-3).
- **The library** goes through each runner's own model management. The app shows one list and one set of buttons; underneath it calls LM Studio's, Ollama's or llama.cpp's own way of listing, downloading, loading and removing models. The runner keeps the model files; the app never copies or moves them (Q-027).
- **Which runner first** is the owner's choice (Q-026). The recommendation is LM Studio first, Ollama second.

## 2. What the runners offer today

Checked against the runners' public documentation on 2026-12-05. Re-check before building, because these APIs change quickly.

| Runner | Licence | Chat (OpenAI-style) | List models | Download | Load and unload | Where files live |
|---|---|---|---|---|---|---|
| LM Studio | App: proprietary (free to use); its `lms` CLI and SDKs (`lmstudio-js`, `lmstudio-python`) are open source. To be checked in `docs/THIRD_PARTY.md` before use | `GET /v1/models`, `POST /v1/chat/completions`, `/v1/embeddings` on port 1234 | REST `GET /api/v1/models`; CLI `lms ls` | REST `POST /api/v1/models/download` with a catalog name or a Hugging Face link and an optional quantization; returns a job with status `downloading`, `paused`, `completed`, `failed` or `already_downloaded`; a separate call reads download status. CLI `lms get` | REST load and unload calls; can run headless as a service | `~/.lmstudio/models/<publisher>/<model>/`, changeable in the app |
| Ollama | MIT | `/v1/...` OpenAI compatibility | `GET /api/tags`; running models `GET /api/ps` | `POST /api/pull`, progress streamed as lines with `completed` and `total` bytes; also takes Hugging Face GGUF repositories | Loads on first use; `DELETE /api/delete` removes a model | Its own blob store (`OLLAMA_MODELS`); files are not plain GGUF names |
| llama.cpp server | MIT | `/v1/chat/completions`, `/v1/models` | `GET /v1/models`; router mode lists a models folder or preset file | No download call over HTTP; the `-hf <user>/<model>[:quant]` flag downloads from Hugging Face into its cache (`LLAMA_CACHE`) when the server starts | Router mode (`--models-dir`, `--models-preset`, `--models-max`) loads the model a request names and unloads others | A plain GGUF folder the user picks, or its cache |

Sources: [LM Studio download API](https://lmstudio.ai/docs/developer/rest/download), [LM Studio OpenAI compatibility](https://lmstudio.ai/docs/api/openai-api), [LM Studio headless](https://lmstudio.ai/docs/advanced/headless), [Ollama pull](https://docs.ollama.com/api/pull), [Ollama OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility.md), [llama.cpp models](https://github.com/ggml-org/llama.cpp/blob/master/docs/models.md), [GGUF with llama.cpp on Hugging Face](https://huggingface.co/docs/hub/gguf-llamacpp).

What this means:
- LM Studio and Ollama both have a real download API with progress, so the library can work fully through them.
- llama.cpp has no download API, so with llama.cpp the library can list and pick models, and a download means restarting the server with a new `-hf` model or putting a file into its folder. It is the open, plain-files option, but the weakest for a library.

## 3. What the user sees (proposal)

A **Models** screen, one step away from the project (basics first, advanced one step away):

1. **On this computer:** every local model from every runner the app found, one row each: name, size, which runner holds it, whether it is loaded now, and whether it fits this machine's memory (a plain "fits", "tight", "too big").
2. **Find more:** search the runner's catalog (LM Studio's catalog, Ollama's library) and, as an advanced option, Hugging Face GGUF models. Searching and downloading are network access, so they only happen when the user clicks, and the whole feature is off until the owner approves it (hard rule 3).
3. **Download:** shows size before it starts, progress while it runs, and can be paused or cancelled where the runner allows it. Nothing downloads in the background on its own.
4. **Remove:** says plainly that the file is deleted from the runner's folder and how big it is; asks once. (Conservative with the user's data: a model is the user's file.)
5. **Use in a project:** the user picks a model for a project or role, like any other agent (D-011, D-013). The model then appears in the agent registry (P-7) as a local agent, with its runner, its size and whether it is loaded.
6. **No runner found:** the screen says so and offers the next step: "Install LM Studio" or "Install Ollama" opens the runner's own download page; the app does not install it silently.

Token usage (D-012): every OpenAI-style answer carries a `usage` block with prompt and completion tokens, so local models show tokens like any other agent; their money cost is shown as zero, and time per answer is shown instead.

## 4. How it fits the rest

- **Agent adapters (P-2, P-3):** one local-runner adapter for chat, plus one small library driver per runner (LM Studio, Ollama, llama.cpp) for list, download, load and remove. A new runner needs only a new driver.
- **Agent registry (P-7):** each downloaded model a project uses is an agent profile; a coordinator can see it with `list_agents` and hand it work with `ask_agent`.
- **MCP rules (D-016):** LM Studio can itself use MCP servers. AI-Nexus does not pass its MCP servers to a runner; the app's own MCP rules apply to the local model like to every other agent.
- **App user (D-017, PR 25):** if the app runs as its own OS user, that user must reach the runner. Talking to the runner over its local port works whoever started it. If the app starts the runner itself, the runner's models folder must be readable by the app user, and models downloaded by the person's own LM Studio should not be downloaded twice (Q-029).
- **Network:** the runner's local port is on the user's own machine. Searching a catalog and downloading a model reach the internet; each is a new outside connection and therefore a human gate (3.2) when first added.

## 5. Open questions

Q-025 to Q-029 in `docs/DECISIONS.md`.
