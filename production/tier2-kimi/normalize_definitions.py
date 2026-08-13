#!/usr/bin/env python3
# Normalize the three tier2-kimi worker definition.luau files into Rojo-managed
# house-format source. Deterministic: all numbers come from the worker files;
# the only math is un-parking sniper variant modules into socket-mounted space.
#
# Sniper parked-module deltas (Roblox coords), from lane-A SOCKET_* minus
# parked MOUNT_* world positions (Blender), converted (x,y,z)->(x,z,-y).
# Verified: MUZZLE_L2 collar (0.25,0.7,5)+(4.02,-0.06,-5)=(4.27,0.64,0) ~ L1 (4.29).
import re, pathlib

ROOT = pathlib.Path("/git/blender-testing/tier2-kimi")
OUT = pathlib.Path("/git/build-an-army/src/ReplicatedStorage/AssetDefinitions/Weapons")
OUT.mkdir(parents=True, exist_ok=True)

SNIPER_DELTAS = {  # module -> (dx, dy, dz) Roblox
    "OPTIC_L1":    ( 0.85,  0.57, -2.2),
    "OPTIC_L3":    (-1.75,  0.57, -2.2),
    "MAGAZINE_L2": ( 0.18, -1.22, -3.5),
    "MAGAZINE_L3": (-0.82, -1.22, -3.5),
    "MUZZLE_L2":   ( 4.02, -0.06, -5.0),
    "MUZZLE_L3":   ( 2.72, -0.06, -5.0),
    "SUPPORT_L2":  ( 1.70, -1.34, -6.6),
    "SUPPORT_L3":  ( 0.80, -1.34, -6.6),
}

def fmt(x: float) -> str:
    s = f"{x:.6f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s

# ---------------- sniper: translate parked modules in place ----------------
def norm_sniper():
    src = (ROOT / "sniper/definition.luau").read_text()
    for mod, (dx, dy, dz) in SNIPER_DELTAS.items():
        # isolate the module block  ["MOD"] = { ... },
        pat = re.compile(r'(\["' + mod + r'"\] = \{)(.*?)(\n\t\},)', re.S)
        m = pat.search(src)
        assert m, mod
        body = m.group(2)
        def fix(mm):
            nums = [float(v) for v in mm.group(1).split(",")]
            assert len(nums) == 12, (mod, nums)
            nums[0] += dx; nums[1] += dy; nums[2] += dz
            return "cf = { " + ", ".join(fmt(v) for v in nums) + " }"
        body2 = re.sub(r'cf = \{ ([^}]+) \}', fix, body)
        src = src[:m.start(2)] + body2 + src[m.end(2):]
    src = src.replace(
        "-- T2SniperRifle (prefix T2SR) — deterministic native-Part rebuild.\n-- Generated from Blender audit dump; reconstructible without .blend/FBX/Studio.",
        "-- T2SniperRifle (prefix T2SR) — deterministic native-Part rebuild.\n-- Normalized into Rojo source from the tier2-kimi lane-A package; variant\n-- modules un-parked into socket-mounted space (see production/tier2-kimi).")
    (OUT / "T2SniperRifle.luau").write_text(src)
    return src.count("{ name =")

# ---------------- dual pistols: restructure to BASE+VARIANTS ----------------
DP_PART = re.compile(
    r'\{n="([^"]+)", s=Vector3\.new\(([^)]+)\), c=Vector3\.new\(([^)]+)\), '
    r'col=Color3\.new\(([^)]+)\), mat="([^"]+)", mod="([^"]+)"\}')

def dp_parse_block(text):
    out = []
    for m in DP_PART.finditer(text):
        n, s, c, col, mat, mod = m.groups()
        out.append(dict(n=n, s=s, c=c, col=col, mat=mat, mod=mod))
    return out

