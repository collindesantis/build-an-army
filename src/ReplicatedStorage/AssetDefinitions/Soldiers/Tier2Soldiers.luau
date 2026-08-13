--!strict
-- Tier2Soldiers — deterministic Tier-2 (Kimi wave) soldier clone/recolor builder.
-- Clones the three audited Tier-1 base rigs from ReplicatedStorage.Types.Soldiers,
-- applies the contract palette swap, strips any Backpack, and names the weapon idle
-- animation PlotVisualizer waits for. Pure on require: no Instances until Build* runs.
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
	IdleId: string, -- existing audited AnimationId to reuse (no new uploads)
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
		-- M4Idle, not LMGIdle: external visual review (2026-08-13) found LMGIdle's
		-- 7.559-stud animated Handle pose separated hand from handle by 8.894 studs
		-- (weapon off-body); M4Idle closes it to 1.752 studs.
		IdleId = "rbxassetid://125656921947478",
	},
}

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

	-- Remove any direct child named Backpack recursively (current bases have none).
	while true do
		local bp = model:FindFirstChild("Backpack", true)
		if not bp then break end
		bp:Destroy()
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

	-- Weapon idle Animation named exactly <Weapon>Idle (PlotVisualizer WaitForChild).
	local anims = model:FindFirstChild("Animations")
	assert(anims, "Tier2Soldiers: Animations folder missing on " .. name)
	local idleName = spec.Weapon .. "Idle"
	if not anims:FindFirstChild(idleName) then
		local idle = Instance.new("Animation")
		idle.Name = idleName
		idle.AnimationId = spec.IdleId
		idle.Parent = anims
	end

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
