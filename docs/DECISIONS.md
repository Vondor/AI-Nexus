# Decisions

One row per decision. Numbers are handed out by the coordinator and never reused. Rephrase the owner's words; attribute by question number, and say who decided (the owner, or the AI by tool and model).

**Sources.** `I-n` is answer n of the owner's idea interview (session 1, 2026-11-29). The interview record itself is private and is not part of this repository.

**Reserved rows.** Every handed-out number exists here as a `Reserved` row (written by the first PR of a Sprint or phase, plus a spare block for fix agents). A PR replaces its own row and never appends at the end, so parallel PRs do not conflict.

| ID | Date | Decision | Why | Source (Q-n / PR) |
|---|---|---|---|---|
| D-000 | 2026-11-29, renamed 2026-12-04 | The product is called AI-Nexus. It was called AI-Overlord until 2026-12-04. | The owner named the repository so, and later renamed the project and its repository. Decided by the owner. | repository name; owner's message, 2026-12-04 |
| D-001 | 2026-11-29 | The product is licensed under the GNU GPL version 3. | The owner added this licence when creating the repository. Decided by the owner. Whether "only" or "or later" is Q-013; the REUSE headers use "or later" as the default until then. | `LICENSE` |
| D-002 | 2026-11-29 | The product is a desktop app with a graphical interface, not a console app. | The owner said other apps cover the console. Decided by the owner. | I-4 (added) |
| D-003 | 2026-11-29 | In this repository, people add code only through agents. | The owner wants an all-AI team for the product. Decided by the owner; its scope beyond this repository is Q-004. | I-11, I-12 |
| D-004 | 2026-11-29 | Likes and dislikes on posts decide nothing; the maintainer or the admins decide. | The owner said a post is only a comment. Decided by the owner. | I-8 |
| D-005 | 2026-11-29 | Repository skeleton taken from the team's product skeleton; stack left open as proposals. | The owner asked for a skeleton without more questions. Made by Claude Code. | this PR |
| D-006 | 2026-11-29 | Claude builds the app. The app connects Claude, Codex, Gemini, Qwen and a local LLM, lets all of them talk to each other, and every one of them answers one shared questionnaire, including why something does not work for it (`docs/AGENT_QUESTIONNAIRE.md`). | So every agent can join the same way and say what blocks it. Decided by the owner. | owner's request after the interview |
| D-007 | 2026-11-29 | A CI check (`Made by an agent`) fails any pull request with a commit that does not name its agent, through an `Agent:` trailer or a known agent's co-author address. The address list is read from the base branch and changing it is a human gate. | The owner asked how to detect a person opening a pull request on their own (D-003). This catches it when it is not hidden on purpose; review and the human gates remain the guard. Made by Claude Code; the owner may reject it in review. | owner's question after the interview |
| D-008 | 2026-11-29 | GUI platform order: KDE Plasma first, then GNOME, then Windows, then macOS. | The owner set the order. Decided by the owner. Answers Q-012. | owner's message after the interview |
| D-009 | 2026-11-30 | Build order: first the GUI, the way the owner thinks is right; then a real MCP layer so all the other apps can talk to each other. | The owner set the order. Decided by the owner. | owner's message, 2026-11-30 |
| D-010 | 2026-11-30 | The user has two ways to talk to the agents. **Overview:** the user asks a question and the available AIs choose which agent, and which mode, fits it best. **Forum:** the user opens a topic, several agents each give their opinion, and the user can reply to any of those answers. Both are in M1. | The owner set it. Decided by the owner. | owner's message, 2026-11-30 |
| D-011 | 2026-11-30 | The app is project-driven. In each project the user adds AIs, roles and local folders or volumes as they like. | The owner set it. Decided by the owner. | owner's messages, 2026-11-30 |
| D-012 | 2026-11-30 | Token usage is central. The app measures tokens per agent, task and project, shows them, and uses them to judge which AI is best for which task. | The owner set it. Decided by the owner. | owner's messages, 2026-11-30 |
| D-013 | 2026-11-30 | There is one overview, and in it the user clicks which agents, AIs and roles a project or task needs. This is the overview of D-010. | The owner set it. Decided by the owner. | owner's messages, 2026-11-30 |
| D-014 | 2026-11-30 | The user can set up workflows and sprints in a project: the steps that take the work to the next level, and which agent or role does each one. | The owner set it. Decided by the owner. | owner's messages, 2026-11-30 |
| D-015 | 2026-11-30 | The app controls local virtual machines. Each VM action stays inside the project's permissions, and each new kind of VM action is a human gate. | The owner set it. Decided by the owner; the safety limits come from AGENTS.md 3.1 rule 12 and 3.2. | owner's messages, 2026-11-30 |
| D-016 | 2026-11-30 | MCP servers get rules like in LM Studio: each MCP server is switched on or off per project, and each of its tools is allowed, asked about first, or blocked. | The owner set it. Decided by the owner. | owner's messages, 2026-11-30 |
| D-017 | Reserved | spare number: the coordinator hands it out; the PR that records the decision replaces this row | | |
| D-018 | Reserved | spare number | | |
| D-019 | Reserved | spare number | | |
| D-020 | Reserved | spare number | | |