def norm_dp():
    src = (ROOT / "dual_pistols/definition.luau").read_text()
    default_block = re.search(r'local DEFAULT: \{PartSpec\} = \{(.*?)\n\}', src, re.S).group(1)
    variants_block = re.search(r'local VARIANTS: \{\[string\]: \{PartSpec\}\} = \{(.*?)\n\}\n\nlocal function mkPart', src, re.S)
    # FIRE table sits before VARIANTS in the worker file; capture separately
    fire_block = re.search(r'local FIRE = \{(.*?)\n\}', src, re.S).group(1)
    fires = re.findall(r'\{n="(Fire\d)", c=Vector3\.new\(([^)]+)\)\}', fire_block)
    base = [p for p in dp_parse_block(default_block) if p["mod"] == "Base"]
    modules = {}
    for vmod in re.finditer(r'\["([A-Z]+_L\d)"\] = \{(.*?)\n  \}', variants_block.group(1), re.S):
        key, body = vmod.group(1), vmod.group(2)
        canon = key.replace("MAG_", "MAGAZINE_")
        modules[canon] = dp_parse_block(body)
    order = ["OPTIC_L1","OPTIC_L2","OPTIC_L3","MAGAZINE_L1","MAGAZINE_L2","MAGAZINE_L3",
             "MUZZLE_L1","MUZZLE_L2","MUZZLE_L3","SUPPORT_L1","SUPPORT_L2","SUPPORT_L3"]
    assert set(modules) == set(order), modules.keys()

    def rec(p):
        return ('\t\t{ name = "%s", size = { %s }, cf = { %s }, color = { %s }, mat = "%s" },'
                % (p["n"], p["s"], p["c"], p["col"], p["mat"]))
    lines = []
    lines.append("--!strict")
    lines.append("-- T2DualPistols (prefix T2DP) — deterministic native-Part rebuild.")
    lines.append("-- Normalized into Rojo source from the tier2-kimi lane-B package; variants were")
    lines.append("-- exported already socket-mounted. Rotations identity. Handle = right pistol grip.")
    lines.append("")
    lines.append("local Modules: { [string]: { { name: string, size: {number}, cf: {number}, color: {number}, mat: string } } } = {")
    lines.append('\t["BASE"] = {')
    for p in base: lines.append(rec(p))
    lines.append("\t},")
    for key in order:
        lines.append(f'\t["{key}"] = {{')
        for p in modules[key]: lines.append(rec(p))
        lines.append("\t},")
    lines.append("}")
    lines.append("")
    f1 = dict(fires)["Fire1"]; f2 = dict(fires)["Fire2"]
    lines.append(f"local FIRE1_POS = Vector3.new({f1}) -- right pistol muzzle face")
    lines.append(f"local FIRE2_POS = Vector3.new({f2}) -- left pistol muzzle face")
    lines.append("")
    lines.append('local DEFAULTS = { OPTIC = "OPTIC_L1", MAGAZINE = "MAGAZINE_L1", MUZZLE = "MUZZLE_L1", SUPPORT = "SUPPORT_L1" }')
    body = (BUILDER_BODY.replace("__NAME__", "T2DualPistols").replace("__FIRE__", FIREBLOCK_DP)
        .replace("__TOTAL__", "104").replace("__TRIS__", "1248")
        .replace("__DEFPARTS__", "58")  # 56 visible + Fire1 + Fire2
        .replace("__DIMS__", "2.99, 2.16, 1.84"))
    # External-review akimbo correction (Codex 2026-08-13): rigid LEFT_GUN_DELTA applied
    # at build to every left-pistol part (^T2DP_L_ or _L$) and Fire2. Keep in sync with
    # the committed T2DualPistols.luau.
    body = body.replace(
        "\t\tDefaultSize = Vector3.new(2.99, 2.16, 1.84),",
        "\t\tDefaultSize = Vector3.new(2.99, 2.16, 1.84), -- pre-delta authored bounds\n"
        "\t\tLeftGunDelta = true, -- external-review akimbo correction applied at build")
    lines.append(body)
    # inject LEFT_GUN_DELTA constant + build-time transform + Fire2 transform
    text = "\n".join(lines) + "\n"
    delta_block = (
        "\n-- LEFT_GUN_DELTA: rigid correction for the authored left pistol, from the external\n"
        "-- visual review (Codex, 2026-08-13). The authored left pistol floated under the M4\n"
        "-- idle pose; this delta yields equal 1.752-stud grip relationships and the reviewed\n"
        "-- angled-akimbo pose. Applied before welding to every left-pistol part (^T2DP_L_ or\n"
        "-- _L$) and to Fire2. The right pistol, Handle, Fire1, and WEAPON_DATA C0/C1 are\n"
        "-- deliberately untouched.\n"
        "local LEFT_GUN_DELTA = CFrame.new(\n"
        "\t1.138073, 1.002634, 0.642734,\n"
        "\t0.920940, 0.323412, 0.217425,\n"
        "\t-0.327541, 0.944669, -0.017809,\n"
        "\t-0.211155, -0.054815, 0.975914\n"
        ")")
    text = text.replace(
        'local FIRE2_POS = Vector3.new(2.67,0.77,-1.2) -- left pistol muzzle face',
        'local FIRE2_POS = Vector3.new(2.67,0.77,-1.2) -- left pistol muzzle face\n' + delta_block)
    text = text.replace(
        "\t\t\tlocal p = spawnPart(r)\n\t\t\tp:SetAttribute(\"Module\", mod)",
        "\t\t\tlocal p = spawnPart(r)\n"
        "\t\t\tif r.name:match(\"^T2DP_L_\") or r.name:match(\"_L$\") then\n"
        "\t\t\t\tp.CFrame = LEFT_GUN_DELTA * p.CFrame\n"
        "\t\t\tend\n"
        "\t\t\tp:SetAttribute(\"Module\", mod)")
    text = text.replace(
        "\tmarker(\"Fire1\", FIRE1_POS)\n\tmarker(\"Fire2\", FIRE2_POS)",
        "\tmarker(\"Fire1\", FIRE1_POS)\n\tmarker(\"Fire2\", FIRE2_POS, LEFT_GUN_DELTA)")
    path = OUT / "T2DualPistols.luau"
    path.write_text(text)
    return len(base) + sum(len(modules[k]) for k in order)

