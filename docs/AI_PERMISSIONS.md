# What each AI may do

**Owner (D-020):** the app defines, for each AI, what it is allowed to do, and it does so at least as thoroughly as the AI permission screen the owner already built in another app.

**[reading]** That screen has these parts, and this file carries each of them over:
1. a grid of things (rows) against **Read, Add, Change, Delete** (columns);
2. **everything is off** until the person switches it on;
3. **"not offered"** in a cell where the action makes no sense or is too dangerous to hand to an AI;
4. **warnings** that appear while a risky right is on, saying what can go wrong and what can and cannot be undone;
5. **field-level write rights**: for one kind of thing, which of its fields the AI may write;
6. **what the AI prepares is shown first**, and nothing changes before the person has read and confirmed it.

Everything below this line is **[proposal] P-13**, made by Claude Code (Claude Opus 5.5) on 2026-12-05. It waits for the owner's answers to Q-030 to Q-037 in `docs/DECISIONS.md`. No code builds on it before Q-014 is decided.

## 1. Who gets a grid, and how the layers stack

An **AI** here is one entry in the agent list (P-7): for example Claude Code, Claude desktop, Codex, Gemini CLI, Qwen Code, Antigravity, or one local model. Each AI that is added to a project gets **its own grid in that project** (Q-030). Adding an AI to a second project starts again from an empty grid.

What an AI can actually do is the smallest of these layers; a lower layer can only narrow, never widen:

| Layer | Who sets it | Example |
|---|---|---|
| 1. The app's own OS user (D-017, P-10) | the person, once, with the admin password | the app user can only reach the folders given to a project |
| 2. The project | the person, in the project settings (D-011) | this project has the folder `~/work/garden-app` and the repository `example/garden-app` |
| 3. The AI's grid in the project | the person, on the AI's permission screen | Codex may add and change files, not delete them |
| 4. The task | the coordinator, when it hands work on (Q-034) | the helper may only change files under `docs/` for this task |

Roles (reviewer, writer, tester) are **presets** that fill the grid in one click; the person sees the filled grid before it is saved, and can change any cell afterwards (Q-037). A role never grants a right on its own.

## 2. What a cell can say

The owner's other app has two states plus "not offered". This app already has three for MCP tools (D-016: allowed, asked first, blocked). The proposal joins both, so the person learns one set of words (Q-031):

