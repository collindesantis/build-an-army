# Tier-2 Kimi production report — 2026-08-13

Wall time: 17:54:32Z → 20:04Z (~2h10m, incl. ~1h20m blocked on the Studio visibility
gate, resolved externally by Codex + Sol Max).

## Delivered

Three reviewed weapons + three reviewed soldiers, source-backed and Rojo-recoverable.

| Model | Weapon | Base rig | Objects (default) | Triangles (family) | Dimensions (studs) |
|---|---|---|---|---|---|
| Sniper | T2SniperRifle | Grunt clone | 55 visible + Fire = 56 | 1,248 | 7.865 × 0.695 × 1.948 |
| Dualie | T2DualPistols | Shotgunner clone | 56 visible + Fire1/Fire2 = 58 | 1,248 | 2.99 × 1.84 × 2.16 (pair) |
| SprayNPray | T2SMG | Heavy clone | 53 visible + Fire + Eject = 55 | 1,116 | 4.485 × 0.61 × 2.523 |

Workers (one parallel call, three `baa-weapon-modeler-k3`, lanes A/B/C = sniper/pistols/SMG):
sniper ~21 min, pistols ~32 min, SMG ~32 min in Blender; all inside the 35-min cutoff.
Correction passes: sniper 1 base + 1 attachment; pistols 1 base; SMG 1 base + 1 attachment.
All 12 socket/mount pairs per weapon: 0.0 studs / 0.0° max error.

Note: the primary's first spawn accidentally included a 4th placeholder task; that
worker correctly refused at the task boundary and touched nothing.

## Primary verification (not child summaries)

- Every required package file present; all three `definition.luau` compile; manifests
  parsed (123/104/111 records); review.md checkpoint counts 14/13/15 with real
  view/defect/decision content.
- Primary personally re-inspected each lane's final `.blend` via native viewport:
  profile, three-quarter, and risky-joint close-ups per weapon. All three PASS.
- Caught and fixed in normalization: the sniper definition baked non-default variant
  modules at parked lineup offsets (`BuildVariant` would scatter parts 2.2–6.6 studs).
  Un-parked with socket−mount deltas from lane A (delta math spot-verified:
  MAGAZINE_L2 TopFeed lands exactly on the L1 feed position).

## Source (all 40 .luau compile)

- NEW `src/ReplicatedStorage/AssetDefinitions/Weapons/{T2SniperRifle,T2DualPistols,T2SMG}.luau`
- NEW `src/ReplicatedStorage/AssetDefinitions/Soldiers/Tier2Soldiers.luau`
- NEW `src/ServerScriptService/AssetBootstrap.luau` (synchronous, idempotent, atomic replace)
- EDIT `src/ServerScriptService/init.server.luau` (InstallAll before player wiring)
- EDIT `src/ReplicatedStorage/init.luau` (3 bindings + 3 WEAPON_DATA; Grok recovery intact)
- EDIT `src/StarterPlayerScripts/PlotVisualizer.luau` (marker exclusion += MaterialRole=="MARKER")
- Tooling: `production/tier2-kimi/normalize_definitions.py` (regeneration byte-identical)

## Final C0/C1 (WEAPON_DATA)

All three start from the proven BoltAction pair and passed visual review unchanged:

```
C0 = CFrame.new(-0.697, -2.093, 0.167) * CFrame.Angles(math.rad(-90), 0, 0)
C1 = CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(0, -0.062, -0.489)
```

Observed corrections from the external visual review (Codex + Sol Max, native
hidden-workspace capture; the primary's zero-focus gate stayed false and was never
trusted or bypassed):

1. Sniper: PASS as built. (Weapon-front is -Z; the primary's staged camera faced the rig's back.)
2. SprayNPray: LMGIdle FAIL (hand↔handle 8.894 studs, weapon off-body) → IdleId switched to
   M4Idle `rbxassetid://125656921947478` (1.752 studs, visual PASS). In `Tier2Soldiers.luau`.
3. Dualie: authored left pistol floated under the M4 pose → `LEFT_GUN_DELTA` baked into
   `T2DualPistols.luau` build for all `^T2DP_L_`/`_L$` parts + Fire2. Verified numerically:
   built Fire2 = (3.585, 0.877, -1.134) equals the hand-computed transform. Equal 1.752-stud
   grips; angled-akimbo pose reviewed PASS. Right pistol/Handle/Fire1/C0/C1 untouched.

## Playtest (bounded, server-side, no persistent writes)

Session-only `Data.Set`/`Data.Remove` neuter (runtime injection; never in source).
Injected the three types (shop stock is a random roll), equipped through the real
`SetSoldierEvent` + `SetSoldierBindable` paths, 18s combat window.

- Pending cash 0 → 57; per-lane 19/19/19 — Sniper (automatic), Dualie (dual,
  server alternates FirePointIndex 1↔2), SprayNPray (burst) all killed targets.
- errors=[] — no client errors, no infinite yields. Post-play console clean.
- Stop confirmed (`stop`), harmless post-play call: `POST_PLAY_OK 92977154862298`.
- Reconstruction: all six runtime assets deleted and rebuilt from source alone.
- RemoteFunction.OnServerInvoke is write-only (Roblox) — the real purchase callback is
  unreachable from the server test VM and client InvokeServer via MCP is forbidden
  (unbounded yield). Buy path not exercised end-to-end; PurchaseSoldier itself was not
  modified by this wave.

## Gates

