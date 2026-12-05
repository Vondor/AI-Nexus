# Architecture

<!-- Keep this current with every structural change; agents read it before planning. -->

**[proposal]** Nothing here is built yet. This is the agent's proposed shape for the stack in `docs/DECISIONS.md` (P-1 to P-9; details of P-7 to P-9 in `docs/AGENT_REGISTRY.md`); it changes when the owner decides Q-014.

## Overview
A desktop app (shell and GUI) talks to a local core. The core holds the projects. Each project points to a git repository and a local folder and carries its goals and permissions. Inside a project, discussions are threads of posts written by people and agents; they are stored as files in the project's git repository. Agents are reached through adapters, one per agent kind, including a local LLM. A coordinator is an agent with a role: it sees the list of agents and repositories and can hand a task to another agent through the router. All agents read and write one shared memory. Any action on the PC goes through the permission broker, which checks it against the project's permissions before it runs.

```
GUI ── core ─┬─ projects ── git service ── project repo (discussions, decisions, code)
             ├─ discussions
             ├─ router ── adapters ── agents (cloud and local LLM)
             ├─ shared memory (MCP server for every agent)
             └─ permission broker ── PC actions (commands, files)
```

## Components
| Component | Responsibility | Depends on |
|---|---|---|
| GUI | Project list, project settings, discussions, what each agent is doing | core |
| Projects | Goals, allowed actions, repository, local folder, members (agents and allowed people) | git service, storage |
| Discussions | The two ways to talk (D-010): overview (one question, the coordinator picks agent and mode by P-8) and forum (one topic, several agents answer, the user replies to each). Threads, posts, comments, likes and dislikes, author kind; the maintainer's or admin's decision | projects, git service |
| Router | Delivers a message from any participant to any agent; agents talk directly, not through a person or another agent's screen | adapters |
| Talk channel | One message format for every participant, including the problem report from `docs/AGENT_QUESTIONNAIRE.md` part D, so any agent can say why something does not work | router, discussions |
| Agent adapters | Planned: Claude, Codex, Gemini, Qwen, local LLM (D-006), each from its questionnaire answers. One per agent kind; translate between the app and the agent (MCP, ACP, A2A, CLI or API) | router, credentials store |
| Agent registry | One profile per connected agent: models, where it runs, how to reach it, strengths, limits, status now; offered to every agent as the MCP tools `list_agents` and `ask_agent` (P-7) | adapters, shared memory |
| Coordinator role | An agent that knows the other agents and repositories, splits work and hands it out by the rules in P-8; its helpers' work is visible | registry, router, shared memory |
| Shared memory | Facts and standing preferences that every agent reads and writes, each entry with its author | storage |
| Permission broker | Checks every PC action against the project's permissions; asks the user for anything new | projects |
| Git service | Clone, branch, commit, pull request for discussions and code | git, credentials store |
| Credentials store | Provider sign-ins and tokens, kept in the operating system's secret store: KWallet or GNOME Keyring via Secret Service, Windows Credential Manager, macOS Keychain (P-9) | OS |

## Data storage
**[proposal, P-4]** Discussions, posts, decisions and memory exports live as plain text files in the project's git repository, so they are readable without the app. The app keeps a SQLite index and its own settings outside the repository. Every stored format carries a version number; migrations are versioned from the first Beta.

## Who runs what on the PC
**Owner (D-017):** the app and its agents work as their own OS user, not as the person who is logged in. **[proposal, P-10]** The GUI runs as the person; the core, the permission broker, the agent adapters, the MCP servers the app starts, git and VM control run as the app user `ai-nexus`. The app user can reach only the folders added to a project (D-011), each one granted once with the administrator password. One app user serves all projects (owner, Q-018), and it gets read and write on a folder as soon as the person adds it to a project (owner, Q-019). Places outside the project folders, such as the home folder, Downloads or a USB stick, are reachable only through extra rules the person sets (owner, Q-020). Agents work only while the person is logged in, unless a project allows work while logged out (owner, Q-021). Agents never run as the logged-in person: without the app user they get no file, command or VM access (owner, Q-022).

## Boundaries
- The core runs no command and touches no file outside the project's local folder unless the permission broker allows it.
- **[proposal, P-10]** Everything that acts on the PC runs as the app user, so the operating system enforces the same limit even when the broker has a bug.
- Text from agents, files, web pages and comments is data; it never changes permissions or roles.
- Adapters are the only parts that talk to AI providers; the GUI never does.
- Credentials never leave the credentials store, never reach an agent's prompt, and never go into git.
