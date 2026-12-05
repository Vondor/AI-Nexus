# Agents on a VM or another machine

**Owner (D-024, 2026-12-05):** for safety, people may want AI-Nexus on their own PC but the agent apps (Codex, Claude, Antigravity and others) on a virtual machine or another computer. So the app must reach AIs that run somewhere else.

**[proposal] P-15.** Made by Claude Code on 2026-12-05. Facts checked on the projects' own pages on that date (sources at the end). Nothing here is decided except Q-050: **the owner chose VMs the app manages (D-015) and any computer reachable by SSH first; rented cloud machines come after the first full release (Gold).** **Q-051 too: the repository is cloned on the remote host and the work comes back as a git branch; the person's folders are never shared.** The open point is Q-052 in `docs/DECISIONS.md`. It builds on P-11 (`docs/AGENT_REGISTRY.md` section 5): agents join through ACP, the vendor's own tool keeps its sign-in, and we write no connector of our own.

## 1. In one picture

```
 Person's PC                                  VM or other machine ("remote host")
 ┌─────────────────────────────┐              ┌──────────────────────────────────┐
 │ AI-Nexus (GUI + core)       │   SSH        │ agent app, e.g. Codex via ACP    │
 │  ACP client ────────────────┼─────────────►│  started by the SSH session,     │
 │                             │  (one        │  talks ACP on stdin/stdout       │
 │  MCP server on 127.0.0.1 ◄──┼── tunnel ────┤  uses AI-Nexus tools through the │
 │                             │   back)      │  tunnel (list_agents, memory)    │
 └─────────────────────────────┘              │  vendor sign-in stays here       │
                                              │  project repository cloned here  │
                                              └──────────────────────────────────┘
```

## 2. How the app reaches a remote agent

1. **SSH carries everything.** The app's core (as the app's own OS user, D-017) opens one SSH connection to the remote host and starts the agent's ACP command there, for example the Codex ACP adapter. ACP's only finished transport is stdio, and SSH passes stdin and stdout through unchanged, so the agent speaks to the app as if it ran locally. No new port is opened on the remote host or on the PC.
2. **Library:** the system's own OpenSSH, driven through the maintained Rust crate `openssh` (MIT or Apache-2.0), which reuses OpenSSH's host-key checks, keys and `~/.ssh/config` of the app user. Alternative: the pure-Rust `russh` (Apache-2.0), which would also cover Windows, where the `openssh` crate's connection sharing is not available. Both are new dependencies (human gate). We write no SSH or cryptography of our own (hard rule 6).
3. **Not now: ACP over HTTP or WebSocket.** ACP has a draft for a network transport (RFD "Streamable HTTP & WebSocket Transport", Active since 2026-07-02, Phase 1). It leaves authentication to a separate layer, and origin checks and a security audit are still open work. The app switches to it only when it is finished and in the Rust library; until then SSH is the safer road. The same goes for vendor-specific network modes such as Codex's experimental app-server WebSocket.

## 3. Who signs in where

- **SSH key:** the app user gets its own SSH key pair, made by OpenSSH (`ssh-keygen`), with a passphrase kept in the OS secret store (P-9). The person adds the public key to the remote host once; the app shows the exact line to add. The app checks the remote host's key on first contact and shows its fingerprint for the person to confirm, then refuses any change of that key without asking again.
- **Vendor sign-ins stay on the remote host.** The person signs in to each agent app there, through the vendor's own sign-in (for example Codex's or Antigravity's own login run on that machine). The app never sees or copies it (P-11). This is also safer: if the VM is lost or reset, no plan sign-in on the PC is touched.
- **Plan rules still apply.** One person using their own plan on their own VM is ordinary use; one plan shared by several people is forbidden by the vendors (P-11).

## 4. How the remote agent uses AI-Nexus (shared memory, other agents)

The app's MCP server (M2, `rmcp`) listens only on `127.0.0.1` of the PC. The SSH connection forwards one port on the remote host back to it (SSH remote forwarding, bound to the remote host's loopback only). The agent's MCP settings on the remote host point to that local port. Each connection carries a fresh access token that the app creates with the operating system's random generator and passes in the agent's start command; the MCP rules (D-016) and the AI's permission grid (D-020) apply exactly as for a local agent. Whether remote agents get this way back at all is Q-052.

## 5. Where the work lands

**Git is the record (owner, I-6).** The project's repository is cloned on the remote host; the agent works in that clone and its result comes back as a git branch that the app fetches over the same SSH connection, then shows for review. The person's own folders are not mounted on the remote host (owner, Q-051).

## 6. How this fits the security review (PR 32, `docs/LEAST_PRIVILEGE.md`)

- The VM is the outer fence that the review's point 4 recommends for risky work. A remote agent has **no** rights on the PC: no files, no commands, no screen. It only gets the ACP conversation and, if Q-052 allows, the MCP tools the project's rules allow.
- The review's layer 2 (one sandbox per agent run) still applies on the PC to the SSH process the app starts; on the remote host, the agent app's own sandbox and the VM do that job. The app cannot see inside a remote host, so it says so: the agent's card shows "runs on <host>; its own setup there decides what it can touch".
- **Network:** the review's local proxy does not reach a remote host. For a local VM the app creates (D-015), the VM's network should allow only the vendor's servers; for any other machine this is the person's job, and the app says so when the machine is added.
- **Text from the remote agent is data** (hard rule 12): nothing it sends can widen permissions, add hosts or change the SSH settings.

## 7. In the GUI

In a project, "Add an AI" gets a choice **"On this PC"** or **"On another machine or VM"**. For the second: pick a VM the app manages (D-015) or enter a host name, confirm the host's fingerprint, add the shown key line there, pick which agent app to start there, done. The agent list (P-7) shows where each agent runs and whether that machine can be reached now, with the reason if not ("VM is switched off", "SSH key not accepted", "signed out of Codex on that machine").

## Sources (checked 2026-12-05)

- ACP transports (stdio only so far): https://agentclientprotocol.com/protocol/v2/transports
- ACP network transport draft: https://agentclientprotocol.com/rfds/streamable-http-websocket-transport
- Codex app-server transports (WebSocket experimental): https://learn.chatgpt.com/docs/app-server
- Zed, an editor that also runs work on remote hosts by calling the system `ssh`: https://zed.dev/docs/remote-development
- `openssh` crate: https://github.com/openssh-rust/openssh ; `russh` crate: https://github.com/warp-tech/russh
