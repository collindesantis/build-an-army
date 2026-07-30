# AGENTS.md — Build an Army

Canonical agent guide for this repo. `CLAUDE.md` should be a one-line pointer to this file; if
the two ever disagree, this one wins.

Works for any agent in any harness (pi, Claude Code, other). Read this first, then the Required
References below, then do the work.

---

## What this is

Build an Army is a mobile-first idle army lane-shooter tycoon. Soldiers fire down lanes at
targets automatically, earning cash that piles up on collect pads — including while the player
is offline. Buy soldiers → slot them into lanes → collect → upgrade targets and lanes → rebirth
→ repeat.

**It is deliberately not a flagship.** It exists to (1) be a real sandbox for the studio's
apprentice to learn 3D art in, (2) teach the two-person team how launching actually works, and
(3) prove they can finish something. Velocity beats polish. Do not propose delaying launch to
raise quality, and do not add systems — see `LAUNCH-PLAN.md` for the cut line and freeze date.

**Team:** Collin — all code, hand-typed. Ace — all 3D models.

---

## Required references, in reading order

| File | What it is |
|---|---|
| `LAUNCH-PLAN.md` | **Read before touching anything.** Ground truth on what is actually built vs. what the docs claim, the cut line for launch, monetization spec, instrumentation spec, risk register. |
| `README.md` | Concept and feature list. Written in future tense — aspirational in places. |
| `DESIGN.md` | Design intent. **Has known drift from the code** — see LAUNCH-PLAN §1b item 10 for the specific divergences. |
| `maker_output.txt` | Ground truth for the Studio hierarchy (workspace, ReplicatedStorage, StarterGui). Regenerated on demand by running the MAKER script in Studio. **Large — do not preemptively load it.** Reference it only to verify an instance name, path, or part size. |
| `NOTES.md` | Scratch space. You may always write here — todo lists, logic worth keeping. |
| `ROADMAP.md` | **Stale — roughly 95% of its unchecked Phase 1 boxes actually shipped.** Historical, not instructions. Do not plan from it. |

> An older `STUDIO.md` is referenced in some places and does not exist. `maker_output.txt` is the
> Studio hierarchy reference. If you see a doc pointing at `STUDIO.md`, that pointer is stale.

### Rule for all of these
**Where the docs and the code disagree, the code wins.** Several documents here were written
ahead of implementation and never reconciled. Verify against `src/` before relying on any claim,
and report drift you find rather than silently working around it.

---

## Resources outside this repo

The studio's tooling and research live in a separate repo, mounted **read-only** at
`/git/pi-setup-repo`. You can read all of it; you cannot write any of it.

| Path | What it is |
|---|---|
| `kb-v5/lessons-v5.md` | 94 lessons distilled from 183 scouted Roblox games, graded `observed-once` / `pattern` / `law`. **Read its front matter first** — it states the corpus's real limits. Cite lessons by ID (`L-###`) when one drives a decision. |
| `kb-v5/desire-index.md` | Six cross-genre player desires, de-genred. |
| `STUDIO-MCP-HANDOFF.md` | How the Roblox Studio MCP bridge works, how to bring it up, how to troubleshoot it. |
| `CONTAINERIZATION-HANDOFF.md` | Container, mounts, and networking setup. |

Two findings from that knowledge base constrain work in this repo specifically:

- **L-001 — the idle metric trap.** This game's core loop is offline earning, so its CCU and
  average session length will look excellent whether or not anyone is playing. Instrumentation
  must separate active engagement from idle presence or the launch teaches nothing. This is the
  single most important requirement in the plan.
- **L-030 — like ratio is not a health metric.** It tracks game age and genre difficulty, not
  quality or fair monetization; a 2026 launch starts in the high band automatically, and the
  claim that it feeds recommendation ranking was checked and withdrawn. Never use it as a
  success measure or as evidence in a monetization argument.

---

## Filesystem reality — read this before you try to write

