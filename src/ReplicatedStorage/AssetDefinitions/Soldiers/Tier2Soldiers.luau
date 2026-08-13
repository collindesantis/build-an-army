--!strict
-- Tier2Soldiers — deterministic source-backed Tier-2 clone/recolor + idle builder.
-- Clones the three audited Tier-1 base rigs from ReplicatedStorage.Types.Soldiers,
-- applies the contract palette swap, strips forbidden accessories, and builds the
-- weapon-specific idle animation PlotVisualizer waits for. Pure on require: no
-- Instances until Build* runs.
-- Contract: production/tier2-kimi/INTEGRATION_CONTRACT.md (armor derivation).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Exact-RGB palette replacement on cloned armor/insignia only.
local RECOLOR: { [string]: Color3 } = {
	["72,157,236"] = Color3.fromRGB(31, 75, 143), -- T1 light blue -> dark blue
	["63,139,206"] = Color3.fromRGB(31, 75, 143), -- T1 patch blue -> dark blue
	["248,248,248"] = Color3.fromRGB(245, 197, 66), -- T1 white insignia -> yellow
}

local function KeyOf(color: Color3): string
	return string.format("%d,%d,%d",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5))
end

export type SoldierSpec = {
	Base: string, -- Types.Soldiers rig to clone
	Weapon: string, -- WEAPON_DATA key; idle Animation is named <Weapon>Idle
	IdleId: string, -- safe fallback; the local KeyframeSequence is used in production
}

local SPECS: { [string]: SoldierSpec } = {
	["Sniper"] = {
		Base = "Grunt",
		Weapon = "T2SniperRifle",
		IdleId = "rbxassetid://125656921947478", -- M4Idle
	},
	["Dualie"] = {
		Base = "Shotgunner",
		Weapon = "T2DualPistols",
		IdleId = "rbxassetid://125656921947478", -- M4Idle/DualM4Idle (dual carry)
	},
	["SprayNPray"] = {
		Base = "Heavy",
		Weapon = "T2SMG",
		-- M4Idle is a fallback only. The local SMG sequence deliberately omits the
		-- legacy LMG animation's animated Handle pose, which dislocates this weapon.
		IdleId = "rbxassetid://125656921947478",
	},
}

type FramePose = {
	Root: CFrame,
	RightArm: CFrame,
	LeftArm: CFrame,
	Head: CFrame,
	RightLeg: CFrame,
	LeftLeg: CFrame,
}

type IdleMotion = {
	Duration: number,
	Start: FramePose,
	Peak: FramePose,
}

-- These start poses retain the proven NHR limb placement from the old M4/LMG
-- clips, but never animate a part named Handle. Weapon placement is owned solely
-- by WEAPON_DATA, so animation playback cannot rotate a gun off its grip again.
local M4_RIGHT_ARM = CFrame.new(
	-0.401245, -0.107368, 0.077464,
	0.999935, 0.000042, 0.011418,
	0.011404, 0.046145, -0.998870,
	-0.000569, 0.998935, 0.046142
)
local M4_RIGHT_LEG = CFrame.new(0.040708, 0.076603, 0) * CFrame.Angles(0, 0, math.rad(5))
local M4_LEFT_LEG = CFrame.new(0.005492, 0.062921, 0) * CFrame.Angles(0, 0, math.rad(-5))

local LMG_RIGHT_ARM = CFrame.new(
	-0.051539, -0.095833, 0.553333,
	1, 0, 0,
	0, 0.246782, -0.969071,
	0, 0.969071, 0.246782
)
local LMG_LEFT_ARM = CFrame.new(
	1.186841, -0.401324, -0.992336,
	0.846882, -0.531781, -0.000008,
	0.199345, 0.317479, -0.927075,
	0.493004, 0.785122, 0.374875
)
local LMG_RIGHT_LEG = CFrame.new(
	0.000002, 0.000003, -0.000008,
	0.886733, -0.117209, -0.447176,
	0.171490, 0.981705, 0.082743,
	0.429297, -0.150057, 0.890611
)
local LMG_LEFT_LEG = CFrame.new(
	0.016141, -0.029734, -0.506126,
	0.991381, -0.046412, -0.122515,
	0.041425, 0.998219, -0.042938,
	0.124290, 0.037493, 0.991537
)

