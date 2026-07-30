-- // LootCrates — per-player supply crate drops (client)
-- // Renders the local player's personal crates (parachute drop, landing, beacon, prompt)
-- // and runs the slot-machine reveal UI on claim. The server owns every schedule,
-- // position, and reward roll — this script only renders and reports ticket Ids.

-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- // Modules
local SETTINGS = require(ReplicatedStorage:WaitForChild("Settings"))
local SOUND_MANAGER = require(ReplicatedStorage:WaitForChild("Settings"):WaitForChild("SoundManager"))

-- // Variables
local LocalPlayer = Players.LocalPlayer
local LocalGui = LocalPlayer:WaitForChild("PlayerGui")
local Config = SETTINGS.LOOT_CRATES

-- Kill switch, mirrored from the server: with crates off the server never creates the crate
-- remotes, so every WaitForChild below would yield forever. Bail before we ask for them.
if not Config or not Config.Enabled then
    return
end

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CrateSpawnEvent: RemoteEvent = Remotes:WaitForChild("CrateSpawn")
local CrateDespawnEvent: RemoteEvent = Remotes:WaitForChild("CrateDespawn")
local CrateClaimEvent: RemoteEvent = Remotes:WaitForChild("CrateClaim")
local CrateRewardEvent: RemoteEvent = Remotes:WaitForChild("CrateReward")
local GetPlayerDataFunction: RemoteFunction = Remotes:WaitForChild("GetPlayerData")
local NotifyBindable: BindableEvent = Remotes:WaitForChild("NotifyBindable")

local CrateTemplate: Model = ReplicatedStorage:WaitForChild("LootCrate")

local CrateFrame: Frame = LocalGui:WaitForChild("Frames"):WaitForChild("CrateFrame")
local Panel: Frame = CrateFrame:WaitForChild("Panel")
local ReelWindow: Frame = Panel:WaitForChild("ReelWindow")
local Strip: Frame = ReelWindow:WaitForChild("Strip")
local ResultLabel: TextLabel = Panel:WaitForChild("ResultLabel")
local CollectButton: TextButton = Panel:WaitForChild("Collect")
local CloseButton: TextButton = Panel:WaitForChild("Close")

local PanelOriginSize: UDim2 = Panel:GetAttribute("OriginSize") or Panel.Size

local ActiveCrates: { [string]: Model } = {}
local SpinState = nil -- { TicketId, Crate, Prompt, Reward } while a reveal is running
local SpinThread = nil
local CurrentStep = 100 -- pixel distance between reel tiles, recomputed per spin

local TILE_COUNT = 32
local WINNER_INDEX = 26

local FONT_MAIN = Enum.Font.FredokaOne
local FONT_SMALL = Enum.Font.SourceSansBold

-- // Functions

-- Formats a number with comma separators for the reward labels
local function FormatCommas(Number: number): string
    local Text = tostring(Number)
    while true do
        local NewText, Replacements = string.gsub(Text, "^(-?%d+)(%d%d%d)", "%1,%2")
        Text = NewText
        if Replacements == 0 then break end
    end
    return Text
end

-- Rolls a weighted entry list ({ Weight = n, ... }) — display filler only, server rolls the real one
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

-- Rolls one display reward for a filler tile using the same weights the server uses
local function RandomDisplayReward(): table
    local Weights = Config.RewardWeights
    local Roll = math.random() * (Weights.Credits + Weights.Boost + Weights.Soldier)

    if Roll < Weights.Credits then
        return { Kind = "Credits", Amount = nil }
    elseif Roll < Weights.Credits + Weights.Boost then
        local Entry = RollWeighted(Config.BoostRolls)
        return { Kind = "Boost", BoostType = Entry.BoostType, Amount = Entry.Amount, Duration = Entry.Duration }
    else
        local Entry = RollWeighted(Config.SoldierRolls)
        return { Kind = "Soldier", SoldierType = Entry.SoldierType }
    end
