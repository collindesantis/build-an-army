# Tier-2 Kimi run state

Re-read this file, `PRIMARY_PROMPT.md`, `WEAPON_MODELING_CONTRACT.md`,
`WEAPON_BRIEFS.md`, and `INTEGRATION_CONTRACT.md` after any context compaction.
Update this file before changing phases.

- Phase: 4 COMPLETE — COMMITTED 458aa45 (scoped, local, never pushed). RUN CLOSED.
- UTC started: 2026-08-13T17:54:32Z
- Current commit/worktree baseline: HEAD 125356fc8642e8a34cda906ef0fbd78ab4bf52a6 on main (ahead of origin 7).
  Pre-existing dirty paths, ALL PRESERVED (Grok Marksman/BoltAction recovery + Rojo mapping from 2026-08-13):
  `M AGENTS.md`, `M default.project.json`, `M src/ReplicatedStorage/init.luau`,
  `M src/StarterPlayerScripts/PlotVisualizer.luau`, `?? deploy/rojo-build-an-army/`, `?? production/tier2-kimi/`
- Studio A PlaceId/mode: PlaceId 92977154862298 exact, mode `stop` (edit). Verified 2026-08-13T17:5xZ via MCP.
- Rojo A project/sync proof: PASS both halves. Canary `src/ReplicatedStorage/KimiCanary_a91f3c.luau`
  appeared live at `ReplicatedStorage.Settings.KimiCanary_a91f3c` (ModuleScript, exact source incl.
  marker `KIMI_CANARY_2026-08-13T17Z_a91f3c`), then REMOVED from Studio after source deletion.
  Service `rojo-build-an-army` on loopback 34873, servePlaceIds=[92977154862298]; no second server started.
- Blender A/B/C lane proof: A=port 9876 scene MCP_LANE_A `/home/collin/blender-mcp-scenes/lane-a.blend` clean;
  B=port 9886 scene MCP_LANE_B `lane-b.blend` clean; C=port 9896 scene MCP_LANE_C `lane-c.blend` clean.
  Native viewport screenshot inspected from each lane (real grid/cube/camera/light pixels, all distinct).
- Child tasks: DONE. sniper→Blender/9876, dual_pistols→Blender_B/9886, smg→Blender_C/9896.
- Artifact validation (primary independent, not child summaries):
  * T2SniperRifle PASS — files complete; definition compiles; manifest 123 obj records, family 104
    visible/1248 tris, default 55, dims 7.865x0.695x1.948, mounts 0.0/0.0; review 14 checkpoints,
    pixel-driven correction (trigger guard recolor). Lane A holds assigned .blend clean. My own
    profile/three-quarter/magwell pixels: layered stock, scope, segmented barrel, brass witness, no gaps.
  * T2DualPistols PASS — files complete; definition compiles; manifest 104 objects, default 56,
    dims 2.99x1.84x2.16 (pistol 2.76 each), mounts 0.0/0.0 (data-level, flagged); review 13 checkpoints.
    Lane B holds assigned .blend clean. My pixels: matched pair, slides/sights/guards/yellow accents read.
  * T2SMG PASS — files complete; definition compiles; manifest 111 records, family 93/1116 tris,
    default 53, dims 4.485x0.61x2.523, mounts 0.0/0.0; review 15 checkpoints. Lane C holds assigned
    .blend clean. My pixels: compact receiver, L2 mag w/ witness, yellow selector, magwell overlap clean.
- Source files changed (this run): NEW src/ReplicatedStorage/AssetDefinitions/Weapons/{T2SniperRifle,
  T2DualPistols,T2SMG}.luau (normalized house format; sniper non-default variants un-parked via
  socket-mount deltas, verified numerically), NEW .../Soldiers/Tier2Soldiers.luau (clone/recolor builder),
  NEW src/ServerScriptService/AssetBootstrap.luau (synchronous InstallAll, idempotent, atomic replace),
  EDIT init.server.luau (InstallAll call after requires), EDIT Settings init.luau (Sniper/Dualie/Spray'n'Pray
  bound to new Model/Weapon; WEAPON_DATA +3 entries starting from proven BoltAction C0/C1 pair),
  EDIT PlotVisualizer.luau (marker exclusion generalized to MaterialRole==MARKER, keeps Fire/Fire1/Fire2/Eject hidden).
  Tooling: production/tier2-kimi/normalize_definitions.py. All 40 src luau compile OK.
- Studio staging/install status: Rojo sync PROVEN for all 5 new ModuleScripts (exact paths+lengths).
  Settings live-verified: 3 WEAPON_DATA present, 3 SOLDIER_DATA bindings correct, SHOP_ORDER intact.