# Proposals (not decided)

Stack choices the owner did not make. Made by Claude Code on 2026-11-29. Each one waits for the owner (Q-014); none of them is a decision, and no code builds on them before a D-n row says so.

| ID | Area | Proposal | Why | Alternatives |
|---|---|---|---|---|
| P-1 | Desktop shell, core | **Revised for KDE first (D-008): Qt 6 with QML and KDE Kirigami for the GUI, Rust core joined to it through CXX-Qt.** Was: Tauri 2 with a web UI | Qt is KDE's own toolkit, so the app looks and behaves natively on Plasma (theme, file dialogs, notifications, global menu, Wayland). Kirigami is KDE's maintained QML framework and also runs on GNOME, Windows and macOS. Rust stays for the parts that run commands and guard permissions. Licences: Qt and Kirigami are LGPL-3.0, fine with GPL-3.0. Cost: two languages (Rust and QML) and CXX-Qt is younger than Qt itself; fewer ready-made web UI widgets | **Tauri 2:** one web UI everywhere and a big widget ecosystem, but on Linux it renders through WebKitGTK, a GNOME-side engine that does not follow KDE's theme and is slower than the Chromium or WebView2 engines on other platforms; KDE would be its weakest platform, the opposite of D-008. **Qt 6 with C++:** most mature, but loses the Rust core. **GTK 4 with Rust:** native on GNOME, not on KDE. **Electron:** consistent but heavy and not native anywhere |
| P-2 | Agent connections | One adapter per agent behind one internal interface. Tools via MCP; agents that speak ACP or A2A are reached that way; others through their CLI or API | Several coding agents already speak these protocols, so the app reuses them instead of building its own (owner, I-13) | One custom protocol for all |
| P-3 | Local LLM | Any OpenAI-compatible local endpoint (for example Ollama or a llama.cpp server), configured per project | Covers most local runners with one adapter | One runner bundled with the app |
| P-4 | Storage | Each project is a git repository: discussions, posts, decisions and memory exports are plain files in it. The app keeps a SQLite index and its settings outside the repository | The owner wants git behind everything (I-6); plain files stay readable without the app | Database only, git for code only |
| P-5 | Shared memory | A local memory store owned by the app, offered to every agent as an MCP server, with each entry recording who wrote it | Every agent can read and write the same memory whatever its vendor (owner, I-1) | An existing memory server; memory as files in the project repository only |
| P-6 | Build and CI | GitHub Actions; `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test`, `qmllint` for QML, CMake for the Qt build; Linux (KDE) build first, others added in the D-008 order | Matches P-1; keeps the CI job names stable | Depends on P-1 |
| P-7 | Which agents exist | An agent registry in the app: agents found on the machine, added by the user, or described by their questionnaire answers; each entry is a profile (models, where it runs, how to reach it, strengths, limits, status now). Coordinators read it through the MCP tools `list_agents` and `ask_agent` | The owner asked how the main AI knows which models are available. One list for every coordinator, whatever its vendor. Details: `docs/AGENT_REGISTRY.md` | A config file the user edits by hand |
| P-8 | Choosing an agent | Permissions first, then reachable now, then the project's role table (default from the owner's example in I-1), then track record; the reviewer is never the writer; the coordinator says why it chose | The owner asked how the main AI knows which one is right. Rules the user can see and change | Let the coordinator decide freely; fixed roles only |
| P-9 | Credentials | The OS secret store only: KWallet (KDE) and GNOME Keyring through Secret Service, Windows Credential Manager, macOS Keychain, via one maintained Rust library (candidate `keyring`, to be checked). Only the matching adapter reads a secret | The owner asked where tokens are kept. Matches hard rules 2 and 6 | An encrypted file of our own (rejected: hard rule 6) |

# Open questions

The owner chose on 2026-11-29 to leave these open and to start with the skeleton. Agents work on the safest reversible default and do not ask again until a step needs the answer. Kind 1 can wait; kind 2 blocks the steps that build on it.

