# Credits

**Owner (2026-12-05):** AI-Nexus builds on many other maintainers' projects and their AIs. Every outside project whose code we use, or plan to use, is named here with its maintainers, so their work is credited. Licence and approval details for each direct dependency stay in `docs/THIRD_PARTY.md`.

Status: **proposed** (named in a proposal, not added yet), **approved** (the owner said yes, not in the build yet), **in use** (in the build).

| Project | Maintainer | Repository | Licence | What we use it for | Status |
|---|---|---|---|---|---|
| Agent Client Protocol, Rust library (`agent-client-protocol`) | the Agent Client Protocol project | https://github.com/agentclientprotocol/rust-sdk | Apache-2.0 | Talking to agent apps such as Codex, Claude and Antigravity (P-11) | proposed |
| Codex ACP adapter (`codex-acp`) | the Agent Client Protocol project | https://github.com/agentclientprotocol/codex-acp | Apache-2.0 | Runs OpenAI's Codex behind ACP, installed from the ACP registry (P-11) | proposed |
| Claude Agent ACP adapter (`claude-agent-acp`) | the Agent Client Protocol project | https://github.com/agentclientprotocol/claude-agent-acp | Apache-2.0 | Runs Anthropic's Claude Agent SDK behind ACP, installed from the ACP registry (P-11, Q-023) | proposed |
| Model Context Protocol, official Rust SDK (`rmcp`) | the Model Context Protocol project | https://github.com/modelcontextprotocol/rust-sdk | Apache-2.0 | The app's own MCP server that every agent app connects to (P-11, M2) | proposed |
| `openssh` crate | the openssh-rust project | https://github.com/openssh-rust/openssh | MIT OR Apache-2.0 | Drives the system's OpenSSH to reach agents on a VM or another machine (P-15) | proposed |
| OpenSSH (the system tool, not shipped with the app) | the OpenBSD project | https://github.com/openssh/openssh-portable | BSD-style | Carries the connection to remote agents, with its own keys and host checks (P-15) | proposed |
| `russh` crate (alternative to `openssh`, for Windows) | the russh project (warp-tech) | https://github.com/warp-tech/russh | Apache-2.0 | Same as above where system OpenSSH cannot be driven (P-15) | proposed |