- Visual review status: EXTERNAL REVIEW COMPLETE (Codex+Sol Max, hidden-workspace native capture):
  1) Sniper PASS as-built (M4Idle + BoltAction C0/C1). Note: weapon-front is -Z; my cam saw the back.
  2) SprayNPray FAIL with LMGIdle (7.559-stud animated Handle pose; hand-handle sep 8.894 studs) →
     FIXED: Tier2Soldiers IdleId → M4Idle 125656921947478 (sep 1.752 studs, visual PASS).
  3) Dualie left pistol floated → FIXED: LEFT_GUN_DELTA baked into T2DualPistols.luau build (all
     ^T2DP_L_/_L$ parts + Fire2; right pistol/Handle/Fire1/C0/C1 untouched). Verified numerically:
     built Fire2=(3.585,0.877,-1.134) == hand-computed delta transform. Equal 1.752-stud grips.
  GOTCHA recorded: plugin-VM require() cache is stale after Rojo updates module source; InstallAll
  re-ran with cached modules. Busted by instance-replacing the 6 modules (byte-identical source) and
  re-requiring. Reinstall verified: T2SMGIdle=125656921947478, DP 58 parts. Regeneration of
  T2DualPistols.luau via normalize_definitions.py is byte-identical (delta preserved).
- Playtest status: PASS (run_script_in_play_mode, bounded 18.5s server-side, errors=[]):
  neutered Data.Set/Remove session-only (no persistent writes; leave/shutdown paths covered),
  cleared 3 pre-existing actives, injected the 3 types, equipped via real SetSoldierEvent+
  SetSoldierBindable paths (client EquipWeapon ran clean — no console errors/yields),
  combat 0→57 pending, per-lane 19/19/19 (all three types killed). Fire marker names+Transparency=1
  asserted. NOTE: RemoteFunction.OnServerInvoke is write-only — real purchase callback unreachable
  from server test VM; buy path not exercised end-to-end (tooling constraint, not game defect).
  Post-play: mode stop confirmed, POST_PLAY_OK 92977154862298, console clean.
  Reconstruction proof: deleted all 6 runtime assets in edit mode, InstallAll rebuilt from source
  alone (56/58/55, bases, Fire2 delta, M4Idle). Idempotency: two InstallAll runs identical.
  Purity: require creates 0 instances. Diff reviewed: only intended paths; Grok recovery intact.
- Last known-good checkpoint: commit 458aa45 on main (ahead 8). Remaining dirty as found:
  AGENTS.md, default.project.json, deploy/ (pre-existing Rojo-parity work, preserved).
- Open defects/blockers: none. Visibility blocker resolved externally.
- Next exact action: none for this correction. Real PlotVisualizer gameplay pixels
  passed for all three. See PRODUCTION_REPORT.md. Never call a disposable preview
  a final visual PASS.

## 2026-08-13 — Codex salvage after user visual rejection

User review overruled the earlier PASS: all three weapons were visibly misoriented,
the soldiers reused legacy idle assets instead of owning animations, the dual pair
was one rigid Handle assembly, and SprayNPray still carried Heavy's ammo belt.

Salvage result:

- replaced the shared BoltAction grip with three independently solved/reviewed grips;
- split T2DualPistols into `Handle`/`LeftHandle` assemblies (28 welds each) and
  attached `LeftHandle` to `Left Arm` through `LeftGrip`;
- removed the old baked `LEFT_GUN_DELTA` workaround;
- added three source-built, looping, 3-keyframe idles (Sniper 2.8s, Dualie 2.1s,
  SprayNPray 1.7s), with no animated `Handle` Pose and no public upload;
- removed `Belt` only from the SprayNPray clone;
- native hidden-workspace front review passed for all three. Client runtime canary
  then returned `PASS_ALL_3`: full-weight custom tracks, both dual grips, forward
  muzzle dots >0.9999, invisible markers, and no belt;
- bounded no-write combat smoke passed with pending cash 0→57, lanes 19/19/19,
  and `errors=[]`;
- all temporary canary/no-write source was removed. Delete/rebuild from source and
  a second InstallAll produced the identical snapshot `56/58/55` parts and
  `3/3/3` keyframes. Final Studio mode is `stop`; PlaceId remained 92977154862298.

Rojo/plugin cache note: Settings and PlotVisualizer updated normally, but three
already-required ModuleScripts retained stale source. Following the documented
recovery, their instances were atomically replaced with byte-identical repository
source after equality checks. No save or publish was performed.
