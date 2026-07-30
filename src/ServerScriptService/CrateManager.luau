-- // CrateManager — per-player supply crate drops
-- // Server owns the spawn schedule, drop positions, and reward rolls.
-- // Each player's crates are for that player only; clients render them locally
-- // and claim by ticket Id. The client never sends positions or reward choices.

local CrateManager = {}

-- // Services
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

-- // Modules
local SETTINGS = require(ReplicatedStorage:WaitForChild("Settings"))
local Data = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Data"))
local BoostManager = require(ServerScriptService:WaitForChild("Server"):WaitForChild("BoostManager"))
local RateLimit = require(ServerScriptService:WaitForChild("Server"):WaitForChild("RateLimit"))
local TaskManager = require(ServerScriptService:WaitForChild("Server"):WaitForChild("TaskManager"))
local Analytics = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Analytics"))

-- // Variables
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Per-player crate state. Active = array of live tickets, oldest first.
-- { Active = { { Id = string, Position = Vector3 } }, NextAt = number (os.clock) }
local PlayerStates = {}

local CrateSpawnEvent: RemoteEvent
local CrateDespawnEvent: RemoteEvent
local CrateRewardEvent: RemoteEvent

-- // Functions

-- Ensures a RemoteEvent exists in ReplicatedStorage.Remotes (created at runtime if missing)
local function EnsureRemoteEvent(Name: string): RemoteEvent
    local Existing = Remotes:FindFirstChild(Name)
    if Existing and Existing:IsA("RemoteEvent") then
        return Existing
    end

    local Event = Instance.new("RemoteEvent")
    Event.Name = Name
    Event.Parent = Remotes
    return Event
end

-- Picks a random angle + distance from the player and raycasts down for walkable ground.
-- Returns nil after 10 failed tries (caller then postpones this spawn cycle).
local function PickSpawnPosition(Player: Player): Vector3?
    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if not Root then return nil end

    local Config = SETTINGS.LOOT_CRATES

    -- Blacklist: characters, the limbo box, the river, and transient combat junk
    local Exclusions = {
        Workspace:FindFirstChild("Bullets"),
        Workspace:FindFirstChild("Explosions"),
        Workspace:FindFirstChild("Limbo"),
        Workspace:FindFirstChild("River"),
    }
    for _, OtherPlayer in ipairs(Players:GetPlayers()) do
        if OtherPlayer.Character then
            table.insert(Exclusions, OtherPlayer.Character)
        end
    end

    local Params = RaycastParams.new()
    Params.FilterType = Enum.RaycastFilterType.Exclude
    Params.FilterDescendantsInstances = Exclusions

    for _ = 1, 10 do
        local Angle = math.random() * math.pi * 2
        local Distance = math.random(Config.MinDistance, Config.MaxDistance)
        local Base = Root.Position + Vector3.new(math.cos(Angle) * Distance, 0, math.sin(Angle) * Distance)

        local Result = Workspace:Raycast(Base + Vector3.new(0, 80, 0), Vector3.new(0, -300, 0), Params)
        -- Only accept solid parts named like ground (RangeAreaBase, ShopAreaBase,
        -- CenterAreaBasePart, baseplates). Keeps crates off lanes, platforms, and props.
        if Result and Result.Instance.CanCollide and string.find(Result.Instance.Name, "Base") then
            return Result.Position
        end
    end

    return nil
end