Whether you can write to this repo depends on **where the agent was launched**, not on any
fixed path. The rule:

- **Launched from `~/Git/build-an-army`:** this repo IS `/workspace`, and it is writable.
  Work here and commit directly.
- **Launched from `~/Git/pi-setup-repo`:** this repo is a **read-only** mount at
  `/git/build-an-army` (btrfs `ro`). Writes fail with `EROFS`.
- **Launched from `~/Git` itself:** there is no writable mount of this repo at all.

Do not trust any hardcoded path — including the list above. Run
`git rev-parse --show-toplevel` and actually test a write before planning around either.

- **If you cannot write, say so immediately and ask.** Do not silently reroute your work into
  Studio-only changes that end up with no source control. That has already happened once.
- **Escape hatch — `AGENT_GIT_RW=1`.** Launched with this set, the whole `/git` mount is
  writable, for the rare case an agent legitimately needs to write across repos. Ask for it;
  do not assume it is set.

---

## Roblox Studio access

Studio is driven over MCP. For this game the tool namespace is **`Roblox_Studio_A`** —
Studio instance A, "Build an Army!", plugin port 44755. **`Roblox_Studio_B` is a different
game entirely** (a second Studio instance on port 44756) — never touch it from this repo.
The legacy `Roblox_Studio` namespace still routes to instance A, but use the explicit
`Roblox_Studio_A`. Full architecture and troubleshooting:
`/git/pi-setup-repo/STUDIO-MCP-HANDOFF.md`.

Available through it: read and write script sources, run code, insert models, start/stop play
mode, read console output, take screenshots.

Constraints that will bite you:

- **Every tool call is wrapped in a single `ChangeHistoryService` recording**, so calls serialize
  per instance. A long `run_script_in_play_mode` blocks that instance's queue entirely.
- **Studio-side changes are not source control.** Anything created through the plugin exists only
  in the place file until someone syncs it to `src/` and commits. Always state clearly what you
  changed in Studio and what still needs pulling into the repo.
- **Ask before interrupting a running Studio session** — another agent or a human may be using it.
- **`game.Name` lies about identity** — reopened cloud places get sequential names ("Place1",
  "Place2"...) regardless of the titlebar. Confirm the DataModel with `game.PlaceId`
  (Build an Army = 92977154862298) before trusting any answer.
- Screenshots capture a screen region, not a window — with two Studios open you can get the
  wrong game or whatever happens to be on that workspace. Check the `x-window-visible`
  response header before believing a frame.

---

## Project structure

- `src/ReplicatedFirst` — runs immediately as the player loads. Effectively just the load screen.
- `src/ReplicatedStorage` — shared client/server. **`init.luau` is the SETTINGS module**, the
  primary source for anything the code references: new-player defaults, soldier and target
  definitions, prices, boost config. Most tuning happens here.
- `src/ServerScriptService` — all server code.
- `src/StarterPlayerScripts` — all client code, including UI.

All remotes (RemoteEvents, RemoteFunctions, bindables) live in `ReplicatedStorage.Remotes`.
Rojo project: `default.project.json`.

---

## Conventions

- **PascalCase** for variables and functions, always.
- **MODULES in all caps.**
- Prefer reusable functions over deep nesting.
- First line of every script: a short, clear overview of what it does.
- One-line summary above each function; one-line explanation above each critical block.
- Soldiers only ever fire at the target in their own lane.
- Delete temporary tasks when you are finished with them.

## Testing

TestEZ for Luau — https://roblox.github.io/testez/

---

## Working agreements

- Verify against `src/` before trusting any document here, including this one.
- If you find a launch-blocking defect outside your assigned task, report it rather than fixing it
  silently — the cut line is deliberate and the freeze date is real.
- When the knowledge base and the deadline conflict, say so plainly and recommend. Do not split
  the difference quietly.
- Ask before assuming anything about scope already decided in `LAUNCH-PLAN.md`.
