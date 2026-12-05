# Credits

AI-Nexus is built on other people's work. **Owner (D-019):** the project uses many other maintainers' projects and their AIs, and every one whose code we use is written down here. This file says thank you and tells readers where each part comes from; the licence details for each dependency are in `docs/THIRD_PARTY.md`.

**How to keep it (AGENTS.md 7.13).** The pull request that starts using another project's code (a library, a protocol SDK, adapted code) adds its row here in the same pull request. Keep one row per project; when we stop using one, move its row to "Used before". A project is credited from the moment it is proposed. **Status** is `proposed` (waits for the owner), `approved` (the owner said yes, not yet in the build) or `in use`.

## Projects whose code we use

| Project | Maintainer | Repository | Licence | What we use it for | Status |
|---|---|---|---|---|---|
| genai | Jeremy Chone | [github.com/jeremychone/rust-genai](https://github.com/jeremychone/rust-genai) | MIT OR Apache-2.0 | One library for talking to AI models: local runners (LM Studio, Ollama, llama.cpp, vLLM) and cloud model APIs (OpenAI, Anthropic, Gemini and more), including token counts (P-12) | approved (owner, 2026-12-05, Q-025) |

## AIs we work with

The AIs AI-Nexus connects to (D-006), each made and maintained by its vendor or community. The app talks to them; it contains none of their code.

| AI | Made by | How AI-Nexus reaches it |
|---|---|---|
| Claude | Anthropic | agent app or API (Q-015, Q-028) |
| Codex | OpenAI | agent app or API (Q-015, Q-028) |
| Gemini | Google | agent app or API (Q-015, Q-028) |
| Qwen | Alibaba Cloud (Qwen team) | agent app or API (Q-015, Q-028) |
| Local LLMs | their model makers, run through a local runner such as LM Studio, Ollama or llama.cpp | the runner's local server (D-019, P-12) |

The AIs that write this repository's code are named in every commit (`Agent:` trailer, D-007).

## Used before

None yet.
