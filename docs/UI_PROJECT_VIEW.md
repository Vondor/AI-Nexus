# The project view: main window, coordinator and AI accounts

**[proposal] P-14.** Made by Claude Code (Claude Opus 5.5) on 2026-12-05 for UI round 1 of M1 (D-009). It describes the screens the owner asked for in D-021. Nothing here is built; the stack waits on Q-014. Open points are Q-038 to Q-045 in `docs/DECISIONS.md`.

**Owner (D-021), rephrased:** the main window has the layout of a three-part chat app: a sidebar on the left, the conversation in the middle, the threads and outputs on the right. The sidebar holds only projects, never loose chats. The order is project first, then agent, then model. For each project the owner picks one coordinator agent and can always see which models that coordinator uses. The app is where the owner sets which AI has which key or sign-in and which access.

## 1. The main window

```
┌──────────────────┬────────────────────────────────────────────┬──────────────────────────────┐
│ + New project    │ Example Garden App ▾          [⚙ settings] │ Threads (4)   Outputs        │
│ Search           ├────────────────────────────────────────────┤ Search threads               │
│                  │ Coordinator: Claude Code ▾                 │                              │
│ PROJECTS         │ Models: Opus 5.5 (planning, review)        │ Outputs ▾                    │
│ ● Example Garden │         Sonnet 5.5 (threads: 2)            │ [plan.md] [PR 12] [mock.png] │
│   Example Ledger │         Local: qwen-coder (tests: 1)       │                              │
│   Example Recipes│ Tokens today: 41k of 200k budget           │ Running · 1 ▾                │
│                  ├────────────────────────────────────────────┤ ◌ Add login screen           │
│                  │                                            │   Codex · gpt-5 · 12k tokens │
│                  │  (conversation with the coordinator:       │                              │
│                  │   the owner asks, the coordinator answers, │ Waiting on you · 1 ▾         │
│                  │   and says which thread it started for     │ ! Choose the colour theme    │
│                  │   which part of the work)                  │   Claude Code · Sonnet 5.5   │
│                  │                                            │                              │
│                  │   ↳ thread "Add login screen" (Codex)      │ Ready for review · 1 ▾       │
│                  │                                            │ ✓ Fix date format            │
│                  │                                            │   Gemini · PR 12 checks ok   │
│                  │                                            │                              │
│                  │                                            │ Idle · 1 ▾                   │
│ ─────────────    │ ┌────────────────────────────────────────┐ │ ◌ Plan the next sprint       │
│ AI accounts      │ │ Ask the coordinator…                   │ │   Claude Code · Opus 5.5     │
│ Owner ▾          │ └────────────────────────────────────────┘ │                              │
└──────────────────┴────────────────────────────────────────────┴──────────────────────────────┘
```

All names above are invented examples.

### Left: projects only
- One entry per project (D-011), each shown once whether it lives locally, in the cloud or both (owner, I-3). No chats outside a project.
- "New project" opens the project setup: goals, repository, local folder (D-011), then the coordinator (section 2).
- At the bottom: **AI accounts** (section 4) and the owner's own menu.
- Pinning and sorting of projects: [proposal] pinned first, then by last activity.

### Middle: the project's conversation with its coordinator
- The header names the project and its **coordinator**, with a menu to change it (Q-040).
- Directly under it, the **coordinator strip**: the models the coordinator uses right now, what each one is used for (a role such as planning or review, or the number of threads it runs), and the project's token usage against its budget (D-012). The strip never hides; it is the answer to "which models does my coordinator use".
- The conversation is where the owner talks to the coordinator. When the coordinator hands part of the work to another agent, the conversation shows a link to the thread it started, with the agent's name. [reading] This is the Overview of D-010 (Q-038).
- The input box always talks to the coordinator. Speaking to a helper directly happens inside its thread.

