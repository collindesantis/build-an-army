-- // TaskManager — validates and processes Plot Task tier claims
-- // Server-side only. Never call AddStat from client.

local TaskManager = {}

-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Modules
local SETTINGS = require(ReplicatedStorage:WaitForChild("Settings"))
local Data = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Data"))

-- Resolves the live stat value for a given StatKey from PlayerData.
-- PlayTimeMinutes is derived from PlayTimeSeconds; Rebirths lives at the top level.
local function GetStat(PlayerData: table, StatKey: string): number
    if StatKey == "Rebirths" then
        return PlayerData.Rebirths or 0
    elseif StatKey == "PlayTimeMinutes" then
        return math.floor((PlayerData.Stats and PlayerData.Stats.PlayTimeSeconds or 0) / 60)
    else
        return PlayerData.Stats and PlayerData.Stats[StatKey] or 0
    end
end

-- Increments a named stat by Amount. Only Stats-table keys are supported here;
-- Rebirths is managed by RebirthManager and PlayTimeMinutes is derived.
function TaskManager.AddStat(Player: Player, StatKey: string, Amount: number?)
    local PlayerData = Data.Get(Player)
    if not PlayerData or not PlayerData.Stats then return end

    local Delta = Amount or 1
    PlayerData.Stats[StatKey] = (PlayerData.Stats[StatKey] or 0) + Delta

    -- DontSave=true: stat updates are high-frequency (every kill).
    -- The value will persist when Data.Set is called next for any reason (purchase, unlock, etc.)
    -- or on logout. Saves on every kill would blow the DataStore write budget.
    Data.Set(Player, PlayerData, true)
end

-- Validates and processes a claim for the next unclaimed tier of a task.
-- Returns "Claimed" + updated PlayerData on success, or an error string.
function TaskManager.ClaimTask(Player: Player, StatKey: string): (string, table?)
    -- 1) Find task definition
    local TaskDef = nil
    for _, T in ipairs(SETTINGS.TASK_DATA) do
        if T.StatKey == StatKey then
            TaskDef = T
            break
        end
    end
    if not TaskDef then
        return "InvalidTask", nil
    end

    -- 2) Determine current tier to claim
    local PlayerData = Data.Get(Player)
    if not PlayerData then return "NoData", nil end

    if not PlayerData.Tasks then
        PlayerData.Tasks = {}
    end

    local ClaimedTiers = PlayerData.Tasks[StatKey] or 0
    local TierIndex = ClaimedTiers + 1
    local Milestone = TaskDef.Milestones[TierIndex]

    -- 3) All tiers already claimed
    if not Milestone then
        return "Complete", nil
    end

    -- 4) Check that the threshold is met
    local CurrentStat = GetStat(PlayerData, StatKey)
    if CurrentStat < Milestone.Threshold then
        return "NotMet", nil
    end

    -- 5) Grant reward and record the claim
    PlayerData.leaderstats.Credits = (PlayerData.leaderstats.Credits or 0) + Milestone.Reward
    PlayerData.Tasks[StatKey] = TierIndex

    -- Persist with full save since credits changed
    Data.Set(Player, PlayerData)

    return "Claimed", Data.Get(Player)
end

-- Returns the current stat value for a player (used for server-side validation checks).
function TaskManager.GetStat(Player: Player, StatKey: string): number
    local PlayerData = Data.Get(Player)
    if not PlayerData then return 0 end
    return GetStat(PlayerData, StatKey)
end

return TaskManager
