# Least privilege: as little OS access as possible, enough to do real work

**[proposal]** Security review made by Claude Code (Claude Opus 5.5) on 2026-12-05, acting as security reviewer (the Agent-Teams repository had no security role yet). Nothing here is decided. It reviews the open proposals as they stand on that date and suggests changes to them:

- PR 25: the app runs as its own OS user (D-017, P-10, Q-018 to Q-022)
- PR 27: agent apps through ACP with the person's own plan sign-ins (D-018, P-11)
- PR 28: the per-AI permission grid, Off / Ask first / On (D-020, P-13)
- D-015 (local VMs) and D-016 (MCP tools allowed, asked first or blocked), both decided
- P-9 (keys in the OS secret store)

It does not answer Q-018 to Q-022; those stay with the owner. Platform facts were checked on the date above (sources at the end) and must be checked again when each part is built (AGENTS.md 7.9).

## 1. Short answer

The app can give agents very little OS access and still let them work, if it stacks five layers and each layer can only narrow what the one above allows:

| # | Layer | What it stops | Status |
|---|---|---|---|
| 1 | **The app's own OS user** (D-017, P-10) | an agent reaching the person's home folder, browser sign-ins, other projects | decided in principle, details open |
| 2 | **A sandbox per agent run**, inside the app user | one agent reading another agent's sign-in, files or memory; an agent reaching the network freely | **missing; this review adds it** |
| 3 | **The project** (D-011): folders, repository, VMs | everything outside the project | proposed |
| 4 | **The AI's grid** (D-020, P-13) and the MCP rules (D-016) | an AI doing an action kind the person did not switch on | proposed / decided |
| 5 | **The task** and **time-limited grants** | a right outliving the reason it was given | partly proposed (Q-034); time limits added here |

Elevated actions never come from the agent's side. A small, fixed list of privileged actions lives in a separate helper; the person approves each one in the GUI with the OS's own password prompt (polkit, UAC, macOS authorization), and the app records it. Agents can **ask** for a right; only the person's login can **grant** it.

## 2. Findings on the open proposals

Ordered by risk. Each one names the proposal it changes.

### F-1 (high). A shared folder lets an agent run code as the person later (P-10, P-13)

P-10 gives the app user read and write on the person's own project folder. Anything the agent writes there can run **as the person** the next time the person works in that folder: `.git/hooks/*`, `.git/config` (`core.fsmonitor`, `core.sshCommand`, `core.pager`), `.envrc` (direnv), `.vscode/tasks.json`, `Makefile`, `package.json` scripts, `.bashrc`-style files in a repository. That steps straight out of the app user, which defeats D-017.

**Proposal.**
- **Git folders: the agents never write in the person's own checkout.** The app keeps its own clone (or worktree with a separate git directory) owned by the app user. Agents work there and push branches; the person gets the work as a pull request or `git fetch`, which never copies hooks or config. This also fits "git is the record" (I-6) and makes the grid's "On inside git" (P-13 section 2) safe.
- **Folders without git:** "Change" and "Add" there default to **Ask first**, and the change set (P-13 section 6) flags any file that runs code (the list above, plus anything executable) in red.
- Add this threat to `docs/THREAT_MODEL.md` when P-10 is decided.

### F-2 (high). All agents share one app user, so they are not apart from each other (P-10, P-11)

With one app user (Q-018 A), Codex, Claude, Antigravity and the local model all run as the same OS account. Without more, any of them can read the others' sign-in files in the app user's home (`~/.codex`, `~/.claude`, `~/.gemini`, which PR 27 proposes to create there), read another agent's environment variables (`/proc/<pid>/environ` is readable by the same user), and write into a folder only one AI's grid allows. The grid (P-13) then holds only as long as each agent app obeys its own settings.

