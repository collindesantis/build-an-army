# Tier-2 Kimi production line

Prepared 2026-08-13 for one primary Kimi K3 plus three parallel Kimi K3 Blender
workers.

Working mapping uses existing game identities:

- `Sniper` -> new precision rifle on Blender A;
- `Dualie` -> new dual pistols on Blender B;
- `Spray 'n Pray` -> new SMG on Blender C.

Their rigs clone Grunt, Shotgunner, and Heavy respectively; light/patch blue
becomes `#1F4B8F`, white insignia becomes `#F5C542`, and backpacks are removed.
The old Pirate/Bandit/Raider economy tier is deliberately untouched.

Run order:

1. install/verify the Blender and `rojo-build-an-army` runit services with
   `HOST_PREFLIGHT.fish` on the Void host;
2. start Pi from `~/Git` with
   `agent pi --model kimi-coding/k3 --thinking max --name baa-tier2-kimi`;
3. paste `PRIMARY_PROMPT.md`;
4. use `RUN_STATE.md` as the compaction/recovery checkpoint.

The pipeline is source-first: weapon definitions, soldier derivation, settings,
and bootstrap live under Rojo-managed `src/`; Studio is for installation,
visual fitting, and playtest, never the sole copy.

Rojo requires no VS Code or foreground terminal. After Studio A's one-time
connection to `localhost:34873`, agents control synchronized content by editing
source while runit keeps the server alive. `default.project.json` binds loopback,
fixes port 34873, and allows only BAA PlaceId `92977154862298`.

Current animation acceptance supersedes both the original Kimi fitting and the
rejected Grok-pose transfer: Sniper uses a compact T2-specific prone hold and its
rifle's own upright/downrange Handle basis, Dualie moves both arms/pistols forward
0.35 stud, and SprayNPray seats the unchanged-orientation SMG in hand-local space.
All three idles are local three-keyframe sequences; none animates a `Handle`, and
SprayNPray's cloned rig has no ammo belt. The final gate passed through native
captures of the real PlotVisualizer client path; disposable source-built previews
remain intermediate evidence only.