end

-- Builds one reel tile frame for a reward payload
local function BuildTile(Reward: table): Frame
    local Tile = Instance.new("Frame")
    Tile.Name = "Tile"
    Tile.BorderSizePixel = 0

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Tile

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.new(0, 0, 0)
    Stroke.Thickness = 3
    Stroke.Parent = Tile

    local Gradient = Instance.new("UIGradient")
    Gradient.Rotation = 90
    Gradient.Parent = Tile

    local Icon = Instance.new("ImageLabel")
    Icon.Name = "Icon"
    Icon.AnchorPoint = Vector2.new(0.5, 0.5)
    Icon.Position = UDim2.fromScale(0.5, 0.46)
    Icon.Size = UDim2.fromScale(0.6, 0.6)
    Icon.BackgroundTransparency = 1
    Icon.ScaleType = Enum.ScaleType.Fit
    Icon.Parent = Tile

    local TopText = Instance.new("TextLabel")
    TopText.Name = "TopText"
    TopText.AnchorPoint = Vector2.new(0.5, 0)
    TopText.Position = UDim2.fromScale(0.5, 0.02)
    TopText.Size = UDim2.fromScale(0.96, 0.3)
    TopText.BackgroundTransparency = 1
    TopText.Font = FONT_MAIN
    TopText.TextScaled = true
    TopText.TextColor3 = Color3.new(1, 1, 1)
    TopText.Parent = Tile

    local TopStroke = Instance.new("UIStroke")
    TopStroke.Color = Color3.new(0, 0, 0)
    TopStroke.Thickness = 2
    TopStroke.Parent = TopText

    local BottomText = Instance.new("TextLabel")
    BottomText.Name = "BottomText"
    BottomText.AnchorPoint = Vector2.new(0.5, 1)
    BottomText.Position = UDim2.fromScale(0.5, 0.98)
    BottomText.Size = UDim2.fromScale(0.96, 0.26)
    BottomText.BackgroundTransparency = 1
    BottomText.Font = FONT_SMALL
    BottomText.TextScaled = true
    BottomText.TextColor3 = Color3.new(1, 1, 1)
    BottomText.Parent = Tile

    local BottomStroke = Instance.new("UIStroke")
    BottomStroke.Color = Color3.new(0, 0, 0)
    BottomStroke.Thickness = 2
    BottomStroke.Parent = BottomText

    if Reward.Kind == "Credits" then
        Tile.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
        Gradient.Color = ColorSequence.new(Color3.fromRGB(255, 245, 180), Color3.fromRGB(255, 190, 40))
        Icon.Visible = false
        TopText.Text = "$"
        BottomText.Text = Reward.Amount and FormatCommas(Reward.Amount) or "?"
    elseif Reward.Kind == "Boost" then
        local Display = Config.BoostDisplay[Reward.BoostType]
        Tile.BackgroundColor3 = Display.Color
        Gradient.Color = ColorSequence.new(Display.Color:Lerp(Color3.new(1, 1, 1), 0.45), Display.Color)
        Icon.Image = Display.Icon
        TopText.Text = string.format("%gx", Reward.Amount)
        BottomText.Text = Display.Label .. " " .. tostring(math.floor(Reward.Duration / 60)) .. " MIN"
    elseif Reward.Kind == "Soldier" then
        local SoldierData = SETTINGS.SOLDIER_DATA[Reward.SoldierType]
        Tile.BackgroundColor3 = SoldierData.ShopColor
        Gradient.Color = ColorSequence.new(SoldierData.ShopGradient1, SoldierData.ShopGradient2)
        Icon.Image = SoldierData.Image
        TopText.Text = "NEW!"
        BottomText.Text = string.upper(Reward.SoldierType)
    end

    return Tile
end

-- Clears all tiles from the reel strip
local function ClearReel()
    for _, Child in ipairs(Strip:GetChildren()) do
        if Child:IsA("Frame") then
            Child:Destroy()
        end
    end