**Proposal: layer 2, one sandbox per agent run.** The core starts every agent process inside its own sandbox:
- **Linux (KDE, GNOME):** `bubblewrap` (the same tool Flatpak and Claude Code's sandbox use), with: its own `HOME` (for example `/var/lib/ai-nexus/agents/codex/`), so each agent sees only its own sign-in; `--unshare-pid` so it cannot see other agents' processes; only the folders this AI's grid allows bound in, read-only where the grid says Read only; no network except the app's local proxy (section 4). Inside it, **Landlock** (kernel feature, no root needed) as a second fence on files and TCP ports, and its scoping (ABI 6) so the agent cannot signal other processes or reach abstract UNIX sockets.
- **Windows:** a restricted token or AppContainer per agent run, as Codex's own Windows sandbox does in its "unelevated" mode; Codex's "elevated" mode goes further with dedicated lower-privilege users per sandbox, which matches P-10.
- **macOS:** a Seatbelt profile per agent run (the mechanism Codex and Claude Code use there).
- **Secrets are passed through a pipe or file descriptor, never an environment variable**, and only to the one process that needs it (P-9).

This makes Q-018 A (one app user) as safe between agents as per-agent users would be, without an admin prompt per agent.

### F-3 (high). Giving the app user a folder inside the person's home exposes more than that folder (P-10, Q-019)

To reach `~/work/garden-app` with an ACL, the app user also needs "search" (`x`) on `~` and `~/work`. With that, it can open **every file in the home folder that is readable by others**, if it knows the path. Many distributions create home folders as `0750` or `0700`, but files inside are often `0644` (`~/.bashrc`, many files under `~/.config`). So an ACL on the parent leaks far more than one folder.

**Proposal.** On Linux, the core runs as a systemd service with `ProtectHome=tmpfs`, so it sees an empty `/home`, and each project folder is bind-mounted in with `BindPaths=` (or added while running with `systemctl bind`). The ACL goes on the project folder only, never on its parents. The per-agent bubblewrap (F-2) binds the same way. On Windows, NTFS has no such traverse leak by default (the "bypass traverse checking" right); on macOS see F-6.

### F-4 (medium). Files written by the app user may lock the person out, and git refuses the folder (P-10)

- New files the app user creates belong to the app user. Unless the folder has **default ACLs** for both accounts (`setfacl -d -m u:ai-nexus:rwX,u:<person>:rwX`), the person may not be able to change or delete them, and the ACL mask can silently cut rights. Q-019's grant must set both the ACL and the default ACL, recursively, and removing the folder must take both away.
- Since git 2.35.2, git refuses to work in a repository owned by another user ("dubious ownership") unless `safe.directory` lists it. The app user's git config lists each granted folder by its exact path, never `*`. With F-1's own clone this mostly goes away.

### F-5 (medium). Sign-ins in the person's profile (P-9, P-11, Q-021)

- The OS secret stores are per login and need the person's session (KWallet and GNOME Keyring through Secret Service on the session D-Bus). A system user has no session bus, so the `keyring` library cannot open a store as the app user. Q-021 A (the person's GUI hands one key to one adapter while the person is logged in) is the only option that keeps P-9 and hard rule 6 without a store of our own. Q-021 B would need the app to keep its own secret store, which is close to rule 6; this review recommends A.
- Plan sign-ins (PR 27): PR 27 already proposes that the app user signs in once per vendor, through the vendor's own window, so the person's `~/.codex`, `~/.claude` and `~/.gemini` are never read. Keep it, with F-2's per-agent `HOME` so each sign-in is visible to its own agent only. Most of these tools keep the sign-in in a plain file when no keyring is reachable, so the per-agent `HOME` must not be readable by the other agents' sandboxes.
- The desktop apps that run as the person (Claude desktop, Codex app, Antigravity app) talk to the app's MCP server. That local channel must check the caller's OS user (`SO_PEERCRED` on Linux, named-pipe client identity on Windows, `getpeereid` on macOS) and accept only the person's login and the core.

### F-6 (medium). macOS privacy folders block the app user (P-10)

macOS TCC protects Desktop, Documents, Downloads, iCloud Drive and removable volumes. A launchd daemon under another user usually cannot read them even with a file ACL; the known workaround is Full Disk Access for the daemon's binary, which is far more than one folder. **Proposal:** on macOS, suggest project folders outside the protected places (for example `~/Projects`), and if the person picks a protected one, say so in plain words and offer to move or copy it rather than ask for Full Disk Access. macOS is last in D-008, so this can wait, but P-10's macOS line should mention it.

### F-7 (medium). The core service itself needs OS hardening (P-10)