-- PlotVisualizer rotates the complete Sniper rig prone. These are T2-specific
-- root-local arm targets converted through the NHR shoulder Motor6D contract:
-- target = shoulder.C0 * pose * shoulder.C1:Inverse(). The arms run downrange,
-- toe inward by 10 degrees, and meet the rifle at the trigger and fore-end.
local SNIPER_RIGHT_ARM = CFrame.new(
	-1.029228, 1.555580, 0.180000,
	0.984808, -0.173648, 0,
	0.173648, 0.984808, 0,
	0, 0, 1
)
local SNIPER_LEFT_ARM = CFrame.new(
	1.029228, 2.005580, 0.180000,
	0.984808, 0.173648, 0,
	-0.173648, 0.984808, 0,
	0, 0, 1
)
local SNIPER_HEAD = CFrame.Angles(math.rad(90), 0, 0)
local SNIPER_RIGHT_LEG = CFrame.Angles(math.rad(8), 0, math.rad(12))
local SNIPER_LEFT_LEG = CFrame.Angles(math.rad(8), 0, math.rad(-12))

local SNIPER_START: FramePose = {
	Root = CFrame.identity,
	RightArm = SNIPER_RIGHT_ARM,
	LeftArm = SNIPER_LEFT_ARM,
	Head = SNIPER_HEAD,
	RightLeg = SNIPER_RIGHT_LEG,
	LeftLeg = SNIPER_LEFT_LEG,
}

-- Mirror the proven forward-pointing M4 right arm so both pistol arms have the
-- same extension and neither crosses the torso.
local DUAL_FORWARD = CFrame.new(0, 0, -0.35)
local DUAL_RIGHT_ARM = DUAL_FORWARD * M4_RIGHT_ARM
local DUAL_LEFT_ARM = DUAL_FORWARD * CFrame.new(0.401245, -0.107368, 0.077464,
	0.999935, -0.000042, -0.011418,
	-0.011404, 0.046145, -0.998870,
	0.000569, 0.998935, 0.046142)

local DUAL_START: FramePose = {
	Root = CFrame.identity,
	RightArm = DUAL_RIGHT_ARM,
	LeftArm = DUAL_LEFT_ARM,
	Head = CFrame.identity,
	RightLeg = M4_RIGHT_LEG,
	LeftLeg = M4_LEFT_LEG,
}

local LMG_START: FramePose = {
	Root = CFrame.identity,
	RightArm = LMG_RIGHT_ARM,
	LeftArm = LMG_LEFT_ARM,
	Head = CFrame.identity,
	RightLeg = LMG_RIGHT_LEG,
	LeftLeg = LMG_LEFT_LEG,
}

local IDLE_MOTIONS: { [string]: IdleMotion } = {
	Sniper = {
		Duration = 2.8,
		Start = SNIPER_START,
		Peak = {
			Root = CFrame.new(0, 0, 0.025),
			RightArm = SNIPER_RIGHT_ARM,
			LeftArm = SNIPER_LEFT_ARM,
			Head = SNIPER_HEAD * CFrame.Angles(0, math.rad(0.6), 0),
			RightLeg = SNIPER_RIGHT_LEG,
			LeftLeg = SNIPER_LEFT_LEG,
		},
	},
	Dualie = {
		Duration = 2.1,
		Start = DUAL_START,
		Peak = {
			Root = CFrame.new(0, 0.018, 0),
			RightArm = DUAL_RIGHT_ARM * CFrame.Angles(math.rad(-1.1), math.rad(0.8), 0),
			LeftArm = DUAL_LEFT_ARM * CFrame.Angles(math.rad(1.1), math.rad(-0.8), 0),
			Head = CFrame.Angles(0, math.rad(0.7), 0),
			RightLeg = M4_RIGHT_LEG * CFrame.Angles(0, 0, math.rad(0.25)),
			LeftLeg = M4_LEFT_LEG * CFrame.Angles(0, 0, math.rad(-0.25)),
		},
	},
	SprayNPray = {
		Duration = 1.7,
		Start = LMG_START,
		Peak = {
			Root = CFrame.new(0, 0.035, 0) * CFrame.Angles(math.rad(0.25), 0, 0),
			RightArm = LMG_RIGHT_ARM * CFrame.Angles(math.rad(0.9), 0, 0),
			LeftArm = LMG_LEFT_ARM * CFrame.Angles(math.rad(-0.75), math.rad(0.35), 0),
			Head = CFrame.Angles(math.rad(-0.45), math.rad(0.45), 0),
			RightLeg = LMG_RIGHT_LEG,
			LeftLeg = LMG_LEFT_LEG,
		},
	},
}

local function AddPose(parent: Instance, name: string, transform: CFrame): Pose
	local pose = Instance.new("Pose")
	pose.Name = name
	pose.CFrame = transform
	pose.Weight = 1
	pose.EasingStyle = Enum.PoseEasingStyle.Cubic
	pose.EasingDirection = Enum.PoseEasingDirection.InOut
	pose.Parent = parent
	return pose
end

