# Third-party code and dependencies

Every direct dependency, with its licence, why it is needed, and who approved it (a human gate). Indirect and test-only dependencies must stay within the licence allowlist below, which CI enforces.

## Licence allowlist
**[proposal]** Licences compatible with GPL-3.0: MIT, BSD-2-Clause, BSD-3-Clause, Apache-2.0, ISC, Zlib, MPL-2.0, LGPL-2.1-or-later, LGPL-3.0, GPL-3.0. Waits for the owner (Q-014).

## Direct dependencies
Approved by the owner, not yet in the build: each enters it with the first Rust code (after Q-014), with its version pinned then. Credits for each are in `CREDITS.md`.

| Name | Version | Licence | Why | Approved (Q-n / D-n) |
|---|---|---|---|---|
| genai ([repo](https://github.com/jeremychone/rust-genai)) | 0.7.7 checked on 2026-12-05; pin when added | MIT OR Apache-2.0 | One library for local runners and cloud model APIs, with token counts (P-12). Pre-1.0 and mostly one maintainer, so it sits behind one small internal interface | Q-025, D-019 (owner, 2026-12-05) |

## Code adapted from other projects
None yet.

| File | Origin | Licence | Copyright | Approved |
|---|---|---|---|---|