end

-- Pixel X offset for the strip so tile Index sits centered in the reel window
local function OffsetForTile(Index: number): UDim2
    local ViewportX = Workspace.CurrentCamera.ViewportSize.X
    local WindowX = ViewportX * PanelOriginSize.X.Scale * ReelWindow.Size.X.Scale
    return UDim2.new(0, math.floor(WindowX / 2 - (Index - 0.5) * CurrentStep), 0, 0)
end

-- Fills the strip with random filler tiles and returns the winning tile
local function BuildReel(): Frame
    ClearReel()

    local ViewportX = Workspace.CurrentCamera.ViewportSize.X
    local WindowX = ViewportX * PanelOriginSize.X.Scale * ReelWindow.Size.X.Scale
    local TileSize = math.floor(WindowX / 5)
    local Gap = math.max(6, math.floor(TileSize * 0.15))
    CurrentStep = TileSize + Gap

    local WinnerTile = nil
    for Index = 1, TILE_COUNT do
        local Tile = BuildTile(RandomDisplayReward())
        Tile.AnchorPoint = Vector2.new(0, 0.5)
        Tile.Position = UDim2.new(0, (Index - 1) * CurrentStep + math.floor(Gap / 2), 0.5, 0)
        Tile.Size = UDim2.fromOffset(TileSize, TileSize)
        Tile.Parent = Strip
        if Index == WINNER_INDEX then
            WinnerTile = Tile
        end
    end

    return WinnerTile
end

-- Human-readable one-liner for a granted reward (result label + fallback notify)
local function ResultText(Reward: table): string
    if Reward.Kind == "Credits" then
        return "+" .. FormatCommas(Reward.Amount) .. " CREDITS!"
    elseif Reward.Kind == "Boost" then
        local Display = Config.BoostDisplay[Reward.BoostType]
        return string.format("%gx %s BOOST (%d MIN)!", Reward.Amount, Display.Label, Reward.Duration / 60)
    elseif Reward.Kind == "Soldier" then
        return "NEW SOLDIER: " .. string.upper(Reward.SoldierType) .. "!"
    end
    return "CRATE OPENED!"
end

-- Fades every part of a crate out and destroys it
local function FadeAndDestroy(Crate: Model, Delay: number?)
    for _, Child in ipairs(Crate:GetDescendants()) do
        if Child:IsA("BasePart") then
            TweenService:Create(Child, TweenInfo.new(0.4), { Transparency = 1 }):Play()
        elseif Child:IsA("ParticleEmitter") then
            Child.Enabled = false
        end
    end
    task.delay(Delay or 0.45, function()
        if Crate then
            Crate:Destroy()
        end
    end)
end

-- Landing sequence: dust burst, parachute drifts away, beacon + sparkles + prompt arm
local function LandCrate(Crate: Model)
    local Body = Crate:FindFirstChild("Body")
    if not Body then return end

    local Poof = Body:FindFirstChild("Poof")
    if Poof then
        Poof:Emit(24)
    end

    local Parachute = Crate:FindFirstChild("Parachute")
    if Parachute then
        for _, Part in ipairs(Parachute:GetDescendants()) do
            if Part:IsA("BasePart") then
                TweenService:Create(Part, TweenInfo.new(0.6), { Transparency = 1 }):Play()
            end
        end
        task.delay(0.65, function()
            if Parachute then
                Parachute:Destroy()
            end
        end)
    end

    local Beacon = Crate:FindFirstChild("Beacon")
    if Beacon then
        TweenService:Create(Beacon, TweenInfo.new(0.6), { Transparency = 0.8 }):Play()
    end

    local Sparkle = Body:FindFirstChild("Sparkle")
    if Sparkle then
        Sparkle.Enabled = true
    end

    local Prompt = Body:FindFirstChildOfClass("ProximityPrompt")
    if Prompt then
        Prompt.Enabled = true
    end
end

