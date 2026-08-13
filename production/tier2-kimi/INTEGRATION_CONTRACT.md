# Source-first Rojo integration contract

The primary Kimi agent owns all BAA source, Studio, integration, tests, and git.
Weapon workers never do.

## Fixed target mapping

The latest production brief and the existing shop identities line up as follows:

| Soldier data key | Base rig to clone | Production model | Weapon | Behavior |
|---|---|---|---|---|
| `Sniper` | `Grunt` | `Sniper` | `T2SniperRifle` | `Automatic` (one shot/cycle) |
| `Dualie` | `Shotgunner` | `Dualie` | `T2DualPistols` | `Dual` |
| `Spray 'n Pray` | `Heavy` | `SprayNPray` | `T2SMG` | `Burst` |

This is visual-production wave Tier 2. The current Settings file calls all six
early shop soldiers Tier 1 and separately calls Pirate/Bandit/Raider Tier 2.
Do not renumber those economy fields or repurpose Pirate/Bandit/Raider during
this test. Record the taxonomy drift for Collin instead.

Existing price, rarity, sell value, product ID, fire timing, damage, bullet
speed, and shop order for the three named soldiers are the starting economy
contract. They already have distinct stats. Change only what is required to
bind the new models/weapons unless a failing test proves another adjustment is
necessary; report any proposed tuning rather than silently rebalancing.

## Armor derivation

Clone the complete assigned R6 base rig. Do not remodel armor. Preserve rig
parts, PrimaryPart, Motor6D C0/C1, AnimationController/Animator, skin, uniform,
black straps/boots, and Heavy's belt. Remove any direct child named `Backpack`
recursively even though the current three production bases do not have one.

Deterministic palette replacement on cloned armor/insignia:

- T1 light blue `72,157,236` -> dark blue `31,75,143` (`#1F4B8F`).
- T1 patch blue `63,139,206` -> dark blue `31,75,143`.
- T1 white `248,248,248` -> yellow `245,197,66` (`#F5C542`).

Do not recolor skin, brown torso, dark trousers, black boots/straps, red NHR
control parts, or Heavy ammunition. Use exact RGB equality from the audited live
models; do not fuzzy-recolor unrelated parts.

Each target gets an Animation named exactly `<WeaponName>Idle`, because
`PlotVisualizer.EquipWeapon` waits for that name. Reusing an existing AnimationId
is allowed, but the primary must visually fit the actual weapon and record final
`WEAPON_DATA` C0/C1. Do not create/upload a public animation asset.

## Rojo topology: current source wins

Current `default.project.json` maps:

```text
src/ReplicatedStorage     -> ReplicatedStorage.Settings
src/ServerScriptService   -> ServerScriptService.Server
src/StarterPlayerScripts  -> StarterPlayerScripts.Client
```

The July 30 vault line claiming `ReplicatedStorage.Shared` is stale relative to
the current checked-in project and repo guide. Do not create `Shared.Shared` or
change the mapping during this run.

`ReplicatedStorage.Types` is not Rojo-managed. Therefore a Studio-only model is
not acceptable source. Integrate through deterministic, Rojo-synced builders:

```text
src/ReplicatedStorage/AssetDefinitions/Weapons/T2SniperRifle.luau
src/ReplicatedStorage/AssetDefinitions/Weapons/T2DualPistols.luau
src/ReplicatedStorage/AssetDefinitions/Weapons/T2SMG.luau
src/ReplicatedStorage/AssetDefinitions/Soldiers/Tier2Soldiers.luau
src/ServerScriptService/AssetBootstrap.luau
```

The primary may normalize worker `definition.luau` files into those paths. It
must review every line first. ReplicatedStorage modules are pure on require.
`AssetBootstrap.InstallAll()` is synchronous and is called near the top of
`init.server.luau`, before player wiring and before any model can be requested.

Builder/install rules:

- Build new models unparented, validate them, then atomically replace the named
  runtime asset. Never destroy the last good asset before the replacement passes.
- Re-running `InstallAll()` yields the same hierarchy/counts and no duplicates.
- Weapon models satisfy every contract in `WEAPON_MODELING_CONTRACT.md`.
- Soldier models clone only the three audited bases and make the deterministic
  palette/animation changes above.
