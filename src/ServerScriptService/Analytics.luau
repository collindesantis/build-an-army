-- // Analytics — launch instrumentation. Six native AnalyticsService custom events, server-only.
-- // Everything here exists to answer ONE question the presence metrics cannot: is anyone
-- // actually PLAYING, or is this a room of idle tabs earning offline? (kb-v5 L-001.)
-- // CCU and average session length are excluded on purpose — in an idle game they look
-- // identical for a hit and for a graveyard.

--[[
    THE SIX EVENTS  (six is the hard cap — a dashboard nobody can read is one nobody checks)

    AnalyticsService gives each custom event ONE numeric `value` plus AT MOST THREE string
    custom fields (Enum.AnalyticsCustomFieldKeys has exactly CustomField01/02/03 — verified
    against the live API, not assumed). Every event below therefore spends its `value` on the
    single number worth averaging, and its three fields on low-cardinality segmentation axes.
    Nothing here logs a userId; AnalyticsService segments by user natively.

    1. session_ping     value = 1 active / 0 idle   F1 active  F2 elapsed  F3 stage
       One per player per minute. Because value is 1/0, the dashboard's AVERAGE VALUE is
       literally the active-session fraction. That is the launch's headline number:
       >= 40% healthy, < 20% against a good CCU floor is the "looks alive, is dead" shape.
       F2 shows whether activity decays as sessions run long (the idle-drift shape).

    2. ftue_step        value = lifetime seconds played   F1 step  F2 seconds bucket  F3 session
       One-shot per player per step, FOREVER (persisted in PlayerData.Analytics.FtueFired),
       so the funnel counts players and not sessions. Also mirrored to
       LogOnboardingFunnelStepEvent, which renders real per-step conversion % in the
       dashboard's Funnels page for free and does not spend one of the six names.
       F2 exists because the dashboard averages `value` and a long tail wrecks a mean —
       the bucket counts let you read a MEDIAN by eye, which is what the spec asked for.

    3. session_end      value = active minutes   F1 stage  F2 earn/active-min  F3 sink %
       Drops totalMin and the raw credit numbers the original spec listed — six numbers do
       not fit three fields. totalMin is a presence metric the spec says to ignore, and the
       active fraction already comes from session_ping. What survives is what answers
       "does reward-per-hour collapse mid-game": earn rate and sink rate, segmented by stage.

    4. purchase_result  value = Robux price   F1 sku  F2 outcome  F3 first/repeat buyer
       Sits alongside native purchase analytics; it adds the two things native does not give:
       FAILED grants, and the repeat-buyer count (the whale signal).

    5. guardrail        value = 1   F1 kind  F2 detail  F3 sku
       Save failures and receipt retries. The money path and the data path are the two
       systems that must never fail publicly, so they get counters, not just warn() lines.

    6. crate_event      value = 1 (lifecycle) / active minutes (session rollup)
                        F1 kind  F2 reward or crates-opened bucket  F3 stage
       The falling crates are the owner's one experimental addition, so it ships with a
       readout. spawn vs open counts give the crate funnel; the F1="session" rows carry
       active minutes bucketed by how many crates that session opened, so
       "average value by F2" IS the did-crates-change-the-session comparison.
       READ THE CAVEAT IN NOTES.md FIRST — the client claim path has a known self-cancel bug.

    ACTIVITY PROXY
    Server-observable intent only. Every client->server RemoteEvent is tapped generically;
    RemoteFunctions are marked at their handlers, EXCEPT the three read-only ones
    (GetPlayerData / GetPlotName / GetStock). GetPlayerData in particular is polled every
    2s by PlotTasks while its frame is open, so counting it would mark a parked AFK player
    "active" forever and destroy the one metric this module exists to produce.
]]

-- // Define
local Analytics = {}

-- // Services
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Modules
local SETTINGS = require(ReplicatedStorage:WaitForChild("Settings"))
local Data = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Data"))

-- // Variables
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local F1 = Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local F2 = Enum.AnalyticsCustomFieldKeys.CustomField02.Name
local F3 = Enum.AnalyticsCustomFieldKeys.CustomField03.Name

local PING_INTERVAL = 60 -- seconds between pings per player (one ping == one session minute)
local SCHEDULER_TICK = 5 -- how often the shared scheduler checks for due pings

-- Per-player session accumulators, keyed by Player.Name to match every other server module.
local Sessions = {}

-- RemoteEvents already tapped for the activity proxy (guards against double-connecting).
local TappedRemotes = {}

-- Robux price per product/gamepass id, built from SETTINGS at Init (never a web call).
local PriceById = {}