-- Closes the reveal frame and cancels any in-flight spin
local function CloseCrateFrame()
    if SpinThread then
        task.cancel(SpinThread)
        SpinThread = nil
    end
    SpinState = nil

    local CloseTween = TweenService:Create(Panel, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromScale(0, 0) })
    CloseTween:Play()
    CloseTween.Completed:Connect(function()
        if not SpinState then
            CrateFrame.Visible = false
        end
    end)
end

-- Reveal sequence after the reel lands: winner pulse, result text, crate pop
local function RevealResult(State, WinnerTile: Frame)
    local Scale = Instance.new("UIScale")
    Scale.Parent = WinnerTile
    TweenService:Create(Scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.14 }):Play()
    task.delay(0.35, function()
        TweenService:Create(Scale, TweenInfo.new(0.15), { Scale = 1 }):Play()
    end)

    ResultLabel.Text = ResultText(State.Reward)
    SOUND_MANAGER:PlayPurchase()
    CollectButton.Visible = true

    local Crate = State.Crate
    if Crate and Crate.Parent then
        local Body = Crate:FindFirstChild("Body")
        local Poof = Body and Body:FindFirstChild("Poof")
        if Poof then
            Poof:Emit(30)
        end
        ActiveCrates[State.TicketId] = nil
        FadeAndDestroy(Crate, 0.3)
    end
end

-- Drives the reel: accelerate, wait for the server's reward, decelerate onto the winner
local function StartSpin(State)
    SpinThread = task.spawn(function()
        local WinnerTile = BuildReel()
        Strip.Position = OffsetForTile(2)

        -- Phase A: spin up
        local TweenA = TweenService:Create(Strip, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = OffsetForTile(6) })
        TweenA:Play()
        TweenA.Completed:Wait()
        if SpinState ~= State then return end

        -- Wait briefly for the server's reward (almost always already arrived)
        local Waited = 0
        while State.Reward == nil and SpinState == State and Waited < 6 do
            task.wait(0.05)
            Waited += 0.05
        end
        if SpinState ~= State then return end

        if State.Reward == nil then
            -- Server never answered; close up and re-arm the crate so the player can retry
            local Prompt = State.Prompt
            -- Drop the handle first: CloseCrateFrame cancels SpinThread, and we ARE SpinThread.
            -- Self-cancelling throws, which would strand SpinState and jam every later crate.
            SpinThread = nil
            CloseCrateFrame()
            if Prompt and Prompt.Parent then
                Prompt.Enabled = true
            end
            NotifyBindable:Fire("Crate didn't respond — try again!", 2.5, Color3.fromRGB(255, 120, 120))
            return
        end

        -- Swap the winner tile for the real reward, then decelerate onto it
        local NewWinner = BuildTile(State.Reward)
        NewWinner.AnchorPoint = WinnerTile.AnchorPoint
        NewWinner.Position = WinnerTile.Position
        NewWinner.Size = WinnerTile.Size
        NewWinner.Parent = Strip
        WinnerTile:Destroy()
        WinnerTile = NewWinner

        local TweenB = TweenService:Create(Strip, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = OffsetForTile(WINNER_INDEX) })
        TweenB:Play()
        TweenB.Completed:Wait()
        if SpinState ~= State then return end

        RevealResult(State, WinnerTile)
    end)
end

-- Opens the reveal frame in its spinning state
local function OpenCrateFrame()
    ResultLabel.Text = ""
    CollectButton.Visible = false
    CrateFrame.Visible = true
    Panel.Size = UDim2.fromScale(0, 0)
    TweenService:Create(Panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = PanelOriginSize }):Play()
end

-- Prompt tap on a landed crate: claim it from the server and start the reveal
local function OnPromptTriggered(TicketId: string, Crate: Model, Prompt: ProximityPrompt)
    if SpinState then return end
    Prompt.Enabled = false
    SOUND_MANAGER:PlayClick()

    local State = { TicketId = TicketId, Crate = Crate, Prompt = Prompt, Reward = nil }
    SpinState = State
    OpenCrateFrame()
    StartSpin(State)
    CrateClaimEvent:FireServer(TicketId)