- Production runtime holds default weapon assemblies only. Attachment variants
  remain reconstructible in source/artifacts unless gameplay uses them.
- No HTTP, DataStore, external asset import, or source mutation at runtime.

## Required Settings/client edits

Update the three existing SOLDIER_DATA entries to the model/weapon mapping above.
Keep their firing behavior types (`Automatic`, `Dual`, `Burst`) unless a test
shows the implementation contract is wrong. Add `WEAPON_DATA` C0/C1 for all
three new weapon names.

Fix the existing invisible-muzzle regression in source: `EquipWeapon` currently
adds every direct weapon child to the two-second transparency tween, which makes
`Fire`, `Fire1`, and `Fire2` visible. Marker parts must remain `Transparency=1`
and must never enter the regeneration tween; visible weapon parts still fade in.

For dual pistols, `RewardLoop`/`PlotVisualizer` require `Fire1` and `Fire2` and
alternate them. Single weapons require `Fire`. Validate these exact names before
playtest.

## Source-first order of operations

1. Confirm worktree baseline; preserve unrelated changes.
2. Confirm Studio A edit mode and PlaceId `92977154862298`.
3. Confirm persistent service `rojo-build-an-army` is serving this exact
   repo/project on loopback port 34873 and Studio A is connected. The project
   PlaceId allowlist must be `[92977154862298]`. Never start a competing Rojo
   process or click a generic Connect target that could be Studio B's project.
4. Spawn all three Blender workers in one parallel subagent call.
5. Independently inspect their final Blender pixels and package outputs; reject
   any child that merely claims review.
6. Write/compile all source definitions and bootstrap changes in the repo first.
7. Prove Rojo synced the exact new ModuleScript paths/source into Studio A.
8. Only then call the synced builders through Studio MCP to construct edit-mode
   preview/runtime assets. Nothing may exist solely as an MCP payload.
9. Fit C0/C1, update source, wait for Rojo sync, then re-install/review.
10. Run static assertions, edit-mode hierarchy audits, and a bounded playtest.
11. Review diffs, create one local scoped commit only after acceptance. Never push,
    save the place, or publish.

## Studio visual gate without focus theft

Blender screenshots use native `get_viewport_screenshot`; Studio does not.

For Studio:

1. Use `camera_set` to frame the exact preview.
2. Query authenticated `/windows` and select the exact BAA Studio title.
3. Request `/screenshot?scale=...&match=Build%20an%20Army` with no `focus=1`.
4. Require response header `x-window-visible:true` and verify class/title.
5. If false, stop and ask Collin to expose Studio on a visible workspace/monitor.

`match=` selects geometry but cannot render a hidden Hyprland workspace. Never
trust pixels returned with `x-window-visible:false`, and never change focus.

Required Studio review views for each soldier: full right profile, three-quarter,
hand/Handle close-up, muzzle marker proof. Also review the three soldiers together
for palette consistency. Record a visible defect and bounded correction decision
for each model; no success based only on instance counts.

## Acceptance tests

Static/source:

- Compile every touched `.luau` with
  `/git/wildfarm/tools/bin/luau-compile --null <file>`.
- Verify no unrelated diff, no duplicate Settings keys, and all three soldiers
  remain in SHOP_ORDER/RATING_ORDER.
- Verify every builder is pure on require and idempotent on install.

Edit-mode hierarchy:

- Three weapon and three soldier models exist under the exact Types folders.
- Weapon direct children are all BaseParts; Handle/PrimaryPart/fire markers,
  weld placement, physics, counts, bounds, and marker transparency pass.
- Soldier bases, palettes, no-Backpack rule, PrimaryPart, Motor6Ds, Animator,
  animation names, and WEAPON_DATA references pass.
- Manifest counts exactly match installed default models.

Playtest:

- Begin in edit mode; start and stop with `start_stop_play`.
- Exercise all three types without writing persistent player data. Use temporary
  test-only runtime injection if shop stock/credits would make a deterministic
  test impossible; never put a cheat in source.
- Confirm equip/spawn, idle pose, single/dual/burst muzzle selection, bullet origin,
  target damage loop, and no visible marker.
- Read console output and treat new infinite yields/errors as failure.
- Stop play and make one harmless post-play MCP call to prove recovery.

Finish only when repo source can reconstruct every new production object after a
fresh server start. Live-place-only success is FAIL.