The systemd unit for the core should switch on the protections systemd already has, so a bug in the core is contained too: `NoNewPrivileges=yes`, `ProtectSystem=strict` with `StateDirectory=ai-nexus`, `ProtectHome=tmpfs` (F-3), `PrivateTmp=yes`, `PrivateDevices=yes`, `CapabilityBoundingSet=` (empty), `RestrictSUIDSGID=yes`, `RestrictNamespaces=` limited to what bubblewrap needs (user, mount, pid, net), `SystemCallArchitectures=native`, `LockPersonality=yes`, `IPAddressDeny=any` with `IPAddressAllow=localhost` plus the proxy's outward path (section 4). `systemd-analyze security ai-nexus.service` gives a score to keep in CI once the unit exists. Note: bubblewrap needs user namespaces; some distributions limit them (for example Ubuntu's AppArmor rule since 24.04), so the package needs the matching profile.

### F-8 (low). Packaging: Flatpak cannot create a system user

P-10 needs `systemd-sysusers` and a system service, which a Flatpak cannot install. So on Linux the core ships as a native package (deb, rpm, Arch), and only the GUI could be a Flatpak. Worth deciding before M1 packaging, not now.

### F-9 (low). Approvals must be bound to the exact action

"Ask first" (P-13) and "asked first" (D-016) approve one concrete action. The broker hashes what it showed (tool, arguments, paths, command line) and runs only that; if the agent changes anything, it is a new request. Approvals come only from the GUI in the person's session (F-5's caller check); no message, file or agent output can approve (hard rule 12).

## 3. How agents get elevated actions safely

The agent's side never holds an admin right, `sudo`, membership in `wheel`, `libvirt` or `docker`, or a polkit rule that says "yes" without a password. Those groups are as strong as root.

1. **The agent asks.** It calls a broker tool (`request_permission`), naming the grid row and the exact action, and why. The request shows in the GUI like any "Ask first".
2. **The person decides, with a lifetime.** Each grant has a scope chosen in the GUI: **once**, **for this task**, **until a time** (for example 1 hour), or **always for this project** (which changes the grid itself). Default is once. Expired grants are removed by the broker; a grant that changed the OS (an ACL) is also undone by a timer, so the OS layer follows. The grid shows every live grant with its end time and a "take back now" button.
3. **Admin-level actions go through one small privileged helper** with a fixed list of typed actions, never a generic "run this as root": add or remove a project folder's ACL and bind mount (Q-019), create or remove the app user (install, Q-022), nothing else at first. Each new action is a human gate (AGENTS.md 3.2).
   - **Linux:** the helper is a D-Bus system service with one polkit action per entry (for example `org.ainexus.folder.grant`), each set to `auth_admin` (password every time, not `auth_admin_keep`). KDE and GNOME show their own polkit prompt, so the app never sees the password.
   - **Windows:** the helper is a method on the AI-Nexus service that runs only after a UAC consent from the person's session; the agents' tokens never get the administrators group.
   - **macOS:** a privileged helper registered with `SMAppService`, guarded by an authorization right that asks for an admin each time.
4. **Risky work goes to a VM instead of more host rights.** When an agent needs to install packages, run unknown code or use the network freely, the better answer is often D-015: a VM the app user owns (libvirt `qemu:///session`, never `qemu:///system`, which P-10 already says), snapshot first, project folder shared read-only or copied in. This gives "do real things" without widening the host.
5. **Desktop control** (screen, mouse) never runs as the app user. It goes through the desktop's own portals from the GUI process (xdg-desktop-portal ScreenCast and RemoteDesktop on KDE and GNOME), which ask the person every session. Each kind is a new human gate (D-015, 3.2).

## 4. Network

Agents need their vendor's servers and sometimes package registries; they do not need the whole internet. Layer 2 gives each agent run **no direct network**, only a local proxy run by the core, which allows the hosts the agent's adapter needs plus the grid's site list (P-13 "Web pages", "Sending data to an outside service"). This is how Claude Code's and Codex's own sandboxes work. The local model is reached on its local port only. Each new outside host is visible in the GUI; each new provider remains a human gate (hard rule 3).

## 5. Per platform, in D-008 order