end

-- // Events

-- Server dropped a new crate for this player: render the parachute descent
CrateSpawnEvent.OnClientEvent:Connect(function(TicketId: string, Position: Vector3)
    if ActiveCrates[TicketId] then return end

    local Crate = CrateTemplate:Clone()
    Crate:SetAttribute("TicketId", TicketId)

    -- Start high above the landing point, slightly offset for a subtle drift path
    local LandingCFrame = CFrame.new(Position + Vector3.new(0, 1.6, 0))
    local StartCFrame = LandingCFrame + Vector3.new(math.random(-8, 8), Config.FallHeight, math.random(-8, 8))
    Crate:PivotTo(StartCFrame)
    Crate.Parent = Workspace
    ActiveCrates[TicketId] = Crate

    local Body = Crate:FindFirstChild("Body")
    local Prompt = Body and Body:FindFirstChildOfClass("ProximityPrompt")
    if Prompt then
        Prompt.Enabled = false -- arms on landing
        Prompt.Triggered:Connect(function()
            OnPromptTriggered(TicketId, Crate, Prompt)
        end)
    end

    if Body then
        local FallTween = TweenService:Create(Body, TweenInfo.new(Config.FallTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = LandingCFrame })
        FallTween:Play()
        FallTween.Completed:Connect(function()
            if Crate.Parent then
                LandCrate(Crate)
            end
        end)
    end

end)

-- Server evicted a crate (cap) or cleared all of them
CrateDespawnEvent.OnClientEvent:Connect(function(TicketId: string)
    if TicketId == "All" then
        for Id, Crate in pairs(ActiveCrates) do
            ActiveCrates[Id] = nil
            FadeAndDestroy(Crate)
        end
        return
    end

    local Crate = ActiveCrates[TicketId]
    if not Crate then return end
    ActiveCrates[TicketId] = nil
    FadeAndDestroy(Crate)
end)

-- Server answered a claim: feed the reward to the running spin (or handle errors)
CrateRewardEvent.OnClientEvent:Connect(function(TicketId: string, Reward: any)
    -- String responses are errors
    if type(Reward) == "string" then
        if SpinState and SpinState.TicketId == TicketId then
            local Prompt = SpinState.Prompt
            local Crate = SpinState.Crate
            CloseCrateFrame()
            if Reward == "RateLimit" then
                NotifyBindable:Fire("Slow down!", 1.5, Color3.fromRGB(255, 80, 80))
                if Prompt and Prompt.Parent then
                    Prompt.Enabled = true
                end
            else
                NotifyBindable:Fire("That crate is gone!", 1.5, Color3.fromRGB(255, 80, 80))
                if Crate and Crate.Parent then
                    ActiveCrates[TicketId] = nil
                    Crate:Destroy()
                end
            end
        end
        return
    end

    if SpinState and SpinState.TicketId == TicketId then
        SpinState.Reward = Reward -- the spin thread picks it up from here
        return
    end

    -- Frame was closed before the reward arrived: the grant still happened, so say so
    if type(Reward) == "table" and Reward.Kind then
        NotifyBindable:Fire(ResultText(Reward), 2.5, Color3.fromRGB(255, 215, 80))
        local Crate = ActiveCrates[TicketId]
        if Crate then
            ActiveCrates[TicketId] = nil
            Crate:Destroy()
        end
    end
end)

-- Collect + Close buttons dismiss the reveal (the reward was already granted server-side)
CollectButton.MouseButton1Click:Connect(function()
    SOUND_MANAGER:PlayClick()
    CloseCrateFrame()
end)

CloseButton.MouseButton1Click:Connect(function()
    SOUND_MANAGER:PlayClick()
    CloseCrateFrame()
end)