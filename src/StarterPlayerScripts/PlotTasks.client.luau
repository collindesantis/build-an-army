-- // PlotTasks, initialized by Collin DeSantis
-- // Renders the Plot Tasks scrollable UI and handles tier claims with live progress updates

-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- // Modules
local SETTINGS = require(ReplicatedStorage:WaitForChild("Settings"))

-- // Variables
local LocalPlayer = Players.LocalPlayer
local LocalGui = LocalPlayer:WaitForChild("PlayerGui")
local FramesGui = LocalGui:WaitForChild("Frames")

local PlotTasksFrame: Frame = FramesGui:WaitForChild("PlotTasksFrame")
local ScrollingFrame: ScrollingFrame = PlotTasksFrame:WaitForChild("ScrollingFrame")
local TemplateFrame: Frame = ScrollingFrame:WaitForChild("Template")
local CloseButton: TextButton = PlotTasksFrame:WaitForChild("Close")

-- Stamp OriginSize so OpenFrame in UI.client tweens to the frame's real size instead of (1,1).
-- Must be set before the frame ever gets opened, so we do it here at startup.
if not PlotTasksFrame:GetAttribute("OriginSize") then
    PlotTasksFrame:SetAttribute("OriginSize", PlotTasksFrame.Size)
end

-- Template must be invisible so it doesn't render as a stray card in the list
TemplateFrame.Visible = false

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SOUND_MANAGER = require(ReplicatedStorage:WaitForChild("Settings"):WaitForChild("SoundManager"))

local GetPlayerDataFunction: RemoteFunction = Remotes:WaitForChild("GetPlayerData")
local ClaimTaskEvent: RemoteEvent = Remotes:WaitForChild("ClaimTask")
local CloseFrameBindable: BindableEvent = Remotes:WaitForChild("CloseFrame")
local NotifyBindable: BindableEvent = Remotes:WaitForChild("NotifyBindable")
local ButtonExpandBindable: BindableEvent = Remotes:WaitForChild("ButtonExpand")
local ButtonDeflateBindable: BindableEvent = Remotes:WaitForChild("ButtonDeflate")