| | KDE Plasma and GNOME | Windows | macOS |
|---|---|---|---|
| Layer 1: app user | system user and group `ai-nexus` by `systemd-sysusers`; core as hardened systemd service (F-7) | Windows service under a virtual account (`NT SERVICE\AI-Nexus`) | hidden role account, launchd daemon with `UserName` |
| Folders | ACL on the folder only, default ACLs (F-4), bind mount via `ProtectHome=tmpfs` + `BindPaths` (F-3) | NTFS ACL with inheritance on the folder | ACL (`chmod +a`); TCC folders need care (F-6) |
| Layer 2: per agent | bubblewrap (own `HOME`, PID and network namespaces) + Landlock | restricted token / AppContainer per run; dedicated low-rights users as in Codex's elevated mode | Seatbelt profile per run |
| Elevation | polkit action per helper entry, `auth_admin` | UAC consent to the service's helper method | `SMAppService` helper + authorization right |
| Secrets | person's KWallet / GNOME Keyring via the GUI (Q-021 A) | person's Credential Manager via the GUI | person's Keychain via the GUI |
| Desktop control | xdg-desktop-portal from the GUI | from the GUI process in the person's session | from the GUI; macOS asks for Accessibility and Screen Recording |
| VMs | libvirt `qemu:///session` as the app user | Hyper-V needs admin; open (Q-017) | open (Q-017) |

**Watch:** Windows 11's "agent workspace" (experimental, off by default) gives agents their own standard account and desktop with limited known folders, which is the same idea as D-017 built into the OS. Today it is a Microsoft preview without a public developer API; when one exists, the Windows build could use it instead of its own service account.

## 6. Changes this review suggests to the open pull requests

- **P-10 (PR 25):** add layer 2 (F-2), the bind mount instead of parent ACLs (F-3), default ACLs and `safe.directory` (F-4), the macOS TCC note (F-6), the service hardening list (F-7).
- **P-13 (PR 28):** add layer 2 to the table in section 1; state that "On inside git" means the app's own clone (F-1); add time-limited grants to "Ask first" (section 3.2 above).
- **P-11 (PR 27):** keep the app user's own sign-ins, with a per-agent `HOME` (F-5).
- **THREAT_MODEL:** add rows for F-1 (code planted for the person to run), F-2 (agent reads another agent's sign-in) and F-9 (approval swapped after it was given).

## 7. Questions for the owner

Numbers are handed out by the coordinator when these go into `docs/DECISIONS.md`.

1. **Where do agents edit a git project?** A: in the app's own clone; the person gets the work as a pull request or by fetching, and the person's own checkout is never written (R, closes F-1); B: directly in the person's folder, with every change set shown first.
2. **Should every agent run in its own sandbox inside the app user, even if an agent app then loses a feature** (for example a tool that wants the whole home folder)? A: yes, an agent that cannot run sandboxed is shown as "not supported yet" with the reason (R); B: allow it unsandboxed with a red warning.
3. **How long does a right given through "Ask first" last by default?** A: once; the person can pick "this task", "1 hour" or "always" in the same dialog (R); B: for the current task.

## Sources (checked 2026-12-05)

- Landlock ABI versions and scoping: https://docs.kernel.org/userspace-api/landlock.html
- Claude Code sandbox (bubblewrap on Linux, Seatbelt on macOS, proxy for network): https://code.claude.com/docs/en/sandboxing
- Codex Windows sandbox (restricted token, dedicated sandbox users, firewall rules): https://learn.chatgpt.com/codex/windows/windows-sandbox ; background: https://openai.com/index/building-codex-windows-sandbox/
- Windows agent accounts and agent workspace (experimental): https://learn.microsoft.com/en-us/windows/security/book/operating-system-agentic-security ; https://support.microsoft.com/en-us/windows/ai/ai-features/experimental-agentic-features
- macOS daemons and TCC-protected folders: https://developer.apple.com/forums/thread/132851 ; https://eclecticlight.co/2025/11/08/explainer-permissions-privacy-and-tcc/
- git `safe.directory`: https://code.googlesource.com/git/+/855cfc65aeca5b2458a6bc100eb1280a119fdb87/Documentation/config/safe.txt
- systemd sandboxing options (`ProtectHome=tmpfs`, `BindPaths=`, `systemctl bind`): `systemd.exec(5)` and `systemctl(1)` manual pages