local function AddKeyframe(sequence: KeyframeSequence, time: number, name: string, frame: FramePose)
	local keyframe = Instance.new("Keyframe")
	keyframe.Name = name
	keyframe.Time = time
	local root = AddPose(keyframe, "NHRMidsection", frame.Root)
	AddPose(root, "NHRRightArm", frame.RightArm)
	AddPose(root, "NHRLeftArm", frame.LeftArm)
	AddPose(root, "NHRHead", frame.Head)
	AddPose(root, "NHRRightLeg", frame.RightLeg)
	AddPose(root, "NHRLeftLeg", frame.LeftLeg)
	keyframe.Parent = sequence
end

local function BuildIdleSequence(soldierName: string, weaponName: string): KeyframeSequence
	local motion = assert(IDLE_MOTIONS[soldierName], "Tier2Soldiers: idle motion missing for " .. soldierName)
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = weaponName .. "IdleSeq"
	sequence.Loop = true
	sequence.Priority = Enum.AnimationPriority.Idle
	AddKeyframe(sequence, 0, "Rest", motion.Start)
	AddKeyframe(sequence, motion.Duration / 2, "Breathe", motion.Peak)
	AddKeyframe(sequence, motion.Duration, "Loop", motion.Start)
	return sequence
end

-- Builds one Tier-2 soldier unparented. Errors on any contract violation so
-- AssetBootstrap never replaces a good runtime asset with a broken clone.
local function BuildSoldier(name: string): Model
	local spec = SPECS[name]
	assert(spec, "Tier2Soldiers: unknown soldier " .. tostring(name))

	local soldiersFolder = ReplicatedStorage:FindFirstChild("Types")
		and ReplicatedStorage.Types:FindFirstChild("Soldiers")
	assert(soldiersFolder, "Tier2Soldiers: ReplicatedStorage.Types.Soldiers missing")
	local base = soldiersFolder:FindFirstChild(spec.Base)
	assert(base, "Tier2Soldiers: base rig missing: " .. spec.Base)

	local model = base:Clone()
	model.Name = name

	-- Remove forbidden carried equipment from the clone, never from its Tier-1 base.
	while true do
		local bp = model:FindFirstChild("Backpack", true)
		if not bp then break end
		bp:Destroy()
	end
	if name == "SprayNPray" then
		local belt = model:FindFirstChild("Belt")
		if belt then belt:Destroy() end
		assert(not model:FindFirstChild("Belt", true), "Tier2Soldiers: SprayNPray ammo belt survived")
	end

	-- Deterministic palette swap, exact RGB only. Count for validation.
	local recolored = 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local target = RECOLOR[KeyOf(d.Color)]
			if target then
				d.Color = target
				recolored += 1
			end
		end
	end
	assert(recolored >= 5, "Tier2Soldiers: suspiciously few recolors on " .. name .. ": " .. recolored)

	-- Keep a fallback Animation for LoadAnimation, then install the local, upload-free
	-- KeyframeSequence that PlotVisualizer registers immediately before playback.
	local anims = model:FindFirstChild("Animations")
	assert(anims, "Tier2Soldiers: Animations folder missing on " .. name)
	local idleName = spec.Weapon .. "Idle"
	local idle = anims:FindFirstChild(idleName)
	if not idle then idle = Instance.new("Animation") end
	assert(idle:IsA("Animation"), "Tier2Soldiers: " .. idleName .. " is not an Animation")
	idle.Name = idleName
	idle.AnimationId = spec.IdleId
	idle.Parent = anims
	local oldSequence = anims:FindFirstChild(spec.Weapon .. "IdleSeq")
	if oldSequence then oldSequence:Destroy() end
	BuildIdleSequence(name, spec.Weapon).Parent = anims

	-- Rig integrity assertions (preserve Motor6Ds, Animator, PrimaryPart as cloned).
	assert(model.PrimaryPart, "Tier2Soldiers: PrimaryPart missing on " .. name)
	assert(model:FindFirstChild("Right Arm"), "Tier2Soldiers: Right Arm missing on " .. name)
	local ac = model:FindFirstChild("AnimationController")
	assert(ac and ac:FindFirstChildOfClass("Animator"), "Tier2Soldiers: Animator missing on " .. name)
	local motors = 0
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") then motors += 1 end
	end
	assert(motors >= 20, "Tier2Soldiers: Motor6D network incomplete on " .. name .. ": " .. motors)

	model:SetAttribute("Tier2Base", spec.Base)
	model:SetAttribute("Tier2Weapon", spec.Weapon)
	model:SetAttribute("Tier2RecoloredParts", recolored)
	return model
end

return {
	SPECS = SPECS,
	BuildSoldier = BuildSoldier,
}