-- Tween info shared with the rest of the UI
local OpenTweenInfo = TweenInfo.new(.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Frame is open flag + live update connection
local FrameOpen = false
local LiveUpdateThread = nil

-- Cached card frames keyed by StatKey for live refreshes
local CardFrames: { [string]: Frame } = {}

-- Roman numeral lookup for tier labels
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" }

-- Resolves the current stat value from PlayerData by StatKey
local function GetStat(PlayerData: table, StatKey: string): number
    if StatKey == "Rebirths" then
        return PlayerData.Rebirths or 0
    elseif StatKey == "PlayTimeMinutes" then
        return math.floor((PlayerData.Stats and PlayerData.Stats.PlayTimeSeconds or 0) / 60)
    else
        return PlayerData.Stats and PlayerData.Stats[StatKey] or 0
    end
end

-- Refreshes one card's Label, ProgressNumber, and Claim visibility from current PlayerData
local function RefreshCard(CardFrame: Frame, TaskDef: table, PlayerData: table)
    local ClaimedTiers = (PlayerData.Tasks and PlayerData.Tasks[TaskDef.StatKey]) or 0
    local TierIndex = ClaimedTiers + 1
    local Milestone = TaskDef.Milestones[TierIndex]
    local CurrentStat = GetStat(PlayerData, TaskDef.StatKey)

    local MainFrame = CardFrame:FindFirstChild("MainFrame")
    local ClaimBtn = CardFrame:FindFirstChild("Claim")
    if not MainFrame or not ClaimBtn then return end

    local LabelText = MainFrame:FindFirstChild("Label")
    local ProgressText = MainFrame:FindFirstChild("ProgressNumber")

    if Milestone then
        -- Active tier: show description + tier numeral and current progress
        local TierLabel = ROMAN[TierIndex] or tostring(TierIndex)
        if LabelText then
            LabelText.Text = "TASK: " .. TaskDef.Description .. " " .. TierLabel
        end
        if ProgressText then
            ProgressText.Text = tostring(CurrentStat) .. " / " .. tostring(Milestone.Threshold)
        end

        -- Show Claim only when threshold is met; no size change needed
        ClaimBtn.Visible = CurrentStat >= Milestone.Threshold
    else
        -- All tiers complete
        if LabelText then
            LabelText.Text = "TASK: " .. TaskDef.Description .. " (Complete!)"
        end
        if ProgressText then
            local LastMilestone = TaskDef.Milestones[#TaskDef.Milestones]
            if LastMilestone then
                ProgressText.Text = tostring(CurrentStat) .. " / " .. tostring(LastMilestone.Threshold)
            else
                ProgressText.Text = "Done"
            end
        end
        ClaimBtn.Visible = false
    end
end

-- Builds all task cards from TASK_DATA on first open. Clears any previous cards first.
local function BuildCards(PlayerData: table)
    -- Clear old cards (leave Template untouched)
    for _, Child in ipairs(ScrollingFrame:GetChildren()) do
        if Child:IsA("Frame") and Child.Name ~= "Template" then
            Child:Destroy()
        end
    end
    CardFrames = {}

    for i, TaskDef in ipairs(SETTINGS.TASK_DATA) do
        local CardFrame = TemplateFrame:Clone()
        CardFrame.Name = TaskDef.StatKey
        CardFrame.LayoutOrder = i
        CardFrame.Visible = true

        local MainFrame = CardFrame:FindFirstChild("MainFrame")
        local ProgressionTile = MainFrame and MainFrame:FindFirstChild("ProgressionTile")

        -- Apply category colors
        if MainFrame then
            MainFrame.BackgroundColor3 = TaskDef.Background
        end
        if ProgressionTile then
            ProgressionTile.BackgroundColor3 = TaskDef.ProgressBar
        end

        -- Start at zero size and tween to StandardSize for the entrance animation
        CardFrame.Size = UDim2.fromScale(0, 0)
        CardFrame.Parent = ScrollingFrame
        local StandardSize = CardFrame:GetAttribute("StandardSize") or UDim2.fromScale(0.8, 0.023)
        task.delay(i * 0.04, function()
            TweenService:Create(CardFrame, OpenTweenInfo, { Size = StandardSize }):Play()
        end)

        -- Set initial label/progress state
        RefreshCard(CardFrame, TaskDef, PlayerData)

        -- Wire Claim button
        local ClaimBtn = CardFrame:FindFirstChild("Claim")
        if ClaimBtn then
            ClaimBtn.MouseButton1Click:Connect(function()
                SOUND_MANAGER:PlayClick()
                ClaimBtn.Active = false
                ClaimTaskEvent:FireServer(TaskDef.StatKey)
            end)
        end

        CardFrames[TaskDef.StatKey] = CardFrame
    end
end

-- Polls for fresh player data and refreshes all visible cards. Runs while frame is open.
local function StartLiveUpdates()
    LiveUpdateThread = task.spawn(function()
        while FrameOpen do
            task.wait(2)
            if not FrameOpen then break end

            local PlayerData = GetPlayerDataFunction:InvokeServer()
            if not PlayerData then continue end

            for _, TaskDef in ipairs(SETTINGS.TASK_DATA) do
                local CardFrame = CardFrames[TaskDef.StatKey]
                if CardFrame and CardFrame.Parent then
                    RefreshCard(CardFrame, TaskDef, PlayerData)
                end
            end
        end
    end)
end

local function StopLiveUpdates()
    FrameOpen = false
    -- LiveUpdateThread will exit naturally on its next iteration check
end

-- Opens the frame, builds cards, and starts live updates
local function Open()
    if FrameOpen then return end
    FrameOpen = true

    -- Fetch fresh data to build the initial card state
    local PlayerData = GetPlayerDataFunction:InvokeServer()
    if not PlayerData then
        FrameOpen = false
        return
    end

    BuildCards(PlayerData)
    StartLiveUpdates()
end

-- Called when the frame closes (from CloseFrame in UI.client or Close button)
local function OnClose()
    StopLiveUpdates()
end

-- Re-activate claim buttons after a server response
local function OnClaimResponse(Response: string, PlayerData: table?)
    -- Re-enable all claim buttons (they were deactivated on click)
    for _, CardFrame in pairs(CardFrames) do
        local ClaimBtn = CardFrame:FindFirstChild("Claim")
        if ClaimBtn then
            ClaimBtn.Active = true
        end
    end

    if Response == "Claimed" and PlayerData then
        SOUND_MANAGER:PlayPurchase()
        -- Refresh all cards with the updated data
        for _, TaskDef in ipairs(SETTINGS.TASK_DATA) do
            local CardFrame = CardFrames[TaskDef.StatKey]
            if CardFrame and CardFrame.Parent then
                RefreshCard(CardFrame, TaskDef, PlayerData)
            end
        end
    elseif Response == "NotMet" then
        NotifyBindable:Fire("Keep going! Not there yet.", 1.5, Color3.fromRGB(255, 200, 0))
    elseif Response == "Complete" then
        NotifyBindable:Fire("All tiers complete!", 1.5, Color3.fromRGB(100, 255, 100))
    elseif Response == "RateLimit" then
        NotifyBindable:Fire("Slow down!", 1, Color3.fromRGB(255, 0, 0))
    end
end

-- // Events

-- Server confirms (or rejects) a claim
ClaimTaskEvent.OnClientEvent:Connect(OnClaimResponse)

-- Close button
CloseButton.MouseEnter:Connect(function()
    if not PlotTasksFrame.Visible then return end
    ButtonExpandBindable:Fire(CloseButton, 1.1)
end)
CloseButton.MouseLeave:Connect(function()
    if not PlotTasksFrame.Visible then return end
    ButtonDeflateBindable:Fire(CloseButton)
end)
CloseButton.MouseButton1Click:Connect(function()
    if not PlotTasksFrame.Visible then return end
    SOUND_MANAGER:PlayClick()
    OnClose()
    CloseFrameBindable:Fire(PlotTasksFrame)
end)

-- Hook into PlotTasksFrame visibility changes so live updates stop when UI closes it
PlotTasksFrame:GetPropertyChangedSignal("Visible"):Connect(function()
    if not PlotTasksFrame.Visible then
        StopLiveUpdates()
    else
        Open()
    end
end)