FIREBLOCK_DP = '''\tlocal function marker(name, pos, xf)
\t\tlocal f = Instance.new("Part")
\t\tf.Name = name
\t\tf.Size = Vector3.new(0.05, 0.05, 0.05)
\t\tf.CFrame = xf and (xf * CFrame.new(pos)) or CFrame.new(pos)
\t\tf.Transparency = 1
\t\tf.Anchored = false
\t\tf.CanCollide = false
\t\tf.CanTouch = false
\t\tf.CanQuery = false
\t\tf.Massless = true
\t\tf:SetAttribute("Module", "BASE")
\t\tf:SetAttribute("MaterialRole", "MARKER")
\t\tf.Parent = model
\t\ttable.insert(parts, f)
\tend
\tmarker("Fire1", FIRE1_POS)
\tmarker("Fire2", FIRE2_POS)'''

FIREBLOCK_SINGLE = '''\tlocal fire = Instance.new("Part")
\tfire.Name = "Fire"
\tfire.Size = Vector3.new(0.05, 0.05, 0.05)
\tfire.CFrame = CFrame.new(FIRE_POS)
\tfire.Transparency = 1
\tfire.Anchored = false
\tfire.CanCollide = false
\tfire.CanTouch = false
\tfire.CanQuery = false
\tfire.Massless = true
\tfire:SetAttribute("Module", "BASE")
\tfire:SetAttribute("MaterialRole", "MARKER")
\tfire.Parent = model
\ttable.insert(parts, fire)'''

