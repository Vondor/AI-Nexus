# Roadmap

**Order set by the owner (D-009):** first the GUI, built the way the owner thinks is right; then a real MCP layer so all the other apps can talk to each other. The milestones after M2 are an agent's proposal; the owner may reorder them (Q-008, Q-009). Every milestone is iterative: small rounds that agents review (owner, I-1).

| Milestone | Goal | Stage | Status |
|---|---|---|---|
| M0 Skeleton | Rules, docs, CI checks; stack proposed (P-1 to P-9); platform order set (D-008) | Alpha | done except M0-2 to M0-5 |
| M1 GUI | The desktop app on KDE Plasma (D-008), shaped by the owner in short UI rounds (kind `ui-round`): it opens to the project list; the app is project-driven (D-011): a project has goals, what is allowed, which repository, and the AIs, roles and local folders or volumes the user adds to it; one overview where the user clicks which agents, AIs and roles are needed (D-013); token usage shown per agent, task and project (D-012, placeholder numbers until M3); a first editor for workflows and sprints (D-014); inside it, the two ways to talk (D-010): **Overview** (ask a question, the available AIs pick the best agent and mode, the user sees who was picked and why) and **Forum** (open a topic, several agents give their opinions, the user replies to any answer), with posts, comments, likes and dislikes, people and agents as participants, the maintainer or admins decide, everything stored in git (I-3, I-5 to I-8). No agent is connected yet; agents appear as placeholders so the screens can be judged | Alpha | waits on Q-014 |
| M2 MCP layer | The app runs a real MCP server that any agent app can connect to: the agent registry with `list_agents` and `ask_agent` (P-7), posting to and reading discussions, and the shared memory (P-5). MCP server rules like in LM Studio: each server on or off per project, each tool allowed, asked first, or blocked (D-016). Through it all the other apps talk to each other directly (I-15) | Alpha | waits on M1 |
| M3 Agents | Connectors for Claude, Codex, Gemini, Qwen and a local LLM on top of the MCP layer, planned from each agent's questionnaire answers (`docs/AGENT_QUESTIONNAIRE.md`); credentials in the OS secret store (P-9); apps used with the user's own plan, first Codex, the Claude desktop app and Antigravity, through ACP and each vendor's own tool, with no integration code of our own (D-018, P-11); real token counts from each agent (D-012), and plan limits where the tool reports them; agents on a VM or another machine, reached over SSH (D-024, P-15); every agent can report why something does not work (I-1, I-16, D-006) | Alpha | waits on Q-023, Q-024 |
| M4 Coordinator | One or more coordinators that pick agents by the rules in P-8 (token usage included, D-012), run the project's workflows and sprints (D-014), hand work to them, and show what each helper is doing; review between agents; ideas become pull requests that agents check (I-3, I-9, I-10, I-16) | Alpha | waits on Q-005, Q-007 |
| M5 Shared memory | Memory beyond the M2 basics: the owner's standing preferences, track records for P-8, who wrote what (I-1, I-13) | Alpha | open |
| M6 PC control | Coordinators act on the PC and on local virtual machines (D-015) within the project's permissions; every new kind of action is a human gate (I-16) | Alpha | waits on Q-010, Q-017 |

Platforms follow D-008: every milestone ships on KDE Plasma first; GNOME, Windows and macOS builds are added in that order, each as its own step once the KDE build of that milestone works.

## Steps table for the current milestone (written by step 0)
| Step | Tier/effort | Needs | Side by side with | Files |
|---|---|---|---|---|
| M0-1 Skeleton docs and CI | low | the owner's request for a skeleton | none | `AGENTS.md`, `docs/`, `.github/`, `REUSE.toml`, `LICENSES/` |
| M0-2 Stack decision | owner | Q-014 | M0-3 | `docs/DECISIONS.md`, `AGENTS.md` 4 |
| M0-3 Check the alternatives | medium | Q-002 | M0-2 | `docs/ALTERNATIVES.md` (new) |
| M0-5 Every agent answers the questionnaire | low each | D-006 | M0-2, M0-3 | `docs/agents/<agent>.md` |
| M0-4 App scaffold that builds and shows an empty window on KDE Plasma | medium | M0-2 | none | per the decided stack; adds formatter, linter and tests to `ci.yml` |

## User Sprints
<!-- one block per Sprint (testers, dates), then one line per kept item with a blank line between items, so parallel steps setting their own status never touch neighbouring lines -->

None yet. User Sprints start in Beta.
