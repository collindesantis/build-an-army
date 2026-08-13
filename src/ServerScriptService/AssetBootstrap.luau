--!strict
-- AssetBootstrap — synchronous install of Tier-2 (Kimi wave) runtime assets.
-- Builds weapons and soldiers from Rojo-synced definitions and atomically
-- replaces the named assets under ReplicatedStorage.Types. Idempotent: a re-run
-- yields the same hierarchy with no duplicates. No HTTP, DataStore, external
-- asset import, or source mutation at runtime.
-- Contract: production/tier2-kimi/INTEGRATION_CONTRACT.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = ReplicatedStorage:WaitForChild("Settings")
local Definitions = Settings:WaitForChild("AssetDefinitions")

local WeaponDefs = {
	T2SniperRifle = require(Definitions.Weapons.T2SniperRifle),
	T2DualPistols = require(Definitions.Weapons.T2DualPistols),
	T2SMG = require(Definitions.Weapons.T2SMG),
}
local Tier2Soldiers = require(Definitions.Soldiers.Tier2Soldiers)

local WEAPON_NAMES = { "T2SniperRifle", "T2DualPistols", "T2SMG" }
local SOLDIER_NAMES = { "Sniper", "Dualie", "SprayNPray" }

-- Validates a built weapon model against the modeling contract's runtime shape.
local function ValidateWeapon(model: Model, name: string)
	assert(model.Name == name, name .. ": wrong model name " .. model.Name)
	assert(model.PrimaryPart and model.PrimaryPart.Name == "Handle", name .. ": PrimaryPart is not Handle")
	local handle = model:FindFirstChild("Handle")
	assert(handle and handle:IsA("BasePart"), name .. ": Handle missing")
	local roots: { BasePart } = { handle }
	local leftHandle = model:FindFirstChild("LeftHandle")
	if name == "T2DualPistols" then
		assert(leftHandle and leftHandle:IsA("BasePart"), name .. ": LeftHandle missing")
		table.insert(roots, leftHandle)
	else
		assert(not leftHandle, name .. ": unexpected LeftHandle")
	end
	local fireCount = 0
	local welds = 0
	local weldedTo: { [BasePart]: BasePart } = {}
	for _, root in roots do
		for _, w in root:GetChildren() do
			if w:IsA("WeldConstraint") then
				assert(w.Part0 == root, name .. ": weld has wrong assembly root")
				local child = w.Part1
				assert(child and child:IsDescendantOf(model), name .. ": weld target outside model")
				assert(not weldedTo[child], name .. ": part welded more than once: " .. child.Name)
				weldedTo[child] = root
				welds += 1
			end
		end
	end
	local parts = 0
	for _, c in model:GetChildren() do
		assert(c:IsA("BasePart"), name .. ": non-BasePart direct child " .. c:GetFullName())
		parts += 1
		if c.Name == "Fire" or c.Name == "Fire1" or c.Name == "Fire2" then
			fireCount += 1
			assert(c.Transparency == 1, name .. ": " .. c.Name .. " must stay Transparency=1")
		elseif c:GetAttribute("MaterialRole") == "MARKER" then
			assert(c.Transparency == 1, name .. ": marker " .. c.Name .. " must stay Transparency=1")
		end
		if c ~= handle and c ~= leftHandle then
			assert(weldedTo[c], name .. ": unwelded part " .. c.Name)
		end
		assert(not c:IsA("WeldConstraint"), name .. ": weld directly under model")
	end
	if name == "T2DualPistols" then
		local fire1 = model:FindFirstChild("Fire1")
		local fire2 = model:FindFirstChild("Fire2")
		assert(fire1 and fire1:IsA("BasePart") and fire2 and fire2:IsA("BasePart"), name .. ": needs Fire1 and Fire2")
		assert(weldedTo[fire1] == handle, name .. ": Fire1 not on right assembly")
		assert(weldedTo[fire2] == leftHandle, name .. ": Fire2 not on left assembly")
	else
		assert(model:FindFirstChild("Fire"), name .. ": needs Fire")
	end
	assert(fireCount >= 1, name .. ": no fire marker")
	assert(welds == parts - #roots, name .. ": weld count " .. welds .. " ~= parts-roots " .. (parts - #roots))
	local expected = WeaponDefs[name].Manifest.DefaultParts
	assert(parts == expected, name .. ": " .. parts .. " parts ~= manifest " .. expected)
end

-- Atomically replaces Folder[Name] with newModel only after it validates.
local function Install(folder: Instance, name: string, newModel: Model)
	local old = folder:FindFirstChild(name)
	newModel.Parent = nil -- build stays unparented until the swap
	if old then old:Destroy() end
	newModel.Parent = folder
end

local function EnsureFolder(parent: Instance, name: string): Instance
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local AssetBootstrap = {}

-- Synchronous full install. Safe to re-run; always rebuilds from definitions.
function AssetBootstrap.InstallAll()
	local types = EnsureFolder(ReplicatedStorage, "Types")
	local weaponsFolder = EnsureFolder(types, "Weapons")
	local soldiersFolder = EnsureFolder(types, "Soldiers")

	for _, name in WEAPON_NAMES do
		local model = WeaponDefs[name].BuildDefault()
		ValidateWeapon(model, name)
		Install(weaponsFolder, name, model)
	end

	for _, name in SOLDIER_NAMES do
		local model = Tier2Soldiers.BuildSoldier(name)
		Install(soldiersFolder, name, model)
	end

	print("[AssetBootstrap] Tier2-Kimi installed: " ..
		table.concat(WEAPON_NAMES, ", ") .. " | " .. table.concat(SOLDIER_NAMES, ", "))
end

return AssetBootstrap
