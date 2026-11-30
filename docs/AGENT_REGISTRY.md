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
- When an agent signs in through its own tool (the user's subscription), the app leaves that sign-in where the tool keeps it and only checks that it works (Q-015).
- Logs and problem reports redact anything that looks like a secret (`docs/THREAT_MODEL.md`).
- Removing an agent in the GUI also removes its secret from the store.

## 4. What code the app is written in

Already proposed in P-1 (`docs/DECISIONS.md`): **Rust** for the core (registry, routing, permissions, adapters, git, credentials) and **QML with KDE Kirigami on Qt 6** for the GUI, joined through CXX-Qt. Waiting for the owner (Q-014).