-- Spawns one crate ticket for a player, evicting the oldest when at cap, and tells their client
local function SpawnCrate(Player: Player)
    local State = PlayerStates[Player.Name]
    if not State then return end

    local Config = SETTINGS.LOOT_CRATES

    -- At cap: oldest despawns so the new one can drop (crates never stop coming)
    while #State.Active >= Config.MaxActive do
        local Oldest = table.remove(State.Active, 1)
        CrateDespawnEvent:FireClient(Player, Oldest.Id)
    end

    local Position = PickSpawnPosition(Player)
    if not Position then
        State.NextAt = os.clock() + 60
        return
    end

    local Ticket = { Id = HttpService:GenerateGUID(), Position = Position }
    table.insert(State.Active, Ticket)
    print("[CrateManager] Dropped crate " .. string.sub(Ticket.Id, 1, 8) .. " for " .. Player.Name .. " (" .. #State.Active .. " active)")
    CrateSpawnEvent:FireClient(Player, Ticket.Id, Position)

    -- Analytics: denominator of the crate funnel (spawned vs opened)
    Analytics.LogCrateSpawn(Player)
end

-- Rolls a weighted entry list ({ Weight = n, ... }) and returns the winning entry
local function RollWeighted(Entries: { table }): table
    local Total = 0
    for _, Entry in ipairs(Entries) do Total += Entry.Weight end

    local Roll = math.random() * Total
    for _, Entry in ipairs(Entries) do
        Roll -= Entry.Weight
        if Roll <= 0 then return Entry end
    end

    return Entries[#Entries]
end

-- Grants credits scaled to the player's current target income. Returns the reward payload.
local function GrantCredits(Player: Player, PlayerData: table): table
    local Config = SETTINGS.LOOT_CRATES
    local ActiveTarget = PlayerData.Inventory and PlayerData.Inventory.ActiveTarget or "Target1"
    local TargetEntry = SETTINGS.TARGET_DATA[ActiveTarget] or SETTINGS.TARGET_DATA["Target1"]

    local Amount = TargetEntry.Reward * math.random(Config.CreditRoll.Min, Config.CreditRoll.Max)
    Amount = Amount * BoostManager.GetCachedMultiplier(Player.Name, "CashMultiplier")
    Amount = math.floor(Amount + 0.5)

    PlayerData.leaderstats.Credits = (PlayerData.leaderstats.Credits or 0) + Amount
    Data.Set(Player, PlayerData)
    TaskManager.AddStat(Player, "CreditsEarned", Amount)

    return { Kind = "Credits", Amount = Amount }
end

-- Grants a random light timed boost (falls back to credits if the boost grant fails)
local function GrantBoost(Player: Player, PlayerData: table): table
    local Entry = RollWeighted(SETTINGS.LOOT_CRATES.BoostRolls)
    local Success = BoostManager.AddBoost(Player, Entry.BoostType, Entry.Amount, Entry.Duration, "Crate")
    if not Success then
        return GrantCredits(Player, PlayerData)
    end

    return { Kind = "Boost", BoostType = Entry.BoostType, Amount = Entry.Amount, Duration = Entry.Duration }
end

-- Grants a rare soldier drop straight into the inventory (falls back to credits on any problem)
local function GrantSoldier(Player: Player, PlayerData: table): table
    local Entry = RollWeighted(SETTINGS.LOOT_CRATES.SoldierRolls)
    local SoldierEntry = SETTINGS.SOLDIER_DATA[Entry.SoldierType]
    if not SoldierEntry then
        return GrantCredits(Player, PlayerData)
    end

    local SoldierID = HttpService:GenerateGUID()
    PlayerData.Inventory.SoldierInventory[SoldierID] = {
        ["Model"] = SoldierEntry.Model or Entry.SoldierType,
        ["Type"] = Entry.SoldierType,
    }
    Data.Set(Player, PlayerData)

    -- Push the inventory refresh so open inventory UIs show the new soldier immediately
    local UpdateInventoryEvent = Remotes:FindFirstChild("UpdateInventoryEvent")
    if UpdateInventoryEvent then
        UpdateInventoryEvent:FireClient(Player, Data.Get(Player))
    end

    return { Kind = "Soldier", SoldierType = Entry.SoldierType }
end

-- Rolls the crate's reward kind, grants it, and returns the payload for the client reveal
local function RollAndGrantReward(Player: Player): table
    local PlayerData = Data.Get(Player)
    if not PlayerData then
        return { Kind = "None" }
    end

    TaskManager.AddStat(Player, "CratesOpened", 1)

    local Weights = SETTINGS.LOOT_CRATES.RewardWeights
    local Roll = math.random() * (Weights.Credits + Weights.Boost + Weights.Soldier)

    if Roll < Weights.Credits then
        return GrantCredits(Player, PlayerData)
    elseif Roll < Weights.Credits + Weights.Boost then
        return GrantBoost(Player, PlayerData)
    else
        return GrantSoldier(Player, PlayerData)
    end
end

-- Validates a crate claim and pays out. The client only ever sends a ticket Id.
local function OnClaimCrate(Player: Player, TicketId: any)
    if not RateLimit.Check(Player, "CrateClaim", 2, 5) then
        CrateRewardEvent:FireClient(Player, tostring(TicketId), "RateLimit")
        return
    end
    if type(TicketId) ~= "string" then return end

    local State = PlayerStates[Player.Name]
    if not State then return end

    local TicketIndex = nil
    for Index, Ticket in ipairs(State.Active) do
        if Ticket.Id == TicketId then
            TicketIndex = Index
            break
        end
    end
    if not TicketIndex then
        -- Stale or forged ticket: crate already claimed, evicted, or never existed
        CrateRewardEvent:FireClient(Player, TicketId, "Invalid")
        Analytics.LogCrateStale(Player, "invalid")
        return
    end

    table.remove(State.Active, TicketIndex)
    local Reward = RollAndGrantReward(Player)
    print("[CrateManager] " .. Player.Name .. " opened crate " .. string.sub(TicketId, 1, 8) .. ": " .. HttpService:JSONEncode(Reward))
    CrateRewardEvent:FireClient(Player, TicketId, Reward)

    -- Analytics: numerator of the crate funnel. NOTE this records that the SERVER paid out —
    -- the known client self-cancel bug in LootCrates.client can still leave the reveal panel
    -- stuck after this point, so an "open" here is not proof the player saw their reward.
    Analytics.LogCrateOpen(Player, Reward.Kind)
end

-- // Module functions

-- Arms the crate schedule for a player (first crate lands quickly so the mechanic is seen early)
function CrateManager.SetupPlayer(Player: Player)
    local Config = SETTINGS.LOOT_CRATES
    if not Config or not Config.Enabled then return end

    PlayerStates[Player.Name] = {
        Active = {},
        NextAt = os.clock() + Config.FirstSpawnDelay,
    }
end

-- Clears crate state on leave (crates themselves are client-local and vanish with the session)
function CrateManager.CleanupPlayer(PlayerName: string)
    PlayerStates[PlayerName] = nil
end

-- Immediately drops a crate for a player (testing hook + future admin/gift use)
function CrateManager.ForceSpawn(Player: Player)
    SpawnCrate(Player)
end

-- Wires remotes and starts the scheduler loop. Called once from the main server script.
function CrateManager.Init()
    local Config = SETTINGS.LOOT_CRATES
    if not Config or not Config.Enabled then return end

    CrateSpawnEvent = EnsureRemoteEvent("CrateSpawn")
    CrateDespawnEvent = EnsureRemoteEvent("CrateDespawn")
    CrateRewardEvent = EnsureRemoteEvent("CrateReward")

    local CrateClaimEvent = EnsureRemoteEvent("CrateClaim")
    CrateClaimEvent.OnServerEvent:Connect(OnClaimCrate)

    -- One scheduler for all players: checks each player's next drop time once per second
    task.spawn(function()
        while true do
            task.wait(1)
            local Now = os.clock()
            for _, Player in ipairs(Players:GetPlayers()) do
                local State = PlayerStates[Player.Name]
                if State and Now >= State.NextAt then
                    if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                        State.NextAt = Now + math.random(Config.MinInterval, Config.MaxInterval)
                        SpawnCrate(Player)
                    else
                        -- No character yet (loading / respawning); check again shortly
                        State.NextAt = Now + 15
                    end
                end
            end
        end
    end)
end

return CrateManager