| Cell | Meaning |
|---|---|
| **Off** | The AI cannot do it. The default for every cell. |
| **Ask first** | The AI prepares the change; the person sees it and confirms or rejects it. The first step after Off when a cell is switched on. |
| **On** | The AI does it without asking. Offered only where a way back exists (a git branch, git history, a VM snapshot, the app's own backup). |
| **not offered** | The action makes no sense here, or only a person may do it. Greyed out with a short reason on hover. |
| **as \<row\>** | This row follows another row (for example a PR comment is read *as pull requests*). |

**Why "On" exists at all.** The owner does not want a tool where a person approves every AI step (AGENTS.md 3.3, I-11). Inside a project's git repository the confirmation is the pull request: the AI works on its own branch, and the person or a reviewing agent looks at the PR. So "On" is safe there. Outside git (a folder without history, a VM, the shared memory) every change keeps an automatic backup first, and "Delete" never goes past "Ask first".

## 3. The grid

**Read · Add · Change · Delete**, plus a fifth column **Use** for things an AI runs or calls rather than stores (Q-032). The text after each row says what the cells mean for that row.

### 3.1 The project itself

| Thing | Read | Add | Change | Delete | Use | Notes |
|---|---|---|---|---|---|---|
| Discussions and posts | ○ | ○ | ○ own posts | not offered | not offered | Git is the record (I-6); a post is never deleted, only marked as withdrawn |
| Shared memory entries | ○ | ○ | ○ own entries | ○ own entries, ask first at most | not offered | The author field is never writable (5.3) |
| Workflows and sprints (D-014) | ○ | ○ | ○ | ○ | ○ start a workflow | Orange warning on Change: changes who does what next |
| Project settings (goals, folders, repositories, members) | ○ | not offered | not offered | not offered | not offered | Only a person changes these, in the GUI |
| **This permission screen** | always on | not offered | not offered | not offered | not offered | An AI must see its own rights to plan; it can never change them, and no text from anyone can (hard rule 12) |
| Token budget (D-012) | ○ own usage | not offered | not offered | not offered | ○ spend up to the limit (5.5) | Without a limit, an orange warning |

### 3.2 Files

| Thing | Read | Add | Change | Delete | Use | Notes |
|---|---|---|---|---|---|---|
| Files in the project's git repository | ○ | ○ | ○ | ○ | not offered | Works on its own branch; path rules in 5.1 |
| Each extra folder or volume the person added to the project | ○ | ○ | ○ | ○ ask first at most | not offered | One row per folder; red warning on Change and Delete when the folder has no git history |
| Data the project marks as local-only | ○ only for AIs running on this PC | as the folder | as the folder | as the folder | not offered | For a cloud AI the row says "not offered: this would send the data off the PC" (principle 2, Q-035) |
| Anything outside the project's folders | not offered | not offered | not offered | not offered | not offered | The app user cannot reach it anyway (D-017) |

### 3.3 Git and the hosting service

| Thing | Read | Add | Change | Delete | Use | Notes |
|---|---|---|---|---|---|---|
| Branches | as files | ○ own work branches | ○ push to own branches | ○ own branch after its PR is closed | not offered | Never another AI's or a person's branch |
| Default branch (`main`) | as files | not offered | not offered | not offered | not offered | Merging is a human gate (AGENTS.md 3.2); see "Merge a pull request" below |
| Pull requests | ○ | ○ open | ○ own PRs (fields in 5.2) | not offered | not offered | Closing a PR stays with people |
| Merge a pull request | not offered | not offered | ○ ask first at most | not offered | not offered | Offered only in a project where the owner delegated merging (AGENTS.md 3.2) and only for PRs that touch no human gate; red warning |
| Issues and comments | ○ | ○ | ○ own | not offered | not offered | |
| Tags, releases, packages | as branches | not offered | not offered | not offered | not offered | Human gate |
| Repository settings, secrets, CI settings | not offered | not offered | not offered | not offered | not offered | |

### 3.4 Running things

| Thing | Read | Add | Change | Delete | Use | Notes |
|---|---|---|---|---|---|---|
| Commands in the project folder | not offered | not offered | not offered | not offered | ○ per command group (5.4) | Orange warning; each new kind is a human gate (Q-010) |
| Local virtual machines (D-015) | ○ status | ○ ask first at most | ○ start, stop, snapshot, restore | ○ ask first at most | ○ run commands inside | Only the VMs this project lists; red warning on Delete |
| MCP servers and their tools (D-016) | ○ see the list | not offered | not offered | not offered | ○ the per-tool screen of D-016 | Adding or changing a server touches credentials, so only a person does it |
| Other AIs (agent list, P-7) | ○ | not offered | not offered | not offered | ○ ask another AI or hand it work | Handing work on passes at most the rights in Q-034 |
| Web pages | not offered | not offered | not offered | not offered | ○ read pages, per site list | Orange warning: a page can carry instructions (hard rule 12) |
| Sending data to an outside service | not offered | not offered | not offered | not offered | ○ ask first at most, per site | Red warning; a new service is a human gate (3.2) |
| The desktop (screen, mouse, keyboard) | ○ screenshots | not offered | not offered | not offered | ○ control | Red warning; a new kind of PC control (3.2) |
| Credentials and keys (P-9) | not offered | not offered | not offered | not offered | not offered | The AI never sees a secret; only the adapter that needs it reads it |

"○" is a switch that starts **Off**.

## 4. Warnings

Like the owner's other app, a warning stays visible under the grid for as long as the right is on, and it says what can go wrong, what can be undone, and what to do first.

- **Red** (data can be lost, or leaves the PC): Delete on any folder without git history; Delete on a VM; sending data to an outside service; desktop control; merging. Text pattern: *"\<AI\> can now delete files in \<folder\>. A model can misunderstand. The app keeps a copy of every file it deletes for 30 days, but that does not replace a backup. Make a backup first: Project › Backup now."*
- **Orange** (hard to notice, but can be undone): running commands; reading web pages; changing workflows; spending tokens without a limit; "On" instead of "Ask first" on any row outside git.
- **Info** (what a switch implies): for example *"Change on pull requests includes pushing to the PR's branch."*

## 5. Field-level rights

The owner's other app lets the person choose which fields of a booking the AI may write. The same idea fits these things:

### 5.1 Paths in the project's repository
A list of path patterns, each **may write** or **locked**. Default locked paths (the person can unlock them): `.github/**`, `LICENSE*`, `LICENSES/**`, `AGENTS.md` and the files that import it, `docs/DECISIONS.md` decision rows, `.github/agent-identities.txt` (always locked, human gate). A locked path is still readable when Read is on.

### 5.2 Pull request fields
Title, description, labels, reviewers, draft or ready: each may write or locked. The base branch is always locked. The `Agent:` trailer and the author of each commit are written by the app, never by the AI (D-007).

### 5.3 Shared memory entry fields
Text and tags may be written; author, time and project are always set by the app.

### 5.4 Command groups
Instead of single commands: *build and test*, *formatter and linter*, *package manager reads*, *package manager installs* (orange; adds dependencies, a human gate in this repository), *git*, *network tools* (red). The person can add exact commands. A command with redirections or command substitution is matched only as a whole line, as Antigravity does ([Antigravity permissions](https://antigravity.google/docs/permissions)).

### 5.5 Token limits
Per task, per day and per project; when a limit is reached the AI stops and says so (no dead ends).

### 5.6 VM settings
CPU, memory and disk may be changed; network, shared folders and USB pass-through are locked.

## 6. "Shown first": what the person sees before a change

For every cell on **Ask first**, the AI's change arrives as one **change set**: what it wants to do, in plain words, with a diff for files, and a note on whether it can be undone. The person can accept all, accept some, or reject. Accepted changes are applied by the app, not by the AI, after an automatic backup where no git history exists. In the repository, the change set is simply the pull request.

## 7. How the app makes each AI obey the grid

The app cannot rely on the AI to behave. It enforces the grid in three places:

1. **The OS user (D-017)** is the floor: files outside the project folders are unreachable whatever an AI tries.
2. **The app's own tools** (MCP layer, M2) check every call against the grid in the permission broker before they act.
3. **Each AI's own tool settings.** Agent apps bring their own file and command tools that do not pass through the app. The app writes those settings from the grid when it starts the AI, using each tool's documented settings:
   - Claude Code: `permissions` with `allow`, `ask` and `deny` rules in its settings file.
   - Codex: `sandbox_mode` (`read-only`, `workspace-write`) and `approval_policy`, plus its network domain rules ([Codex approvals and security](https://learn.chatgpt.com/docs/agent-approvals-security.md)).
   - Gemini CLI and Qwen Code: trusted folders, sandbox, and the core and excluded tools lists ([Gemini CLI trusted folders](https://geminicli.com/docs/cli/trusted-folders/)).
   - Antigravity: `allow`, `ask` and `deny` lists for `command(...)`, `read_file`, `write_file`, `read_url`, `mcp(...)` ([Antigravity permissions](https://antigravity.google/docs/permissions)).
   - Local models: they have no tools of their own; everything goes through 2.

   Where an AI's settings cannot express a row, that row shows **"not offered for \<AI\>: its own settings cannot limit this"** instead of a switch (Q-036). The exact settings are checked against each tool's current documentation when its adapter is built (AGENTS.md 7.9); the list above is a starting point, not a contract.

## 8. What this does not decide

- Which agent apps connect first and how they sign in (Q-015, the thread on Codex, Claude desktop and Antigravity).
- The look of the screen; that is shaped in the M1 UI rounds.
- People's rights (admins, invited people); this file is about AIs only.