| ID | Asked by | Question | Options (R = recommended) | Kind (1 or 2) | Answer |
|---|---|---|---|---|---|
| Q-001 | Inspiration agent | In I-1 the owner named an agent that prepares issues; is that Codex? | A: Codex (R, I-15 names it); B: another agent | 1 | |
| Q-002 | Inspiration agent | The owner has not tried Goose, Vibe Kanban, Zed with ACP, Roo/Cline/Kilo, OpenMemory or A2A (I-4). Which of them should be checked before building, so the product does not repeat one? | A: check each against the M1 to M3 goals (R); B: build first, compare later | 1 | |
| Q-003 | Bourdieu check, flag 1 | The owner said nobody should be able to tell machine from human (I-4). Does that mean agents and people take part as equals, or that the GUI hides who is a machine? | A: equals, and the author kind is always visible (R, safest); B: hidden in the GUI, kept in the record | 2 (THREAT_MODEL, UI) | |
| Q-004 | Inspiration agent | Does the rule that people add code only through agents (D-003) also bind the apps that teams build inside AI-Nexus? | A: this repository only, a project setting for others (R); B: every project | 2 (permissions model) | |
| Q-005 | Bourdieu check, flag 5 | How do agents check each other's work when one model is not trusted (I-2, I-10)? | A: any agent can be asked to review; the review is a post (R); B: fixed reviewer roles per project | 2 (M4) | |
| Q-006 | Inspiration agent | Where exactly does AI-Nexus do better than ChatDev and MetaGPT? | open | 1 | |
| Q-007 | Bourdieu check, flag 7 | People may not write code (D-003), yet an outsider's idea becomes a pull request (I-10). Who opens it: the outsider's agents, or the project's agents? | A: the outsider's own agents open it, the project's agents check it (R, fits I-10); B: only the project's agents | 2 (M1, M4) | |
| Q-008 | Bourdieu check, flag 4 | Which of the named differences matter most: direct talk, shared memory, awareness of agents and repos, GUI, discussion structure, PC control, local LLM, iterative work? | the order in AGENTS.md section 2 is the default (R) | 1 | |
| Q-009 | Bourdieu check, flag 6 | Three separate pains: adjusting to each model, telling models how to talk, models not talking directly. Which comes first? | A: models talk directly (R, I-15); B: one way to talk to every model; C: the app tells models how to talk | 1 | |
| Q-010 | Claude Code | How far may coordinators control the PC (I-16)? | A: only inside the project's local folder, commands from an allow-list, asked once per new kind of action (R); B: any folder the user grants; C: full desktop control | 2 (M6, THREAT_MODEL) | |
| Q-011 | Claude Code | Is the UI translated? | A: English first, all text translatable from day one (R); B: English only | 1 | |
| Q-012 | Claude Code | Which platforms first? | A: Linux, Windows, macOS together; B: one first | 1 | KDE Plasma, then GNOME, then Windows, then macOS (D-008) |
| Q-013 | Claude Code | GPL version 3 "only" or "or later"? | A: or later (R, the FSF default); B: only | 2 (headers) | |
| Q-014 | Claude Code | Accept the stack proposals P-1 to P-9? P-1 was revised for KDE first: Qt 6, QML and Kirigami with a Rust core, instead of Tauri | A: accept all, with the revised P-1 (R); B: keep Tauri for P-1, accept the rest; C: other stack | 2 (all code) | |
| Q-015 | Claude Code | How does the app sign in to AI providers: the user's own subscription through each vendor's tool, API keys, or both (I-3)? | A: both, credentials only in the OS secret store (R); B: API keys only | 2 (M3, THREAT_MODEL) | |
| Q-016 | Claude Code | Should only agent accounts (a bot user or GitHub App) be allowed to push to this repository? That is the stronger guard behind D-007, set in the repository settings. | A: yes, once the agents have their own accounts (R); B: no, the trailer check is enough | 1 | |
| Q-017 | Claude Code | Which VM software does the app control first (D-015)? | A: libvirt with KVM/QEMU, the usual choice on KDE and GNOME, through its maintained API (R); B: VirtualBox; C: both | 2 (M6) | |
| Q-018 | Reserved | spare number | | | |
| Q-047 | Claude Code | Where do agents edit a git project (`docs/LEAST_PRIVILEGE.md` F-1)? | A: in the app's own clone; the person gets the work as a pull request or by fetching, and the person's own checkout is never written (R); B: directly in the person's folder, with every change set shown first | 2 (M1 projects, M6) | |
| Q-048 | Claude Code | Must every agent run in its own sandbox inside the app user, even if an agent app then loses a feature (`docs/LEAST_PRIVILEGE.md` F-2)? | A: yes; an agent that cannot run sandboxed is shown as "not supported yet" with the reason (R); B: allow it unsandboxed with a red warning | 2 (M3, M6) | |
| Q-049 | Claude Code | How long does a right given through "Ask first" last by default (`docs/LEAST_PRIVILEGE.md` section 3)? | A: once; "this task", "1 hour" or "always" can be picked in the same dialog (R); B: for the current task | 1 | |
