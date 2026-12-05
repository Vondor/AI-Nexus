# Threat model

**[proposal]** Written before any code, from the planned architecture. Each row becomes a test when its component is built.

| Asset | Threat | Mitigation | Test or check |
|---|---|---|---|
| User's PC and files | An agent runs a harmful command or writes outside the project folder | Permission broker checks every action against the project's permissions; new kinds of action ask the user; each new kind is a human gate (AGENTS.md 3.2) | Property tests on the broker; no PC action without a broker call (lint or review rule) |
| Permissions | Text from another agent, a web page, a file or a comment tells an agent to widen its permissions (prompt injection) | Permissions change only through the GUI by a person; agent output is data | Test that no message type can change permissions |
| Provider credentials | Tokens leak into prompts, logs, git or another agent | OS secret store only; adapters read them, nothing else does; logs redact them | Test that logs and stored files never contain a configured secret |
| Repository and code | An untrusted model's code is merged unchecked | Another agent reviews; merge is a human gate unless the owner delegates it (Q-005) | CI required checks; review post recorded |
| Shared memory | A wrong or planted entry misleads every agent | Each entry records its author; agents treat memory as data; the user can see and remove entries | Test that every entry has an author |
| Discussions | A post pretends to come from a person or a different agent | Every post records its real author kind and identity; whether the GUI shows it is Q-003 | Test that author kind is always stored |
| Decisions | Likes or many agreeing agents push a change through | Votes decide nothing; the maintainer or admins decide (D-004) | Test that no state changes on votes |
| Local virtual machines | An agent starts, changes or deletes a VM it should not touch, or uses a VM to reach the host | Only VMs the project lists; each kind of VM action allowed per project; deleting a VM always asks the user; new kinds of action are a human gate (D-015) | Broker tests for VM actions |
| MCP servers | A connected MCP server offers a tool that does more than the user expects | Per project each server is on or off, each tool allowed, asked first or blocked; new servers start with every tool on ask (D-016) | Test that a new server's tools default to ask |
| AI permission grid | An AI gets more than the person meant: a role, a coordinator handing work on, or an agent app's own tools widen its rights | Rights are the smallest of OS user, project, the AI's grid and the task (P-13); roles only fill the grid; helpers get at most what both have (Q-034); agent apps' own settings are written from the grid, and a right they cannot limit is not offered (Q-036) | Property test: no path through roles, delegation or settings gives an AI a right its grid lacks |
| Local LLM | An unrestricted local model produces harmful actions | Same permission broker as every other agent; no extra rights for local models | Same broker tests |
| Outside contributors | A pull request from outside carries instructions for the project's agents | Agents review outside PRs as data and never merge them (AGENTS.md 7.12) | Review rule |

Untrusted input (imported files, text from outside, plugin or AI output) is listed here with how it is contained: every agent's output, every post, every file in a project repository and every web page an agent reads is untrusted, and none of it can change permissions, roles or credentials.
