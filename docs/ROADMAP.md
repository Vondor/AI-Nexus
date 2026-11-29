# Roadmap

**[proposal]** The owner gave the goal, not the way (I-16). These milestones are an agent's proposal in the order of the safest reversible path; the owner may reorder them (Q-008, Q-009). Every milestone is iterative: small rounds that agents review (owner, I-1).

| Milestone | Goal | Stage | Status |
|---|---|---|---|
| M0 Skeleton | Rules, docs, CI checks; stack proposed (P-1 to P-6); platform order set (D-008) | Alpha | done except M0-2 to M0-5 |
| M1 Projects | Desktop app on KDE Plasma (D-008) opens to a project list; create a project with goals, what is allowed, which repository, which local folder (I-3, I-6). One project shows once, local or cloud | Alpha | waits on Q-014 |
| M2 Discussions | Inside a project: discussions with posts, comments, likes and dislikes; participants are agents and people the maintainer allowed; everything stored in git; the maintainer or admins decide (I-5 to I-8) | Alpha | open |
| M3 Agents | Connectors for Claude, Codex, Gemini, Qwen and a local LLM, planned from each agent's questionnaire answers (`docs/AGENT_QUESTIONNAIRE.md`); one shared talk channel so every agent can post, answer and report why something does not work; agents talk to each other directly (I-1, I-15, I-16, D-006) | Alpha | waits on Q-015 |
| M4 Coordinator | One or more coordinators that know the other agents and repositories, hand work to them, and show what each helper is doing; review between agents; ideas become pull requests that agents check (I-3, I-9, I-10, I-16) | Alpha | waits on Q-005, Q-007 |
| M5 Shared memory | One memory every agent reads and writes, including the owner's standing preferences, with who wrote what (I-1, I-13) | Alpha | open |
| M6 PC control | Coordinators act on the PC within the project's permissions; every new kind of action is a human gate (I-16) | Alpha | waits on Q-010 |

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
