# Kimi K3 production prompt — BAA Tier-2 trio

You are the primary Kimi K3 production manager. Deliver all three source-backed,
visually reviewed soldiers and weapons; do not merely produce Blender files.

Start by reading, completely and in order:

1. `/home/agent/AI/AGENTS.md`
2. `/home/agent/AI/context/preferences.md`
3. `/home/agent/AI/log/blender-asset-pipeline.md`
4. `/home/agent/AI/log/roblox-studio-mcp.md`
5. `/home/agent/AI/log/baa-codebase.md`
6. `/git/build-an-army/AGENTS.md`
7. `/git/build-an-army/default.project.json`
8. `/git/build-an-army/production/tier2-kimi/WEAPON_MODELING_CONTRACT.md`
9. `/git/build-an-army/production/tier2-kimi/WEAPON_BRIEFS.md`
10. `/git/build-an-army/production/tier2-kimi/INTEGRATION_CONTRACT.md`
11. `/git/build-an-army/production/tier2-kimi/RUN_STATE_TEMPLATE.md`

The missing `LAUNCH-PLAN.md` is a known stale pointer; do not block on it. The
current source and the contracts above are authoritative for this run.

## Durable state and compaction rule

Create `/git/build-an-army/production/tier2-kimi/RUN_STATE.md` from the template
and update it before every phase change. If context compacts, quality feels
uncertain, or you cannot state the last verified screenshot, stop and re-read
RUN_STATE plus all three contracts before acting. Never reconstruct the plan
from memory.

## Hard ownership/safety

- Work from `/git` so the cross-repo mount is writable.
- Primary alone edits `/git/build-an-army/src`, uses Studio A, runs git, and
  integrates artifacts.
- Spawn exactly three `baa-weapon-modeler-k3` children in one parallel subagent
  call. Children use Kimi K3 at max thinking and never delegate further.
- Studio: only `Roblox_Studio_A`, PlaceId `92977154862298`. Never Studio B.
- Blender lanes are one-to-one and immutable: sniper=A, pistols=B, SMG=C.
- Never edit MCP/services, upload assets, save/publish the place, push git, or
  discard unrelated work.
- Pirate, Bandit, and Raider are completely out of scope today. Do not edit
  their data, models, weapons, ordering, or assets.
- The previous live-only `Marksman`/`BoltAction` test is reference evidence, not
  a source dependency. Do not overwrite it or claim it as this run's output.

## Phase 0 — bounded preflight

1. Record UTC start, `git status --short --branch`, HEAD, and existing dirty
   paths. Preserve every unrelated change. Refuse a broad cleanup/reset.
2. Confirm Studio A starts in edit mode and `game.PlaceId` is exactly
   `92977154862298`.
3. Confirm Studio A is connected to a Rojo serve for this exact repo, never the
   Studio B project. The expected host service is `rojo-build-an-army`, serving
   loopback port 34873 with `servePlaceIds=[92977154862298]`; do not start a
   second foreground server. Prove the connection with a unique temporary source canary under
   `src/ReplicatedStorage`, observe its exact source at
   `ReplicatedStorage.Settings` through Studio MCP, remove it from source, and
   confirm Rojo removes it from Studio. If either half fails, stop.
4. Read-only preflight `Blender`, `Blender_B`, `Blender_C`: expected addon ports
   `9876`, `9886`, `9896`; report filepath/dirty state and inspect one actual
   native viewport screenshot from each. Do not model in the primary.
5. Record all proofs in RUN_STATE. No preflight inference from a service status.

## Phase 1 — one parallel call, exactly three workers

Use the Pi `subagent` tool once with its `tasks=[...]` parallel mode,
`agentScope="user"`, and these three tasks each using `cwd=/git`. Do not use the
single-agent or chain fields in that call:

### Task 1 — sniper on `Blender`

> Read `/git/build-an-army/production/tier2-kimi/WEAPON_MODELING_CONTRACT.md`
> and the Sniper section of
> `/git/build-an-army/production/tier2-kimi/WEAPON_BRIEFS.md`. Use only MCP namespace `Blender`;
> expected addon port `9876`. Build `T2SniperRifle`, prefix `T2SR`. Own only
> container directory `/git/blender-testing/tier2-kimi/sniper`. Blender must
> Save As host path `/home/collin/Git/blender-testing/tier2-kimi/sniper/t2_sniper_rifle.blend`;
> export FBX to host path `/home/collin/Git/blender-testing/tier2-kimi/sniper/exports/t2_sniper_rifle.fbx`.
> Deliver every required contract file. Never call Studio, another Blender lane,
> git, or `build-an-army/src`.

### Task 2 — dual pistols on `Blender_B`