# shared build()/BuildDefault/BuildVariant body (sniper house format)
BUILDER_BODY = '''
local function spawnPart(r)
\tlocal p = Instance.new("Part")
\tp.Name = r.name
\tp.Size = Vector3.new(r.size[1], r.size[2], r.size[3])
\tp.CFrame = CFrame.new(table.unpack(r.cf))
\tp.Color = Color3.new(r.color[1], r.color[2], r.color[3])
\tp.Material = Enum.Material.SmoothPlastic
\tp.TopSurface = Enum.SurfaceType.Smooth
\tp.BottomSurface = Enum.SurfaceType.Smooth
\tp.Anchored = false
\tp.CanCollide = false
\tp.CanTouch = false
\tp.CanQuery = false
\tp.Massless = true
\tp:SetAttribute("MaterialRole", r.mat)
\treturn p
end

local function build(moduleNames: { string }): Model
\tlocal model = Instance.new("Model")
\tmodel.Name = "__NAME__"
\tlocal handle: BasePart? = nil
\tlocal parts: { BasePart } = {}
\tfor _, mod in moduleNames do
\t\tfor _, r in Modules[mod] do
\t\t\tlocal p = spawnPart(r)
\t\t\tp:SetAttribute("Module", mod)
\t\t\tp.Parent = model
\t\t\tif r.name == "Handle" then handle = p end
\t\t\ttable.insert(parts, p)
\t\tend
\tend
\tassert(handle, "__NAME__: Handle missing")
__FIRE__
\tmodel.PrimaryPart = handle
\tfor _, p in parts do
\t\tif p ~= handle then
\t\t\tlocal w = Instance.new("WeldConstraint")
\t\t\tw.Part0 = handle
\t\t\tw.Part1 = p
\t\t\tw.Parent = handle
\t\tend
\tend
\treturn model
end

local function BuildDefault(): Model
\treturn build({ "BASE", DEFAULTS.OPTIC, DEFAULTS.MAGAZINE, DEFAULTS.MUZZLE, DEFAULTS.SUPPORT })
end

local function BuildVariant(name: string): Model?
\tlocal fam, lvl = name:match("^(%u+)_(L%d)$")
\tif not fam or not DEFAULTS[fam] then return nil end
\tlocal key = fam .. "_" .. lvl
\tif not Modules[key] then return nil end
\tlocal set = { "BASE" }
\tfor _, f in { "OPTIC", "MAGAZINE", "MUZZLE", "SUPPORT" } do
\t\ttable.insert(set, f == fam and key or DEFAULTS[f])
\tend
\treturn build(set)
end

return {
\tAssetName = "__NAME__",
\tBuildDefault = BuildDefault,
\tBuildVariant = BuildVariant,
\tManifest = {
\t\tTotalVisible = __TOTAL__,
\t\tTotalTriangles = __TRIS__,
\t\tDefaultParts = __DEFPARTS__,
\t\tDefaultSize = Vector3.new(__DIMS__),
\t\tMaxMountErrorStuds = 0,
\t\tDefaults = DEFAULTS,
\t},
}
'''

# ---------------- smg: copy with marker tagging + regex fix ----------------
def norm_smg():
    src = (ROOT / "smg/definition.luau").read_text()
    src = src.replace(
        "-- T2SMG definition. Generated from manifest.json; pure on require (no Instances until Build* called).",
        "-- T2SMG (prefix T2SMG) — deterministic native-Part rebuild.\n-- Normalized into Rojo source from the tier2-kimi lane-C package; variants were\n-- exported already socket-mounted. Eject marker tagged so PlotVisualizer keeps it hidden.")
    # tag Eject marker as MARKER role so the client never fades it visible
    src = src.replace(
        'local eject = mkMarker("Eject", EJECT_POS)',
        'local eject = mkMarker("Eject", EJECT_POS)\n    eject:SetAttribute("Module", "BASE")\n    eject:SetAttribute("MaterialRole", "MARKER")')
    src = src.replace(
        'local fire = mkMarker("Fire", FIRE_BY_MUZZLE[sel.MUZZLE])',
        'local fire = mkMarker("Fire", FIRE_BY_MUZZLE[sel.MUZZLE])\n    fire:SetAttribute("Module", "BASE")\n    fire:SetAttribute("MaterialRole", "MARKER")')
    src = src.replace('local fam, lvl = n:match("^(%u+)_([LU]%d)$")', 'local fam, lvl = n:match("^(%u+)_(L%d)$")')
    (OUT / "T2SMG.luau").write_text(src)
    return src.count('{ name="')

n1 = norm_sniper()
n2 = norm_dp()
n3 = norm_smg()
print("sniper part records:", n1)
print("dual pistols part records:", n2)
print("smg part records:", n3)