| Gate | Result |
|---|---|
| Blender appearance (all 3) | PASS (child review + primary pixel re-inspection) |
| Joints / sockets | PASS (SAT OBB, 0.0/0.0 mount error all 36 mounts) |
| Rojo recoverability | PASS (canary, exact-path sync, delete/rebuild proof) |
| Armor palette | PASS (0 stale T1 colors; dark blue ×7, yellow arrows 2/4/6) |
| Animations | PASS (`<Weapon>Idle` present; SprayNPray corrected to M4Idle) |
| Fire points | PASS (Fire / Fire1+Fire2, Transparency=1, never in tween) |
| Buy/equip/combat | equip+combat PASS; buy NOT exercised (write-only callback constraint) |
| Post-play MCP recovery | PASS |

## Commit

One scoped local commit (never pushed). `AGENTS.md`, `default.project.json`, `deploy/`
remain dirty — pre-existing 2026-08-13 Rojo-parity work, deliberately untouched.
`src/ReplicatedStorage/init.luau` and `PlotVisualizer.luau` carry both this wave and the
prior uncommitted Grok Marksman/BoltAction recovery, as noted in the commit message.

## Taxonomy drift (for Collin's decision, per contract)

Settings calls all six early shop soldiers Tier 1 and separately calls Pirate/Bandit/Raider
Tier 2. This wave is *visual-production* Tier 2 (Sniper/Dualie/Spray 'n Pray). Economy
fields were not renumbered; Pirate/Bandit/Raider untouched in every way.

## 2026-08-13 salvage correction

The original visual/animation acceptance above is superseded. User inspection found
all three weapon orientations wrong, no distinct animations, and an unwanted Heavy
ammo belt. Codex rebuilt the integration while preserving the Blender geometry:

- independently reviewed C0s for rifle, dual pistols, and SMG;
- independent left/right pistol weld trees and hand Motor6Ds;
- three local 3-keyframe idle sequences, avoiding public animation uploads and the
  legacy clips' animated-Handle mismatch;
- SprayNPray belt removed at clone time.

Hidden native front captures, live source/build assertions, a client runtime canary,
and bounded no-write combat now pass. Client muzzle dots were all >0.9999; custom
track durations were 2.8/2.1/1.7s; combat produced 19/19/19 pending cash with no
runtime errors. Temporary test code and guards were removed, then all six assets were
deleted and reconstructed twice from source with identical `56/58/55` part and
`3/3/3` keyframe snapshots. No place save/publish or git push occurred.

## 2026-08-13 user-directed animation rework (rejected)

The first salvage fixed the attachment architecture but its poses still failed the
user's in-game review. The following verdict was later rejected because its final
pixel review used disposable source-built clones, not the real plot presentation:

- Sniper now enters the same whole-rig prone spawn branch as Marksman and uses
  Grok's final corrected prone limbs (`LeftArm` translation `-0.60,0.80,0.12`),
  head/leg grounding, and proven BoltAction axis remap.
- Dualie keeps the reviewed right pistol, mirrors the arm extension, and seats the
  second assembly at the matching shoulder-width position. A naive reflected grip
  was rejected in the pixel loop because it reversed the left muzzle; the final
  left grip preserves the right pistol's forward orientation.
- SprayNPray keeps its accepted two-hand orientation and moves the whole weapon
  0.9 stud toward visible screen-right. Its rotation is unchanged.

Exact source-built disposable previews passed true-front and three-quarter review;
Sniper additionally passed top and side views. A fresh play DataModel then loaded
all three custom tracks at `2.8/2.1/1.7` seconds. Runtime sequence poses matched the
new source, both Dualie Motor6D handle errors were zero, no sequence contained an
animated `Handle`, and no SprayNPray belt survived. Live edit assets rebuilt to
`56/58/55` parts and `3/3/3` keyframes.

The runtime canary exposed a stricter cache rule than the first salvage recorded:
replacing only `Tier2Soldiers` is insufficient if an already-required
`AssetBootstrap` closure still holds the old module table. Both ModuleScript
identities must be atomically refreshed from byte-exact repository source before
retesting. This was a Studio cache recovery only; no place save/publish or git push
occurred.

## 2026-08-13 gameplay-frame correction (current acceptance)

User gameplay frames `1786658640_grim.png` and `1786658649_grim.png` overruled the
disposable-preview PASS above. The Sniper's arms were visibly splayed away from
the rifle, and SprayNPray's SMG was offset away from the right hand. The corrected
source now:

- uses a T2-specific compact prone Sniper pose with arms converging on the rifle;
- binds the T2 rifle with its own upright/downrange Handle basis rather than the
  unrelated BoltAction roll;
- moves both Dualie arms and their attached pistol assemblies forward 0.35 stud;
- keeps the accepted SMG rotation but seats its Handle in hand-local space
  (`C0.X = -0.35`, replacing the rejected screen-space `-1.898462`).

The candidate ModuleScript compiled via a fresh Studio `require`. Source-built
previews were used only as an intermediate transform check. Final native captures
then ran through the actual client path (`PlotAssignment` + `SetSoldier` ->
`PlotVisualizer.SetSoldier` -> `EquipWeapon` -> live KeyframeSequence): Sniper is
compact around an upright/downrange rifle, Dualie's forward pistols remain parallel,
and SprayNPray's SMG sits between the hands without changing its accepted rotation.
The play viewport was captured while Studio remained hidden by passing the client's
temporary capture ID back to the Studio plugin after play stopped; no focus change,
place save, or publish occurred.
