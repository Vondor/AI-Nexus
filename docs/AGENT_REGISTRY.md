# Agent registry, choosing an agent, and credentials

**[proposal]** Made by Claude Code on 2026-11-30, after the owner asked three things: how does the main AI know which models are available, how does it know which one is right for a task, and where are tokens and credentials kept. Nothing here is decided; it waits for the owner (P-7 to P-9 in `docs/DECISIONS.md`, Q-014).

## 1. How the coordinator knows which agents are available (P-7)

The app keeps an **agent registry**: one entry per agent the user has connected. The coordinator does not guess; it asks the registry.

**How entries get there**
1. **Found on the machine.** On start and when the user presses "Look for agents", each adapter checks for its agent: is the agent's command-line tool installed, is there a sign-in for it, does a local LLM endpoint answer. For a local LLM, the adapter asks the endpoint which models it has loaded (OpenAI-compatible servers list them).
2. **Added by the user** in the GUI: pick an agent kind, sign in or paste a key, done.
3. **Described by the agent itself.** Each agent's answers to `docs/AGENT_QUESTIONNAIRE.md` become the starting profile: how to reach it, what it is good and weak at, its limits.

**What an entry holds (the agent's profile)**

| Field | Example | Comes from |
|---|---|---|
| Name and kind | "Example Coder", command-line agent | user or detection |
| Model(s) | the models this agent can use right now | detection |
| Where it runs | cloud, or this PC | detection |
| How to reach it | MCP, ACP, A2A, CLI, HTTP API | questionnaire part B |
| Good at, weak at | "writes tests well", "loses track in long files" | questionnaire C6, then track record |
| Limits | requests per hour, context size, quota left | questionnaire A4, then live from the adapter |
| Status now | reachable / signed out / quota reached / offline, with the reason | live, using the part D report |
| Allowed in this project | yes / no, and what it may do | project permissions |

**How the coordinator reads it.** The app offers every agent two tools through MCP: `list_agents` (the registry, filtered to the current project) and `ask_agent` (hand a task to one agent and get its answer). So any coordinator, from any vendor, sees the same list and talks to the others directly.

## 2. How the coordinator picks the right agent (P-8)

In this order:

1. **Permissions first.** Only agents allowed in this project, and only for what they are allowed to do. If a task touches data the project marks as local-only, only agents running on this PC qualify.
2. **Reachable now.** Agents that are signed out, offline or out of quota are skipped, and the coordinator says so in the discussion with the reason.
3. **The project's role table.** Each project has a small table, editable in the GUI: task kind, preferred agent, fallback. The default table follows the owner's example from the interview (I-1): one agent reviews, one writes code, one prepares issues, one runs tests with the local model and reads the outcome. The user changes it whenever they like.
4. **Track record and token usage** (D-012). The app counts, per agent and task kind, how often the work was accepted, how often it came back with a problem report, and how many tokens it took. When two agents fit, the one with the better result per token for that kind of task wins, and the user sees the numbers. This lives in shared memory, so every coordinator sees the same numbers.
5. **Never check your own work.** The agent that reviews a result is never the one that wrote it (owner, I-2 and I-10; Q-005).
6. **Say why.** The coordinator posts which agent it chose and the reason in one line, so the user can see it and override it.

## 3. Where tokens and credentials are kept (P-9)

**In the operating system's own secret store, never in a file, never in git, never in a prompt.**

| Platform (D-008 order) | Store |
|---|---|
| KDE Plasma | KWallet, through the freedesktop Secret Service interface |
| GNOME | GNOME Keyring, through the same Secret Service interface |
| Windows | Windows Credential Manager |
| macOS | Keychain |

- The Rust core uses one maintained library that talks to all four (candidate: the `keyring` crate; to be checked for licence and upkeep before it is added, a human gate).
- Only the adapter for that agent reads its secret, at the moment it connects. Agents never see each other's keys, and the coordinator never sees any.
- When an agent signs in through its own tool (the user's subscription), the app leaves that sign-in where the tool keeps it and only checks that it works (Q-015, answered by D-018; see section 5).
- Logs and problem reports redact anything that looks like a secret (`docs/THREAT_MODEL.md`).
- Removing an agent in the GUI also removes its secret from the store.

## 4. What code the app is written in

Already proposed in P-1 (`docs/DECISIONS.md`): **Rust** for the core (registry, routing, permissions, adapters, git, credentials) and **QML with KDE Kirigami on Qt 6** for the GUI, joined through CXX-Qt. Waiting for the owner (Q-014).

## 5. Agents used through their own app and subscription (P-11)

**Owner (D-018):** the app does not work only with API keys and tokens. It also supports AI apps that the user signs in to with their own plan: Codex (OpenAI), the Claude desktop app (Anthropic) and Google Antigravity.

**[proposal]** Made by Claude Code on 2026-12-05. Facts checked on the vendors' own pages on that date (sources below); they change often, so the adapter for each app re-checks them when it is built (M3).

### The rule all three share

All three vendors forbid a third-party app from using, storing or passing on the sign-in tokens of the user's plan. So the app **never reads, copies or stores a plan sign-in**. It starts the vendor's own, unmodified tool, which uses the sign-in it keeps for itself, and reads that tool's output. The OS secret store (P-9) holds API keys only. The user signs in through the vendor's own sign-in window, never through a form of ours.

### We use libraries, not integrations of our own

**Owner (2026-12-05):** we do not program our own MCP layer or our own integration for Gemini, Claude or ChatGPT; we use maintained libraries that other people look after.

**[proposal]** So the app has no per-vendor adapter code. Three libraries cover the three ways an AI joins (each is a new dependency and a human gate):

| How the AI joins | Library (checked 2026-12-05) | Who maintains it |
|---|---|---|
| An agent app signed in with the user's plan (this section) | **Agent Client Protocol (ACP)**, official Rust library `agent-client-protocol` 5.6.1, Apache-2.0, plus the public ACP agent registry, which lists ready adapters and how to install them | the ACP project (agentclientprotocol on GitHub); each adapter by its publisher |
| Any agent app that wants to use AI-Nexus (the app's own MCP server, M2) | official MCP Rust SDK `rmcp` 3.12.1, Apache-2.0 | the Model Context Protocol project |
| A model reached with an API key, or a local model | one multi-provider library, proposed in P-12 (`docs/LOCAL_MODELS.md`, PR 26) | its own maintainers |

An agent with no ACP support is shown as "not supported yet" with that reason; we do not write an adapter for it.

Any of these agents can also run on a virtual machine or another computer; the app then reaches it over SSH (D-024, P-15, `docs/REMOTE_AGENTS.md`).

### How each one is reached

| App | Signed in with | How a coordinator hands it work (through ACP) | How the person talks to it | What the vendor's tool reports about usage |
|---|---|---|---|---|
| **Codex** (CLI, IDE extension and desktop app) | ChatGPT plan, or an API key | the Codex ACP adapter from the ACP registry, which runs Codex itself (Codex also has `codex exec --json` and `codex app-server` for scripts) | its own app, or through AI-Nexus | tokens per turn (`turn.completed` → `usage`: input, cached input, output, reasoning output); plan windows through app-server's `account/rateLimits/updated` (short and long window, percent used, reset time) |
| **Claude desktop app** | Claude plan | The desktop app has no interface for outside control. Work goes to Claude through the "Claude Agent" ACP adapter from the registry, which runs Claude Code, the same engine as the desktop app's Code tab. It is built on the Agent SDK, so whether it may use the plan or needs an API key is Q-023 | the desktop app itself, which joins as an **MCP client** of AI-Nexus's MCP server (M2) and so sees `list_agents`, `ask_agent`, discussions and shared memory | tokens and an estimated cost per run (`usage`, `total_cost_usd`); plan windows (5-hour and 7-day percent used, reset time) only in an interactive session's status line data, not in `-p` runs; a hit limit shows as a `rate_limit` error |
| **Google Antigravity** (app, IDE, CLI `agy`) | Google account plan (Free, AI Pro, AI Ultra); no own API key | Antigravity speaks ACP itself (`agy acp`; listed in the ACP registry); Google's FAQ allows wrapping it through ACP. The user signs in once in an interactive `agy` session, and later runs reuse it | the Antigravity app, which can also use AI-Nexus's MCP server (Streamable HTTP only) | tokens per run (`usage`: input, output, thinking, cache read, total); no documented way to read the plan's quota |

Gemini (D-006) is reached the same way (the ACP registry also lists Gemini CLI, and Qwen Code): Google moved individual Gemini CLI users to the Antigravity CLI in June 2026. With a Gemini API key the model is reached through P-12's library instead.

### What the vendors allow (checked 2026-12-05)

- **OpenAI:** Codex documents `codex exec` for scripts and offers ChatGPT sign-in for local tools; OpenAI also runs a "Sign in with ChatGPT" partner programme for third-party tools. For automatic jobs it recommends an API key.
- **Google:** the Antigravity FAQ allows running the unmodified CLI headless, also from another harness, and wrapping it through ACP. It forbids using the plan's tokens inside other software, using it as a raw model proxy, and sharing one plan between people. A breach suspends Antigravity access, not the whole Google account. Users report suspensions even after headless use of the official CLI.
- **Anthropic:** a person may sign in to the unmodified Claude Code tool with their own plan, and plan limits assume ordinary individual use. Programs built on the Agent SDK should use an API key, and third parties may not offer Claude sign-in or route requests through a plan. `claude -p` is described as the Agent SDK's command-line form, so plan use from a coordinator is unclear: Q-023.

### Usage when there are no API tokens (D-012)

Every one of these tools reports tokens per task, so D-012's per-agent, per-task and per-project counts work the same for plan and API agents. What differs is the limit: a plan is measured as a share of a short (about 5-hour) and a weekly window. The registry's "Limits" field holds that share and its reset time where the tool reports it (Codex, Claude in interactive use), and "unknown" where it does not (Antigravity); a hit limit sets the status to "quota reached" with the reset time. How these numbers weigh in choosing an agent is Q-024.

### Interaction with the app's own OS user (D-017, in a parallel pull request)

The plan sign-ins live in the person's own profile (`~/.codex`, `~/.claude`, `~/.gemini` or the OS credential store). If agents run as the app's own OS user, that user does not see them. **[proposal]** The app user signs in once per vendor, through the vendor's own sign-in window started as that user, so the sign-in stays in the app user's profile and the person's own sign-ins are never read. The desktop apps (Claude desktop, Codex app, Antigravity app) keep running as the person and only connect to AI-Nexus's MCP server, so the server must accept a local connection from the person's login. This is left to D-017's open questions; this section does not change them.

### Sources

- Anthropic, Claude Code legal and compliance: https://code.claude.com/docs/en/legal-and-compliance
- Anthropic, Claude Code headless mode: https://code.claude.com/docs/en/headless ; status line data: https://code.claude.com/docs/en/statusline ; desktop app: https://code.claude.com/docs/en/desktop
- OpenAI, Codex authentication: https://learn.chatgpt.com/docs/auth ; non-interactive mode: https://learn.chatgpt.com/docs/non-interactive-mode ; app-server: https://learn.chatgpt.com/docs/app-server
- ACP: https://agentclientprotocol.com/registry ; Rust library: https://docs.rs/crate/agent-client-protocol/ ; MCP Rust SDK: https://docs.rs/crate/rmcp
- Google, Antigravity FAQ: https://antigravity.google/docs/faq ; headless mode: https://antigravity.google/docs/cli/headless
- Reported Antigravity suspensions (user reports, not confirmed by Google): https://www.layer3labs.io/guides/antigravity-third-party-tools-ban
