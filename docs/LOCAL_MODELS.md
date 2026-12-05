# Local models and the library for talking to models

**Owner (D-019):** AI-Nexus supports local LLMs. For that, and for the cloud models (Gemini, Claude, ChatGPT) too, it uses an existing library that other people maintain, instead of programming its own connection or its own MCP code. The library understands what the app needs; its upkeep is someone else's job (owner, I-13).

**Owner (Q-025):** the library for talking to models is `genai`. It is credited in `CREDITS.md` and recorded in `docs/THIRD_PARTY.md`.

**[proposal, P-12]** The rest below is a proposal by Claude Code (2026-12-05). No code builds on it before Q-014 is answered.

## 1. The short version

There are three kinds of connection. Each gets one existing library, and AI-Nexus writes only the thin glue around it.

| Connection | What it is for | Proposed library | Where it is worked out |
|---|---|---|---|
| **Model APIs** | Chat with a model directly: a local runner (LM Studio, Ollama, llama.cpp, vLLM) or a cloud model by API key (OpenAI, Anthropic, Gemini, and more) | **`genai`** (Rust) | this file, P-12, Q-025 |
| **Agent apps** | Drive an agent app the user signed in with their plan (Codex, Claude Code, Gemini CLI and others) | Agent Client Protocol, official Rust crate `agent-client-protocol` | the Codex/Claude desktop/Antigravity work (PR #27) |
| **MCP** | The app's own MCP server for registry, discussions and shared memory (P-5, P-7, D-016), and using other MCP servers | Official MCP Rust SDK `rmcp` | PR #27 |

The model library is the subject of this file.

## 2. Candidates for the model library

Checked on crates.io and docs.rs on 2026-12-05. Re-check versions before adding, and pin the version (AGENTS.md 7.9).

| Library | Version, date | Licence | Maintained by | What it covers | Fit |
|---|---|---|---|---|---|
| **`genai`, chosen by the owner** ([repo](https://github.com/jeremychone/rust-genai), [docs](https://docs.rs/crate/genai)) | 0.7.7, 2026-12-03 | MIT OR Apache-2.0 | one main maintainer, active, frequent releases | One chat API across about 35 providers: OpenAI, Anthropic, Gemini, Ollama (native API), Groq, xAI, DeepSeek, Mistral, Bedrock and more; any OpenAI-compatible endpoint through a custom endpoint, which covers LM Studio, llama.cpp server and vLLM; streaming; tool calls; **token counts normalised across providers** (prompt, completion, total) | **Chosen (Q-025).** It does only what the app needs (talk to models) and leaves agents, coordinators and memory to AI-Nexus. Normalised token counts serve D-012 directly. Risk: one main maintainer, pre-1.0, so expect breaking changes between minor versions |
| `rig-core` ([repo](https://github.com/0xPlaygrounds/rig), [docs](https://docs.rs/crate/rig-core)) | 0.47.2, 2026-12-02 | MIT | a company team (0xPlaygrounds), active, larger community | Providers including OpenAI, Anthropic, Gemini, Ollama; plus its own agent framework, retrieval, vector stores | Alternative. More people behind it, but it brings its own idea of what an agent is, which overlaps with AI-Nexus's coordinator, registry and memory. Also pre-1.0 |
| `async-openai` ([repo](https://github.com/64bit/async-openai)) | 0.43.0, 2026-11-01 | MIT | community, active | The OpenAI API only; works with every OpenAI-compatible local runner | Too narrow: Claude and Gemini would need code of our own, which D-019 rules out |

Licences: MIT and Apache-2.0 are both compatible with GPL-3.0 (Apache-2.0 with version 3, not version 2), so none of these blocks D-001.

**Keeping the risk small.** AI-Nexus talks to the library through one small internal interface (send a chat, stream the answer, list models, read token counts). If the library stops being maintained, only that glue is replaced, not the agents or the GUI. This is the only code of our own in this part.

## 3. Local models

- The app does not run models itself. The user runs a **local runner**: LM Studio, Ollama, a llama.cpp server or vLLM. All of them offer the same OpenAI-style local server, so through `genai` they all work the same way, and Ollama also through its own API.
- **LM Studio** is the runner the app looks for first, as the owner asked about it (Q-026). Its app is free to use but not open source; its `lms` command-line tool and SDKs are open source. Ollama (MIT) and llama.cpp (MIT) are the open alternatives.
- **Downloading and managing models** stays in the runner's own app (LM Studio's model catalog, `ollama pull`). AI-Nexus lists the models the runner has and lets the user pick one for a project or role (D-011, D-013); it does not build its own catalog or download manager (Q-027).
- **No runner found:** the app says so and offers to open LM Studio's or Ollama's download page; it never installs one silently.
- **Token usage (D-012):** the library reports tokens for local models like for any other; their money cost is zero, and time per answer is shown instead. One known gap: Ollama's native API reports no token counts while streaming, so the app reads the counts at the end of the answer.

What the runners offer, for reference (checked 2026-12-05): LM Studio serves `/v1/models` and `/v1/chat/completions` on port 1234 and has its own REST API for listing, downloading, loading and unloading models ([OpenAI compatibility](https://lmstudio.ai/docs/api/openai-api), [download API](https://lmstudio.ai/docs/developer/rest/download)); Ollama serves `/v1/...` and its own `/api/tags`, `/api/pull` ([pull](https://docs.ollama.com/api/pull)); llama.cpp's server serves `/v1/...` and downloads from Hugging Face with `-hf` ([models](https://github.com/ggml-org/llama.cpp/blob/master/docs/models.md)).

## 4. How it fits the rest

- **Agent adapters (P-2, P-3):** P-3 stays (any OpenAI-compatible local endpoint); P-12 says which library does the talking. One "model API" adapter built on the library covers every local runner and every cloud API; agent apps go through ACP (PR #27).
- **Agent registry (P-7):** each model the user picks becomes an agent profile, with where it runs (local runner or cloud) and how it is reached.
- **Sign-in (Q-015):** cloud models by API key go through this library, with the key in the OS secret store (P-9); cloud models through the user's plan go through the agent apps and ACP. Each new provider is still a human gate when it is first switched on.
- **App user (D-017, PR #25):** the app reaches a runner over its local port, which works whoever started the runner (Q-029).
- **Network (hard rule 3):** a local runner's port is on the user's machine. Cloud APIs are outside connections and are added one by one as human gates.

## 5. Open questions

Q-025 to Q-029 in `docs/DECISIONS.md`.
