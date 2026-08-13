# Tier-2 weapon modeling contract

This contract is the durable memory for each Kimi K3 Blender worker. Re-read it
after any compaction. A good-looking `.blend` alone is not success: the worker
must deliver a reviewed, auditable, native-Part reconstruction package that the
primary agent can integrate through Rojo.

## Timebox and ownership

- Target 30 minutes; hard Blender cutoff 35 minutes. Record UTC start/end.
- At 30 minutes, stop adding decoration and finish audits/packaging.
- Use only the MCP namespace, addon port, weapon, prefix, and output directory
  assigned by the primary agent.
- Never call Studio, edit `build-an-army/src`, run git, or touch another worker's
  files/lane.
- Host Blender sees `~/Git` as `/home/collin/Git`; the agent container sees the
  same tree as `/git`. Use the host path inside `bpy` and the container path for
  shell/file tools.

## Preflight: stop on any failed gate

1. Record `date -u`, `bpy.data.filepath`, `bpy.data.is_dirty`, scene name,
   Blender version, and `bpy.context.scene.blendermcp_port` in `RUN_STATE.md`.
2. The addon port must equal the task's expected port.
3. If the current file is dirty, save it in place before changing files. Never
   discard existing work. If it has no path, save directly to the assigned path.
4. Save As the exact assigned `.blend`, confirm `bpy.data.filepath`, then clear
   only that new file.
5. Call native `get_viewport_screenshot`. Describe the actual pixels in
   `review.md`; an error block or an imagined/default view does not count.

## Shared design language

- Chunky, readable, low-poly BAA weapon; distinctive at soldier-view distance.
- Hard-edged cuboids are primary. Rotated cuboids must form real slopes instead
  of stair-stepped unrotated noise.
- No bevel, subdivision, sculpting, curves, smooth shading, external textures,
  downloaded assets, or generated meshes.
- Use one shared unit-cube mesh for every visible Blender object.
- Object-linked materials only; roughness `0.9`, metallic/emission `0` unless the
  brief explicitly calls for a small metal accent. No null material slots.
- Spend geometry on silhouette, receiver/action, grip, trigger guard, sights,
  magazine, and mechanically legible joints. Avoid tiny decorative confetti.
- `1 Blender unit = 1 Roblox stud`.
- Muzzle points `+X`; up is `+Z`; weapon right side faces `-Y`.
- Visible core object is exactly `Handle`, at the right-hand grip/wrist point.
  Set its object origin to the R6 right-hand connection point.

Density targets:

- Base: 32–50 visible objects.
- Each attachment variant: 4–8 visible objects.
- Default assembly: 48–75 visible objects.
- Whole family: at most 140 visible objects and 2,500 triangles.

## Modular contract

Build a base collection plus three linear variants in each family:

- `OPTIC`: L1 iron/minimal, L2 compact, L3 precision/advanced.
- `MAGAZINE`: L1 standard, L2 extended, L3 high-capacity/specialized.
- `MUZZLE`: L1 crown/thread protector, L2 brake/compensator, L3 suppressor.
- `SUPPORT`: L1 minimal loop/guard, L2 hand stop/grip, L3 bipod/advanced brace.

Use the task's prefix in names, e.g. `<PREFIX>_OPTIC_L1_*`. The base owns these
Empties: `SOCKET_OPTIC`, `SOCKET_MAGAZINE`, `SOCKET_MUZZLE`,
`SOCKET_SUPPORT`. Every variant owns the matching `MOUNT_<FAMILY>_L<n>` Empty
at its real mating face. Author variant geometry in socket-local space. Swapping
must be an exact transform copy with no hand offsets.

Also add an `EJECT` Empty where appropriate. A manually cycled weapon may add a
named action pivot. The brief defines whether the production muzzle markers are
`Fire` or `Fire1`/`Fire2`.

Two connection problems are audited separately:

1. Socket and mount transforms must match exactly.
2. Visible pieces must share a face or intentionally overlap by roughly 25–40%
   of the thinner piece after rotation.