-- Read-only remotes that must NEVER count as activity. GetPlayerData is polled on a 2s timer
-- by PlotTasks.client while its frame is open, so counting it would mark a player who parked
-- with that frame open "active" for their whole session; the other two are join-time lookups.
-- All three are currently RemoteFunctions, which the generic tap skips anyway — this list is
-- the guard for the day one of them is reworked into a RemoteEvent.
local ACTIVITY_IGNORED_REMOTES = {
    ["GetPlayerData"] = true,
    ["GetPlotName"] = true,
    ["GetStock"] = true,
}

-- FTUE funnel, in order. The index is the step number sent to the native onboarding funnel,
-- so entries may be appended but never reordered or removed.
local FTUE_STEPS = {
    "first_soldier",
    "first_activate",
    "first_collect",
    "lane4_unlock",
    "rebirth_1",
    "rebirth_2",
}

local FTUE_STEP_NUMBERS = {}
for Index, StepKey in ipairs(FTUE_STEPS) do
    FTUE_STEP_NUMBERS[StepKey] = Index
end

-- Bucket edges/labels. Kept coarse on purpose: every extra label is another row on a phone.
local ELAPSED_EDGES = {5, 15, 30, 60}
local ELAPSED_LABELS = {"0-4m", "5-14m", "15-29m", "30-59m", "60m+"}

local FTUE_EDGES = {60, 300, 900, 1800, 3600}
local FTUE_LABELS = {"0-1m", "1-5m", "5-15m", "15-30m", "30-60m", "60m+"}

local EARN_EDGES = {1, 100, 1000, 10000, 100000}
local EARN_LABELS = {"0", "1-99", "100-999", "1k-9k", "10k-99k", "100k+"}

local SINK_EDGES = {1, 25, 50, 75, 100}
local SINK_LABELS = {"0%", "1-24%", "25-49%", "50-74%", "75-99%", "100%+"}

local CRATE_COUNT_LABELS = {"opened_0", "opened_1", "opened_2", "opened_3plus"}

-- // Local helpers