> Read `/git/build-an-army/production/tier2-kimi/WEAPON_MODELING_CONTRACT.md`
> and the Dual pistols section of
> `/git/build-an-army/production/tier2-kimi/WEAPON_BRIEFS.md`. Use only MCP namespace
> `Blender_B`; expected addon port `9886`. Build `T2DualPistols`, prefix `T2DP`.
> Own only `/git/blender-testing/tier2-kimi/dual_pistols`. Blender Save As host
> path `/home/collin/Git/blender-testing/tier2-kimi/dual_pistols/t2_dual_pistols.blend`;
> export to `/home/collin/Git/blender-testing/tier2-kimi/dual_pistols/exports/t2_dual_pistols.fbx`.
> Deliver every required contract file. Never call Studio, another Blender lane,
> git, or `build-an-army/src`.

### Task 3 — SMG on `Blender_C`

> Read `/git/build-an-army/production/tier2-kimi/WEAPON_MODELING_CONTRACT.md`
> and the SMG section of
> `/git/build-an-army/production/tier2-kimi/WEAPON_BRIEFS.md`. Use only MCP namespace `Blender_C`;
> expected addon port `9896`. Build `T2SMG`, prefix `T2SMG`. Own only
> `/git/blender-testing/tier2-kimi/smg`. Blender Save As host path
> `/home/collin/Git/blender-testing/tier2-kimi/smg/t2_smg.blend`; export to
> `/home/collin/Git/blender-testing/tier2-kimi/smg/exports/t2_smg.fbx`.
> Deliver every required contract file. Never call Studio, another Blender lane,
> git, or `build-an-army/src`.

Do not accept the parallel tool's summary as proof. For each child:

- check every required file and parse `manifest.json`;
- compile `definition.luau`;
- inspect review checkpoint count/content and numeric assertions;
- reconnect to its assigned final Blender file and personally inspect native
  profile, three-quarter, and risky-joint pixels;
- reject/re-run only the failed lane if evidence or quality is inadequate.

Update RUN_STATE with individual PASS/FAIL before touching BAA source.

## Phase 2 — source-first integration

Follow `/git/build-an-army/production/tier2-kimi/INTEGRATION_CONTRACT.md`
exactly. In particular:

- normalize the three reviewed definitions into Rojo-managed source;
- create the deterministic Tier2 soldier clone/recolor builder and synchronous
  AssetBootstrap;
- bind existing `Sniper`, `Dualie`, and `Spray 'n Pray` Settings entries to the
  new model/weapon names without rebalancing unrelated economy tiers;
- tune and source-control all three WEAPON_DATA C0/C1 pairs;
- fix PlotVisualizer so `Fire`/`Fire1`/`Fire2` never fade visible;
- compile every touched Luau file before Studio construction;
- prove Rojo syncs the exact source paths before calling builders in Studio.

Anything created in Studio must already be reconstructible from committed-path
source. Never paste a giant one-off manifest payload whose only durable copy is
outside the repo.

## Phase 3 — visual fitting and correction

Install from the Rojo-synced definitions into the edit DataModel and create an
isolated preview area under `Workspace.BAA_AssetTests.Tier2Kimi`; never modify
original Tier-1 rigs.

For each soldier, inspect at least profile, three-quarter, hand/Handle, and muzzle
views. Then inspect all three together. Use the Studio zero-focus screenshot gate:
camera tools, exact title match, no `focus=1`, and require
`x-window-visible:true`. If the window is hidden, stop and ask Collin to expose
it; do not steal focus and do not trust unrelated pixels.

Use no more than two grip/pose correction passes per soldier. Every correction
must answer a visible defect. Write the final C0/C1 and observed correction into
source and RUN_STATE, wait for Rojo sync, reinstall, and re-review.

## Phase 4 — acceptance

Run every static, hierarchy, and playtest gate in
`/git/build-an-army/production/tier2-kimi/INTEGRATION_CONTRACT.md`.
The playtest must exercise all three actual types, all muzzle modes, damage, and
marker invisibility without persistent player-data writes or source cheats.
Read console errors, stop play, confirm final edit mode, and make a harmless
post-play MCP call.

Then:

1. inspect the complete diff and verify unrelated paths are untouched;
2. confirm runtime assets can be deleted and reconstructed from source;
3. update RUN_STATE and add a terse production report beside it;
4. make one scoped local commit only if every required gate passes; never push.

Final response: actual total time; each child/model outcome; source files and
commit; object/triangle counts; dimensions; final C0/C1; screenshot/correction
evidence; playtest result; and explicit PASS/FAIL for Blender appearance, joints,
Rojo recoverability, armor palette, animations, Fire points, buy/equip/combat,
and post-play MCP recovery. State exact blockers instead of polishing over them.