Do not use nearest-corner distance as a joint test. Use socket depth, oriented
box/SAT intersection, and close-joint screenshots. Audit each module when it is
built; do not defer all joint repair until the end.

## Transaction and save discipline

- One collection/module per `execute_blender_code` call.
- Track exactly what the call creates. On exception, delete only that call's
  partial output and re-raise.
- Save after base, after each of the 12 variants, after corrections, and after
  final assembly.
- Update `RUN_STATE.md` after every phase with completed modules, filepath,
  last good save, next action, and unresolved defects.

## Mandatory visual loop

At least 12 successful native screenshots are required. Every checkpoint gets a
timestamped `review.md` entry containing view, what is visibly present, strongest
defect, and correction/accept decision.

Required checkpoints:

1. preflight pixels;
2. base exact right-side profile;
3. base three-quarter;
4. base top;
5. receiver/grip/trigger close joint view;
6. base after correction pass;
7. all three optic variants, readable in one framed lineup;
8. all three magazine variants;
9. all three muzzle variants;
10. all three support variants;
11. L1 default assembly, three-quarter;
12. final whole-weapon profile plus closest risky joint.

Use at most two correction passes on the base and one per attachment. At least
one base correction pass must respond to an observed pixel-level issue. If a
module lineup is unreadable, reframe it; do not count it.

## Numeric audit

Before packaging, record and assert:

- visible objects and triangles per collection and total;
- final default dimensions and brief-specific bounds;
- every visible object shares the unit-cube mesh;
- object-linked non-null material on every visible object;
- no unapplied scale and no accidental duplicate names;
- oriented-box overlap for intended visible joints;
- socket/mount positional and rotational error for all 12 variants;
- no floating geometry;
- `Handle` origin and muzzle marker locations;
- one exact L1 default selected per family.

Maximum socket/mount positional error is `1e-5` studs; maximum angular error is
`1e-4` degrees.

## Required package

The assigned directory must contain:

- `<weapon>.blend` (saved by host Blender at its assigned host path);
- `exports/<weapon>.fbx` (archival/import fallback);
- `manifest.json`;
- `definition.luau`;
- `review.md`;
- `RUN_STATE.md`;
- `handoff.md`.

The manifest records every object: name, collection/variant, dimensions, full
world and Handle-local transform, shape, color, material role, parent, and flags
for Handle, fire marker, socket, or mount. It also records orientation, palette,
counts, triangles, dimensions, defaults, mount errors, and R6 grip recommendation.

`definition.luau` is a pure-on-require Rojo source module. It may hold `Vector3`,
`CFrame`, `Color3`, and tables, but creates no Instances until a build function is
called. It exports:

```luau
return {
    AssetName = "TaskAssignedName",
    BuildDefault = function(): Model, -- unparented, validated production model
    BuildVariant = function(Name: string): Model?,
    Manifest = { ...small audit summary... },
}
```

`BuildDefault` produces a flat Model compatible with BAA:

- every direct child is a BasePart;
- one visible direct child is `Handle` and is `PrimaryPart`;
- single weapons have `Fire`; dual weapons have `Fire1` and `Fire2`;
- fire markers are tiny and `Transparency=1`;
- WeldConstraints and Roblox Attachments live under `Handle`, never directly
  under the Model;
- every visible part is welded to `Handle`;
- all parts: `Anchored=false`, `CanCollide=false`, `CanTouch=false`,
  `CanQuery=false`, `Massless=true`, smooth surfaces;
- module/material roles survive as Attributes.

Convert Blender coordinates deterministically:

```text
Blender (x, y, z) -> Roblox (x, z, -y)
```

The definition must be reconstructible without the `.blend`, FBX, Studio, or an
external asset ID. Syntax-check it with:

```sh
/git/wildfarm/tools/bin/luau-compile --null definition.luau
```

## Finish gate

`handoff.md` and the final response list actual build time, correction passes,
base/default/total object and triangle counts, dimensions, maximum mount error,
all paths, and PASS/FAIL for appearance, vision evidence, joints, sockets,
definition compile, FBX, manifest completeness, and recoverability.
