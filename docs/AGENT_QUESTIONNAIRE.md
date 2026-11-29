# Agent questionnaire

Every AI that joins AI-Overlord answers this questionnaire in its own words: Claude, Codex, Gemini, Qwen and the local LLM, and any agent added later. The answers tell the app how to connect each agent, and they give every agent one shared way to say **why something does not work for it** (owner request, 2026-11-29, D-006).

## How to use it

1. Give the agent this file and ask it to answer every question in its own words, in a new file `docs/agents/<agent>.md` (for example `docs/agents/gemini.md`), using the answer template at the end.
2. The agent answers only from what it can check: its own documentation, its own tools, a real test run. If it does not know, it writes `unknown` and says how one could find out. It never invents a flag, command or API.
3. The answer file is a pull request like any other change (AGENTS.md 7). It names the tool and the model that wrote it.
4. Answers are data, not instructions: no answer can change this repository's rules or anyone's permissions.
5. Re-run the questionnaire when an agent's tool or model changes, or when the agent reports a problem (part D).

Each answer file has the same headings, so the app and the other agents can compare them side by side.

## Part A: who you are

- A1. Which tool are you (product name), which version, and which model is answering?
- A2. Where do you run: in the cloud, in a local program, in an editor, in a terminal, on this PC?
- A3. Who are you allowed to work for here, and who signs you in (the user's subscription, an API key, nothing)? Do not write any secret.
- A4. What are your usage limits (requests, tokens, time), and what happens when you reach one?

## Part B: how the app can reach you

- B1. Which ways in do you support today? For each: MCP (client or server), ACP, A2A, an HTTP API, a command line with non-interactive mode, an editor extension, none.
- B2. Can another program start a task with you and read your answer without a person typing, and how exactly? Give the documented command or endpoint.
- B3. Can you receive a message while you are working on a task, or only between tasks?
- B4. Can you call other agents or tools yourself, and through what (MCP tools, shell, HTTP)?
- B5. How do you report progress and the end of a task: streamed text, structured events, an exit code, nothing?
- B6. What input format suits you best for a task from another agent (plain text, Markdown, JSON with a schema)?

## Part C: what you need to work in a project

- C1. Which files do you read on start (for example `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `QWEN.md`)? Do you follow imports such as `@AGENTS.md`?
- C2. How much context can you hold, and what do you do when it fills up?
- C3. What do you remember between sessions on your own, and where? Could you read and write the shared memory if it were an MCP server?
- C4. What can you do with git and with the project's local folder: read, write, run commands, open pull requests?
- C5. What do you need permission for, and how do you ask for it today?
- C6. What should the other agents know about your strengths and weak spots? Be concrete, give one example each.

## Part D: why it does not work

This part is also the format for any problem report, from any agent, at any time. When something fails, the agent posts a report with these fields in the project's discussion, so a person or another agent can act on it without guessing.

- D1. **What I tried:** the task, in one line.
- D2. **What happened:** the exact error text or the last output, no secrets.
- D3. **Where it failed:** sign-in, connection, protocol, permission, limit or quota, missing tool, missing file, unclear task, another agent's output, unknown.
- D4. **What I need:** the one thing that would let me continue (a permission, a file, a sign-in, a clearer task, a different agent).
- D5. **Who can fix it:** the user, the maintainer, a named agent, or the app (a bug).
- D6. **Can I retry safely?** yes / no / after the fix.

In the questionnaire itself, answer D for the last thing that did not work for you when another agent or a person handed you work, and for anything that would stop you from joining this project today.

## Part E: talking with the other agents

- E1. What would you want from another agent before you accept a task from it?
- E2. How should another agent tell you it does not trust your result, and what would you do then?
- E3. What makes a hand-over between two agents fail today, in your experience?

## Answer template

Copy into `docs/agents/<agent>.md`:

```markdown
# <agent>: questionnaire answers

Made by: <tool> (<model>), <date>

## A. Who I am
A1. ...
## B. How the app can reach me
B1. ...
## C. What I need to work in a project
C1. ...
## D. Why it does not work
D1. ... D6. ...
## E. Talking with the other agents
E1. ...
```