-- Returns the label for the first edge the value falls under; the last label is the overflow.
local function BucketLabel(Value: number, Edges: {number}, Labels: {string}): string
    for Index, Edge in ipairs(Edges) do
        if Value < Edge then
            return Labels[Index]
        end
    end
    return Labels[#Labels]
end

-- Compact progression token ("r1_l5") — the segmentation axis for every session-level event.
local function StageToken(PlayerData: table?): string
    if not PlayerData then return "unknown" end

    local Unlocks = PlayerData.Plot and PlayerData.Plot.Unlocks or {}
    local Lanes = 0
    for Lane = 1, 8 do
        if Unlocks["Slot" .. Lane] then
            Lanes += 1
        end
    end

    return "r" .. tostring(PlayerData.Rebirths or 0) .. "_l" .. tostring(Lanes)
end

-- Lifetime seconds this player has played, including the current session so far.
local function LifetimePlaySeconds(PlayerData: table?, State: table?): number
    local Saved = 0
    if PlayerData and PlayerData.Stats and type(PlayerData.Stats.PlayTimeSeconds) == "number" then
        Saved = PlayerData.Stats.PlayTimeSeconds
    end
    if not State then return Saved end
    return Saved + math.max(0, os.clock() - State.JoinClock)
end

-- Lazily creates the server-only analytics record on a player's save.
local function EnsureAnalyticsRecord(PlayerData: table): table
    if not PlayerData.Analytics then
        PlayerData.Analytics = {}
    end
    if not PlayerData.Analytics.FtueFired then
        PlayerData.Analytics.FtueFired = {}
    end
    if type(PlayerData.Analytics.PaidCount) ~= "number" then
        PlayerData.Analytics.PaidCount = 0
    end
    return PlayerData.Analytics
end

-- The one funnel every custom event goes through. pcall'd because telemetry must never be
-- able to break gameplay, and AnalyticsService accepts bad input silently rather than erroring.
local function LogEvent(Player: Player, EventName: string, Value: number, D1: string?, D2: string?, D3: string?)
    if not Player then return end

    local Fields = {}
    if D1 then Fields[F1] = D1 end
    if D2 then Fields[F2] = D2 end
    if D3 then Fields[F3] = D3 end

    local Success, Err = pcall(function()
        AnalyticsService:LogCustomEvent(Player, EventName, Value, Fields)
    end)
    if not Success then
        warn("[Analytics] " .. EventName .. " failed: " .. tostring(Err))
    end
end

-- Emits one session_ping and folds the result into the session's active/idle minute counters.
-- F1 is three-valued, not two, and that is the most important detail in this module:
--   "active"       -- fired a remote: opened a UI, bought, upgraded, claimed. Real intent.
--   "collect_only" -- nothing but collect-pad pickups this minute.
--   "idle"         -- nothing at all.
-- A character parked on a collect pad re-triggers its Touched handler every debounce as cash
-- accrues, so pad pickups alone CAN be produced by an AFK player standing still. Both count
-- as active in `value` (the spec's definition), but splitting them out is what lets the owner
-- tell a parked farmer from an engaged player instead of taking the fraction on faith.
local function LogPing(Player: Player, State: table)
    local HadIntent = State.ActiveSinceLastPing
    local HadCollect = State.CollectSinceLastPing
    State.ActiveSinceLastPing = false
    State.CollectSinceLastPing = false

    -- Only active minutes are accumulated; idle minutes are the complement and are already
    -- countable straight off the ping stream (count of F1="idle" rows).
    local Active = HadIntent or HadCollect
    if Active then
        State.ActiveMinutes += 1
    end

    local Label = "idle"
    if HadIntent then
        Label = "active"
    elseif HadCollect then
        Label = "collect_only"
    end

    -- Refresh the shutdown snapshot while data is definitely still in memory (see EndSession).
    local PlayerData = Data.Get(Player)
    local Stage = StageToken(PlayerData)
    State.LastStage = Stage
    if PlayerData and PlayerData.Stats and type(PlayerData.Stats.CreditsEarned) == "number" then
        State.LastCreditsEarned = PlayerData.Stats.CreditsEarned
    end

    local ElapsedMinutes = math.floor((os.clock() - State.JoinClock) / 60)
    LogEvent(
        Player,
        "session_ping",
        Active and 1 or 0,
        Label,
        BucketLabel(ElapsedMinutes, ELAPSED_EDGES, ELAPSED_LABELS),
        Stage
    )
end

-- Connects one RemoteEvent to the activity proxy. Server->client fires do not raise
-- OnServerEvent, so this only ever sees genuine client-initiated intent.
local function TapRemoteEvent(Event: Instance)
    if not Event:IsA("RemoteEvent") then return end
    if ACTIVITY_IGNORED_REMOTES[Event.Name] then return end
    if TappedRemotes[Event] then return end

    TappedRemotes[Event] = true
    Event.OnServerEvent:Connect(function(Player: Player)
        Analytics.MarkActive(Player)
    end)
end

-- Builds the product-id -> Robux price map from SETTINGS so purchase_result never needs
-- a GetProductInfo web call inside the receipt path.
local function BuildPriceMap()
    for _, Entry in pairs(SETTINGS.SOLDIER_DATA) do
        if type(Entry.RobuxProductId) == "number" and Entry.RobuxProductId ~= 0 then
            PriceById[Entry.RobuxProductId] = Entry.RobuxPrice or 0
        end
    end
    for _, Pack in pairs(SETTINGS.CASH_PACKS) do
        PriceById[Pack.ProductId] = Pack.RobuxPrice
    end
    PriceById[SETTINGS.STARTER_PACK.ProductId] = SETTINGS.STARTER_PACK.RobuxPrice
    PriceById[SETTINGS.COMMANDER_PASS.ProductId] = SETTINGS.COMMANDER_PASS.RobuxPrice
end

-- // Module functions

-- Starts a player's session accumulators. Called from OnPlayerAdded once data has loaded.
function Analytics.SetupPlayer(Player: Player, PlayerData: table, NewPlayer: boolean)
    local EarnedAtJoin = 0
    if PlayerData.Stats and type(PlayerData.Stats.CreditsEarned) == "number" then
        EarnedAtJoin = PlayerData.Stats.CreditsEarned
    end

    Sessions[Player.Name] = {
        JoinClock = os.clock(),
        NextPingAt = os.clock() + PING_INTERVAL,
        ActiveSinceLastPing = false,
        CollectSinceLastPing = false,
        ActiveMinutes = 0,
        CreditsEarnedAtJoin = EarnedAtJoin,
        CreditsSpent = 0,
        -- Refreshed on every ping so a shutdown that clears PlayerData before we read it
        -- still produces a usable session_end (see EndSession).
        LastStage = StageToken(PlayerData),
        LastCreditsEarned = EarnedAtJoin,
        CratesSpawned = 0,
        CratesOpened = 0,
        FirstSession = NewPlayer and true or false,
    }
end

-- Flags the player as active for the current ping window. The proxy is only "spoofable"
-- by actually doing things, which is exactly the point.
function Analytics.MarkActive(Player: Player)
    local State = Player and Sessions[Player.Name]
    if not State then return end
    State.ActiveSinceLastPing = true
end

-- Flags a collect-pad pickup. Counts as active, but is tracked separately from real intent
-- because standing still on a pad produces it (see LogPing).
function Analytics.MarkCollect(Player: Player)
    local State = Player and Sessions[Player.Name]
    if not State then return end
    State.CollectSinceLastPing = true
end

-- Records credits leaving the player's balance, for session_end's sink ratio.
function Analytics.RecordSpend(Player: Player, Amount: number)
    local State = Player and Sessions[Player.Name]
    if not State or type(Amount) ~= "number" or Amount <= 0 then return end
    State.CreditsSpent += Amount
end

-- Logs an FTUE step exactly once per player, ever. Timing is LIFETIME seconds played rather
-- than seconds-since-join, so a funnel spanning several sessions still reads correctly;
-- for a player who does it all in one sitting the two are identical.
function Analytics.LogFtueStep(Player: Player, StepKey: string)
    local StepNumber = FTUE_STEP_NUMBERS[StepKey]
    if not StepNumber then
        warn("[Analytics] Unknown FTUE step: " .. tostring(StepKey))
        return
    end

    local PlayerData = Data.Get(Player)
    if not PlayerData then return end

    local Record = EnsureAnalyticsRecord(PlayerData)
    if Record.FtueFired[StepKey] then return end
    Record.FtueFired[StepKey] = true

    -- DontSave: this rides along on the next real write (purchase, unlock, logout), the same
    -- reasoning TaskManager.AddStat uses. A step is never worth its own DataStore write.
    Data.Set(Player, PlayerData, true)

    local State = Sessions[Player.Name]
    local Seconds = LifetimePlaySeconds(PlayerData, State)

    LogEvent(
        Player,
        "ftue_step",
        math.floor(Seconds),
        StepKey,
        BucketLabel(Seconds, FTUE_EDGES, FTUE_LABELS),
        (State and State.FirstSession) and "first_session" or "later_session"
    )

    -- Mirror into the native onboarding funnel: free per-step conversion %, and it does not
    -- consume one of the six custom event names.
    local Success, Err = pcall(function()
        AnalyticsService:LogOnboardingFunnelStepEvent(Player, StepNumber, StepKey)
    end)
    if not Success then
        warn("[Analytics] onboarding funnel step failed: " .. tostring(Err))
    end
end

-- Logs the outcome of one Robux purchase attempt. Sku is the ProductConfig friendly name.
function Analytics.LogPurchase(Player: Player, Sku: string, ProductId: number?, Success: boolean)
    Analytics.MarkActive(Player)

    local Price = (ProductId and PriceById[ProductId]) or 0

    -- Repeat-buyer label comes from our own lifetime counter, so it is exact and does not
    -- depend on how many receipt ids happen to be retained in the save.
    local BuyerLabel = "first"
    local PlayerData = Data.Get(Player)
    if PlayerData then
        local Record = EnsureAnalyticsRecord(PlayerData)
        if (Record.PaidCount or 0) >= 1 then
            BuyerLabel = "repeat"
        end
        if Success then
            Record.PaidCount = (Record.PaidCount or 0) + 1
            Data.Set(Player, PlayerData, true)
        end
    end

    LogEvent(Player, "purchase_result", Price, Sku, Success and "success" or "fail", BuyerLabel)
end

-- Counts a health-path failure. Kind is "save_fail" or "receipt_retry"; Detail is the reason.
-- Player may be nil (a receipt can arrive with nobody to attribute it to), in which case
-- AnalyticsService has no player to bill the event to and we can only warn.
function Analytics.LogGuardrail(Kind: string, Detail: string, Player: Player?, Sku: string?)
    if not Player then
        warn("[Analytics] guardrail (unattributable) " .. tostring(Kind) .. ": " .. tostring(Detail))
        return
    end
    LogEvent(Player, "guardrail", 1, Kind, Detail, Sku or "-")
end

-- Counts a crate dropping for a player (the denominator of the crate funnel).
function Analytics.LogCrateSpawn(Player: Player)
    local State = Sessions[Player.Name]
    if State then
        State.CratesSpawned += 1
    end
    LogEvent(Player, "crate_event", 1, "spawn", "-", StageToken(Data.Get(Player)))
end

-- Counts a crate the server actually paid out (the numerator of the crate funnel).
function Analytics.LogCrateOpen(Player: Player, RewardKind: string?)
    local State = Sessions[Player.Name]
    if State then
        State.CratesOpened += 1
    end
    LogEvent(Player, "crate_event", 1, "open", string.lower(tostring(RewardKind or "none")), StageToken(Data.Get(Player)))
end

-- Counts a claim the server rejected (stale, evicted, or forged ticket).
function Analytics.LogCrateStale(Player: Player, Reason: string)
    LogEvent(Player, "crate_event", 1, "stale", string.lower(tostring(Reason)), StageToken(Data.Get(Player)))
end

-- Emits session_end plus the crate session rollup. Idempotent: clears state so a
-- PlayerRemoving and a BindToClose flush cannot double-count the same session.
-- MUST run before Data.Remove, while PlayerData is still in memory.
function Analytics.EndSession(Player: Player)
    local State = Sessions[Player.Name]
    if not State then return end
    Sessions[Player.Name] = nil

    -- Data.luau registers its own BindToClose, and callback ordering is not guaranteed, so on
    -- a server shutdown PlayerData may already be gone. Fall back to the last ping's snapshot
    -- rather than emitting a session_end with "unknown" stage and zero earnings.
    local PlayerData = Data.Get(Player)
    local Stage = PlayerData and StageToken(PlayerData) or State.LastStage or "unknown"

    -- Gameplay credit inflow only (kills + crates, via Stats.CreditsEarned). Idle rewards,
    -- task rewards and Robux grants are deliberately excluded so this reads as the ACTIVE
    -- reward rate — which is what "does reward-per-hour collapse mid-game" is asking.
    local EarnedNow = State.LastCreditsEarned or State.CreditsEarnedAtJoin
    if PlayerData and PlayerData.Stats and type(PlayerData.Stats.CreditsEarned) == "number" then
        EarnedNow = PlayerData.Stats.CreditsEarned
    end
    local Earned = math.max(0, EarnedNow - State.CreditsEarnedAtJoin)

    -- Per active minute, not per wall-clock minute: an idle tab must not dilute the rate.
    local EarnPerActiveMinute = 0
    if State.ActiveMinutes > 0 then
        EarnPerActiveMinute = Earned / State.ActiveMinutes
    end

    local SinkPercent = 0
    if Earned > 0 then
        SinkPercent = (State.CreditsSpent / Earned) * 100
    elseif State.CreditsSpent > 0 then
        SinkPercent = 100 -- spent from a prior session's balance
    end

    LogEvent(
        Player,
        "session_end",
        State.ActiveMinutes,
        Stage,
        BucketLabel(EarnPerActiveMinute, EARN_EDGES, EARN_LABELS),
        BucketLabel(SinkPercent, SINK_EDGES, SINK_LABELS)
    )

    -- Crate session rollup. Average value by F2 answers the experiment's real question:
    -- did a session that opened a crate look different from one that did not?
    local CountLabel = CRATE_COUNT_LABELS[math.min(State.CratesOpened + 1, #CRATE_COUNT_LABELS)]
    LogEvent(Player, "crate_event", State.ActiveMinutes, "session", CountLabel, Stage)
end

-- Wires the activity proxy, builds the price map, and starts the shared ping scheduler.
-- Call LAST from the server bootstrap, so every remote already exists to be tapped.
function Analytics.Init()
    BuildPriceMap()

    -- Tap every client->server RemoteEvent, now and in future. RemoteFunctions cannot be
    -- tapped this way (OnServerInvoke is a single settable callback owned by its module),
    -- so those carry explicit MarkActive calls at their handlers.
    for _, Child in ipairs(Remotes:GetChildren()) do
        TapRemoteEvent(Child)
    end
    Remotes.ChildAdded:Connect(TapRemoteEvent)

    -- One scheduler for every player, same shape as CrateManager's.
    task.spawn(function()
        while true do
            task.wait(SCHEDULER_TICK)
            local Now = os.clock()
            for _, Player in ipairs(Players:GetPlayers()) do
                local State = Sessions[Player.Name]
                if State and Now >= State.NextPingAt then
                    State.NextPingAt = Now + PING_INTERVAL
                    LogPing(Player, State)
                end
            end
        end
    end)

    -- Shutdown flush: PlayerRemoving is not guaranteed to run for everyone on a server close,
    -- and a session we never close is a session missing from every session_end aggregate.
    game:BindToClose(function()
        for _, Player in ipairs(Players:GetPlayers()) do
            Analytics.EndSession(Player)
        end
    end)
end

-- // Return
return Analytics