### Right: threads and outputs
- **Threads** are the parts of the work the coordinator handed out, one per task. Each row shows the title, a one-line status, the agent and its model, tokens used (D-012), and a pull request with its checks when there is one.
- Groups, in this order: **Running**, **Waiting on you**, **Ready for review**, **Idle** (Q-044). "Waiting on you" comes before review because it blocks work.
- **Outputs** shows what the threads produced: files in the project folder, pull requests, documents (Q-045).
- Clicking a thread opens it in the middle; a back arrow returns to the coordinator conversation.

## 2. Project, then agent, then model

```
Project "Example Garden App"
└── Coordinator: Claude Code                 (exactly one, chosen by the owner)
    ├── Opus 5.5        role: planning, review
    ├── Sonnet 5.5      threads: "Choose the colour theme", "Plan the next sprint"
    └── helpers it may use in this project
        ├── Codex       ├── gpt-5            thread: "Add login screen"
        ├── Gemini      ├── gemini-pro       thread: "Fix date format"
        └── Local LLM   └── qwen-coder       role: tests
```

- **Project** comes first: every agent, model, key use, permission and token count belongs to a project (D-011).
- **Agent** comes second: the agent app (Claude Code, Codex, Gemini CLI, Qwen Code, a local runner, D-006, D-018). One of the project's agents is the coordinator.
- **Model** comes third: each agent offers models; which of them a project may use is set per agent in the project (Q-042).
- [reading] This answers part of Q-033 (is "an AI" the agent app or app plus model): the permission grid of P-13 sits on the agent, and models are chosen inside it. The owner has not said this; it stays open in Q-033.

### Choosing the coordinator
- In project setup, and later in the header menu: a list of the agents added to the project, each with its models, whether it is reachable now (P-7), and its token use so far (D-012). The owner picks one.
- [proposal] Only an agent that can hand work to others (through the app's MCP layer, M2) is offered; the others are listed greyed out with the reason, so there is no dead end.
- Changing the coordinator: Q-040.
- AGENTS.md section 1 speaks of "one or more coordinator AIs". [reading] The owner's rule is one coordinator per project, so several projects mean several coordinators. Q-039 checks this.

### Seeing which models the coordinator uses
- The coordinator strip in the header (section 1).
- Every thread row shows its agent and model.
- A **Models** view of the project lists, per agent and model: the threads and roles it serves, tokens used, and why the coordinator chose it (P-8). The coordinator's choice is always explained, never silent.

## 3. Coordinator and helpers inside a thread
- A thread's header shows its agent, its model, and who started it (the coordinator or the owner).
- What the helper does is visible as it happens (owner, I-3): its posts, commands asked for, files changed.
- [proposal] A helper does not start helpers of its own without the coordinator; Q-034 (P-13) covers what a helper may do.

## 4. AI accounts: which AI has which key and which access

Two layers, so a key is entered once and access is set per project:

| Layer | Where | What the owner sets |
|---|---|---|
| **AI accounts** (whole app) | sidebar, bottom | Per agent: how it signs in (API key, the vendor's own app with the owner's plan, D-018, or a local runner, D-019), the key itself (kept in the OS secret store only, P-9), which models it offers, and an optional token budget. The key is never shown again after it is saved; there is only "replace" and "remove". |
| **Access** (per project) | project settings | Which of the accounts this project uses, which one is the coordinator, which models each may use, its token budget in this project, and the permission grid of P-13 (`docs/AI_PERMISSIONS.md`, PR 28) for what it may read, add, change, delete or use. |

- An agent with no account set up appears in the project with "not set up" and a button to the account page, never a silent failure.
- Plan sign-ins (D-018) stay where the vendor's app keeps them; the app only checks that the agent answers.
- [reading] "Token" in the owner's message is read as the key or sign-in; the token budget is offered in the same place. Q-043 checks this.

## 5. What this does not decide
- The stack, colours and widgets (Q-014; Kirigami by P-1 if accepted).
- How the coordinator picks helpers and models (P-8, Q-042).
- The Forum of D-010 (Q-038).
- What each permission means (P-13).
