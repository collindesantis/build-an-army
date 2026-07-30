# NOTES

## Analytics layer — shipped 2026-07-30

`src/ServerScriptService/Analytics.luau` → `ServerScriptService.Server.Analytics` (ModuleScript).
Six native `AnalyticsService` custom events, no external infrastructure. The module header is the
full spec; this section is the operational summary.

### Reading it on a phone

| Want | Where |
|---|---|
| **Active-session fraction** (the headline; >= 40% healthy, < 20% = "looks alive, is dead") | `session_ping` → **average value**. Value is 1/0, so the average *is* the fraction. |
| Parked farmer vs engaged player | `session_ping` → breakdown by CustomField01: `active` (fired a remote) / `collect_only` (only pad pickups — an AFK character on a pad produces these) / `idle`. |
| Does engagement decay in long sessions | `session_ping` → CustomField02 (elapsed bucket). |
| % of sessions with >= 3 active minutes | `session_end` → share of rows with value >= 3. |
| FTUE conversion per step | **Funnels page** (mirrored via `LogOnboardingFunnelStepEvent`), or `ftue_step` counts by CustomField01. |
| Median seconds per FTUE step | `ftue_step` → CustomField02 bucket counts. Read the median off the distribution; the mean is skewed by the tail. |
| Reward-per-hour collapse | `session_end` → CustomField02 (earn per *active* minute) split by CustomField01 (stage `r0_l3`…). |
| Economy sink health | `session_end` → CustomField03 (spent as % of earned). |
| Revenue by item / whales | `purchase_result` → sum of value by CustomField01 (sku); CustomField03 = `first`/`repeat`. |
| Purchase *failures* (native analytics never shows these) | `purchase_result` → CustomField02 = `fail`. |
| Money/data path health | `guardrail` → counts by CustomField01 (`save_fail` / `receipt_retry`) and CustomField02 (reason). Should be flat zero. |
| Crate funnel | `crate_event` → count of CustomField01 `spawn` vs `open` vs `stale`. |
| Did crates change the session | `crate_event` filtered to CustomField01 = `session`, **average value** (= active minutes) by CustomField02 (`opened_0` / `opened_1` / …). |

Deliberately absent, per plan: like ratio, absolute CCU, average session length. Any per-SKU
read with n < 30 is noise.

### Platform constraint that reshaped the spec

`AnalyticsService:LogCustomEvent(player, name, value, fields)` allows **one numeric value and
exactly three string custom fields** (`Enum.AnalyticsCustomFieldKeys` has only CustomField01-03 —
verified against the live API). The spec's six-number `session_end` does not fit. What was kept
is documented in the module header; `totalMin` and the raw credit totals were dropped (totalMin
is a presence metric the plan says to ignore, and the active fraction comes from `session_ping`).

Also: **`LogCustomEvent` never throws on bad input** — a wrong field key or a 4th field is
dropped silently. Every call is funnelled through one `LogEvent` helper for that reason. Events
only reach the dashboard from a published place, not from Studio.

### Deviations from the written spec, all deliberate

- `session_ping`'s active flag is **three-valued** (`active` / `collect_only` / `idle`), not two.
  A character parked on a collect pad re-fires its `Touched` handler every debounce as cash
  accrues, so pad pickups alone are producible while standing still. Both still count as active
  in `value`, but the split is what makes the fraction auditable instead of taken on faith.
- `ftue_step` timing is **lifetime seconds played**, not seconds-since-join, so a funnel spanning
  several sessions reads correctly. Identical for a player who does it in one sitting.
- `first_soldier` fires on **cash** purchases only — a first soldier arriving via Robux or a crate
  is not the free-path milestone the funnel measures.
- `first_activate` is hooked on `PlotManager:Activate` (manual + AutoEquip), not `SetSoldier`, so
  restoring a returning player's saved lanes on join never counts as a first activation. Note
  AutoEquip is on by default, so in practice this step fires moments after `first_soldier`.
- `session_end`'s `creditsEarned` is the `Stats.CreditsEarned` delta (kills + crates). Idle
  rewards, task rewards and Robux grants are excluded on purpose, so the number reads as the
  *active* reward rate.

### Known limits

- Any client can `FireServer()` on any RemoteEvent to fake activity. The plan accepts this
  ("only spoofable by actually doing things"); firing a bare remote is in fact cheaper than
  playing, so treat the fraction as an upper bound if the game ever attracts exploiters.
- Sessions shorter than 60s never ping, so they land in `session_end` with 0 active minutes.
- FTUE steps for saves that predate this module backfill with a bogus timestamp on the player's
  next session. Filter with CustomField03 = `first_session`. Pre-launch this is only test saves.
- `PaidCount` / `FtueFired` are written with `DontSave` and ride the next real save, so a server
  crash can lose the most recent step or purchase flag. Chosen over a DataStore write per event.
- `PlayerData.Analytics` replicates to the client with the rest of `PlayerData` (via `LoadPlayer`
  / `GetPlayerData`). Nothing sensitive belongs in it.

### Verification

No TestEZ specs exist in this repo yet, so the logic was verified out-of-band: the module was
run against a stubbed Roblox surface (fake `AnalyticsService`, `Data`, coroutine-driven ping
scheduler, controllable `os.clock`) with 64 assertions covering ping accounting and flag reset,
bucket edges, FTUE one-shot + step numbering, purchase pricing and first/repeat labelling,
guardrail shapes, crate funnel, `session_end` math (including divide-by-zero and spend-from-prior-
balance), `EndSession` idempotency, the shutdown snapshot fallback, and the <= 3-field /
<= 6-name budgets. All pass. Worth re-landing as a TestEZ spec if test infrastructure ever
arrives — the harness was scratch, not committed.

## Falling-crate (supply crate) system — place-file assets

Recovered into source control 2026-07-30. Scripts live in `src/`:
- `src/ServerScriptService/CrateManager.luau` → `ServerScriptService.Server.CrateManager` (ModuleScript)
- `src/StarterPlayerScripts/LootCrates.client.luau` → `StarterPlayerScripts.Client.LootCrates` (LocalScript)
- `SETTINGS.LOOT_CRATES` block → tail of `src/ReplicatedStorage/init.luau` (before `return SETTINGS`)
- Wiring in `src/ServerScriptService/init.server.luau`: require (line 22), `CrateManager.SetupPlayer(Player)`
  in OnPlayerAdded ("1b-ii"), `CrateManager.CleanupPlayer(Player.Name)` in OnPlayerRemoving ("0a-ii"),
  `CrateManager.Init()` after `TransactionManager.Initialize()`.

The two assets below CANNOT live in src/ — they are instances in the place file only.
Rebuild spec if the place is ever lost (full property dump captured at recovery):

### ReplicatedStorage.LootCrate (Model, PrimaryPart = Body, no attributes)

Template is parked near (0, 500, 0); the client PivotTo()s clones, so stored CFrames don't matter —
what matters is part offsets relative to Body.

- **Body** [Part]: Size 4,3,4. Color (0.925, 0.706, 0.282) gold. Plastic. Anchored = TRUE,
  CanCollide = false. Children:
  - 9 WeldConstraints, all Part0 = Body, Part1 = Lid, StrapA, StrapB, Beacon,
    Parachute.Canopy, and each of the 4 Parachute.Ropes
  - **Sparkle** [ParticleEmitter]: Enabled = false (client enables on landing),
    Texture rbxasset://textures/particles/sparkles_main.dds, Rate 5, Lifetime 0.8–1.4,
    Speed 1.5–2.5, SpreadAngle 45,45, LightEmission 0.8, EmissionDirection Top
  - **Poof** [ParticleEmitter]: Enabled = false (client :Emit()s on land/claim), same texture,
    Rate 0, Lifetime 0.4–0.8, Speed 6–12, SpreadAngle 180,60, LightEmission 0.2, EmissionDirection Top
  - **PointLight**: Color (1, 0.851, 0.259), Range 10, Brightness 1
  - **ProximityPrompt**: ActionText "Open", ObjectText "Supply Crate", HoldDuration 0,
    MaxActivationDistance 10, Enabled = false (client arms on landing), RequiresLineOfSight = false
- **Lid** [Part]: 4.3, 0.7, 4.3. Navy (0.157, 0.196, 0.314). Plastic. Unanchored, CanCollide false.
  Centered on Body, +1.85 Y.
- **StrapA** [Part]: 0.6, 3.04, 4.04. Same navy. Centered on Body (cross strap, X-oriented).
- **StrapB** [Part]: 4.04, 3.04, 0.6. Same navy. Centered on Body (cross strap, Z-oriented).
- **Beacon** [Part]: 22, 0.5, 0.5. Neon. Gold (1, 0.851, 0.259). Transparency = 1 (hidden until
  landing; client tweens to 0.8). Rotated 90° so it stands vertical, +12.5 Y above Body.
  Unanchored, CanCollide false.
- **Parachute** [Model]:
  - **Canopy** [Part]: 7, 2.4, 7. Red (0.863, 0.196, 0.196). Plastic. +5.4 Y above Body.
    Child **Mesh** [SpecialMesh]: MeshType Sphere, Scale 1,1,1, no MeshId/TextureId.
  - **Rope** ×4 [Part]: 3.105, 0.12, 0.12. White (0.941, 0.941, 0.941). Plastic. Angled ~45°
    from canopy corners to Body corners (offsets ±2.2, +2.9 Y, ±2.2).
  All parachute parts unanchored, CanCollide false; held by the Body WeldConstraints.

### StarterGui.Frames.CrateFrame (Frame, sibling of the other UI frames)

Frames ScreenGui itself: DisplayOrder 0, ResetOnSpawn true, IgnoreGuiInset false.
CrateFrame: Size {1,0},{1,0}, Visible = false, no attributes. Children:

- **Dim** [TextButton]: full screen {1,0},{1,0}, black, BackgroundTransparency 0.45, Text "",
  ZIndex 1, Active = true. (Not wired to any handler — clicking it does nothing. Known rough edge.)
- **Panel** [Frame]: Size {0.44,0},{0.5,0}, Position {0.5,0},{0.5,0}, AnchorPoint 0.5,0.5,
  cream (1, 1, 0.851), ZIndex 2. Attribute `OriginSize` (UDim2) = {0.44,0},{0.5,0} — the client
  reads this for the open/close tweens; the frame WILL mis-scale without it.
  Children: UIStroke (Thickness 4, black), UIGradient (Rotation 90, white), and:
  - **LabelBackground** [Frame]: {1,0},{0.12,0} top strip, gold (1, 0.851, 0.259), ZIndex 2,
    UIStroke 4, UIGradient (Rotation 90)
  - **Label** [TextLabel]: {0.86,0},{0.09,0}, "SUPPLY CRATE", FredokaOne, TextScaled, white,
    BackgroundTransparency 1, ZIndex 3, UIStroke 4
  - **Close** [TextButton]: {0.07,0},{0.09,0} top-right, red (1, 0.4, 0.4), Text "", ZIndex 3,
    UIStroke 4, UIGradient; child **X** [TextLabel] "X" FredokaOne, ZIndex 4, UIStroke 3
  - **ReelWindow** [Frame]: {0.88,0},{0.42,0} at {0.5,0},{0.4,0}, dark slate
    (0.247, 0.259, 0.345), ZIndex 2, **ClipsDescendants = TRUE** (the reel effect breaks without
    this), UIStroke 4. Children:
    - **Strip** [Frame]: {1,0},{1,0}, BackgroundTransparency 1, ZIndex 3, ClipsDescendants false.
      Reel tiles are built into this at runtime by the client.
    - **Pointer** [Frame]: {0,6},{1,0}, AnchorPoint 0.5,0, gold, ZIndex 5, UIStroke 2, UIGradient
  - **ResultLabel** [TextLabel]: {0.94,0},{0.11,0} at {0.5,0},{0.72,0}, Text "", FredokaOne,
    TextScaled, BackgroundTransparency 1, ZIndex 3, UIStroke 3
  - **Collect** [TextButton]: {0.34,0},{0.12,0} at {0.5,0},{0.885,0}, green
    (0.216, 0.831, 0.216), "COLLECT", FredokaOne, Visible = false, ZIndex 3, UIGradient.
    Has TWO UIStroke children (Thickness 4 and 3) — duplicate, known rough edge.

### Remotes — created at runtime, nothing to pre-build

`CrateManager.Init()` creates these RemoteEvents under `ReplicatedStorage.Remotes` if missing
(`EnsureRemoteEvent`), so a rebuilt place needs nothing: **CrateSpawn**, **CrateDespawn**,
**CrateClaim**, **CrateReward**. The client WaitForChild()s them at startup, so Init must run
before clients finish loading (it does — Init runs at server startup).

### Known rough edges (reported, deliberately not fixed)

- **FIXED 2026-07-30 (`SpinThread = nil` before `CloseCrateFrame()`).** Was session-breaking:
  the "server never answered" path in
  `LootCrates.client.luau` (the `State.Reward == nil` branch of `StartSpin`) called
  `CloseCrateFrame()` from inside the spin thread itself, and `CloseCrateFrame` runs
  `task.cancel(SpinThread)` on that same running thread. Self-cancel throws, so the prompt
  re-arm and the "Crate didn't respond" notify never run, and `SpinState` is never cleared —
  `OnPromptTriggered`'s `if SpinState then return end` then blocks every crate for the rest
  of the session, with the reveal panel stuck open. Only reachable when a claim goes
  unanswered for 6s (lag / dropped remote). The other three `CloseCrateFrame` call sites are
  invoked from other threads and are correct. Fix = capture what's needed, then cancel last
  (or `SpinThread = nil` before cancelling and let the thread return).
  **Affects the crate telemetry:** the bug is client-display only — the server already granted
  the reward and `crate_event` will log `open` — so `spawn`→`open` conversion stays clean, but
  every victim silently stops opening crates for the rest of the session. That pushes them into
  `opened_0` / low-open buckets and biases the "did crates change the session" comparison
  DOWNWARD. Fix this before reading the crate experiment as a verdict on the feature.
- **FIXED 2026-07-30.** `LOOT_CRATES.Enabled` was only honored server-side. With it false,
  `Init()` never creates the
  remotes and the client blocked forever on `WaitForChild("CrateSpawn")` (infinite-yield warning).
  The client now checks `Config.Enabled` (and `Config` itself) and returns before it touches
  `ReplicatedStorage.Remotes`, so the kill switch is fully wired from one flag.
- `Dim` backdrop button is inert (no click-to-close).
- `Collect` button has a duplicate UIStroke.
- Client declares `GetPlayerDataFunction` but never calls it (dead variable).
- Client handles a CrateDespawn `"All"` broadcast the server never sends (dead path, harmless).
- Server prints `[CrateManager]` debug lines on every drop and claim — noisy for launch.
- `PlayerStates` keyed by `Player.Name` instead of the Player object.
- `CratesOpened` stat is incremented via TaskManager but has no TASK_DATA milestone and is not
  in DEFAULT_DATA.Stats (AddStat lazily creates the key; harmless, but invisible to players).
- `CrateManager.ForceSpawn` is an open testing hook (server-side only, no remote to it).

## Launch findings — reported, NOT fixed (2026-07-30)

Found while doing the file-only launch-blocker pass. Each needs a decision that wasn't mine
to make, so nothing here was touched.

- **Akimbo and Shadow Ops have the same broken fire path Dualie had.** Both are
  `WeaponType = "Dual"` with `Weapon = "M4"`. The Dual branch in `PlotVisualizer` fires from
  `"Fire" .. FirePointIndex` (RewardLoop alternates it 1/2), but M4 only has `Fire` — so every
  shot hangs forever on `WaitForChild("Fire1")`. Akimbo is live-reachable: it's in `SHOP_ORDER`
  (cash-purchasable) and is a `LOOT_CRATES.SoldierRolls` drop. Shadow Ops is Robux-only.
  The Dualie fix doesn't transfer: `EquipWeapon` also needs `Animations[Weapon .. "Idle"]` on the
  soldier model, and Grunt has only `M4Idle`. So either point both at `Model = "Dualie"` +
  `Weapon = "DualM4"` (they render as Dualie clones, which at least matches "dual wielder"), or
  drop their `WeaponType` to `"Automatic"` (changes firing behaviour). Design call.
- **`WEAPON_DATA["DualM4"]` C0/C1 are byte-identical to `M4`'s.** The grip offsets were
  copy-pasted, never tuned for the two-gun model. Now that Dualie actually equips DualM4, this
  wants a visual check in Studio — it may float or clip.
- **`Model` is baked into inventory records at purchase time** (`ResolveSoldierModel` in
  `init.server.luau`, and `GrantSoldier` in `CrateManager`). Changing `SOLDIER_DATA.Dualie.Model`
  only affects newly bought/granted Dualies; ones already in a saved inventory keep
  `Model = "Grunt"`. Pre-launch this is only the team's test saves.
- **`CommanderPassRing` and `StarterPackRing` prompts are saved `Enabled = false`.** Both rings
  ARE mapped in `RING_TO_UI`, so those two monetization UIs are unreachable on a fresh plot but
  become reachable once a plot is recycled (`SetPlotPromptsEnabled(FreedPlot, true)`). That
  inconsistency predates this pass and is left alone — it sits next to the premium/VIP work.

## Four-fix pass — 2026-07-30 (2 landed, 2 BLOCKED)

Assigned four fixes. The two file-side ones are done and committed. **The two Studio-side ones
could not be done — the Studio MCP bridge is not answering.** They are still open.

### Tooling state found at the start of this pass (both premises were wrong)

- **Rojo was NOT serving this repo.** The task was handed over as "Rojo is serving into Studio A
  on port 34873, so `src/` edits reach the live place automatically." Port 34873 was
  connection-refused, there were **no listening sockets at all** in the container, no `rojo`
  process, and **no `rojo` binary on `PATH`** — so this was not a crashed daemon that could be
  restarted from here. Consequence: **the two client fixes below exist only in `src/` and are
  NOT in the place file.** Someone must start Rojo and sync, or hand-apply them in Studio,
  before either fix is live. Verify with `curl localhost:<port>/api/rojo` before believing any
  future "sync is live" claim.
- **`Roblox_Studio_A` MCP is down.** `get_studio_mode`, `run_code`, and `search_tree` all timed
  out (4 calls, 3 tools). Since every tool rides the same plugin queue, this reads as Studio not
  running or the plugin not polling 44755 rather than a busy queue. Bring-up steps are in
  `/git/pi-setup-repo/STUDIO-MCP-HANDOFF.md`.
- **`LAUNCH-PLAN.md` does not exist** anywhere in the repo, though `AGENTS.md` lists it first in
  Required References as "read before touching anything" and cites it for the cut line,
  monetization spec, and risk register. Same class of stale pointer as the `STUDIO.md` note.

### Still open — needs Studio, blocked on the bridge

- **`Players.MaxPlayers` is 50 against 6 plots.** Player 7 onward gets kicked "Server full."
  Should be **6**. This is place configuration, not a Rojo-managed property, so it cannot be
  fixed from `src/` — do it in Studio A Game Settings. Under paid week-one ad traffic this
  kicks exactly the players the ads bought.
- **`ServerScriptService.Script` (the MAKER dump script) still ships.** Studio-side only, not in
  the repo. Runs every server start, attempts an HTTP POST to `localhost:3001`, and dumps ~380
  lines to the console. Dev tool — must be deleted before launch.

## TransactionManager — quick usage guide

Built 2026-04-04 for handling Robux dev products + gamepasses.

### Adding a new product or gamepass

Edit `src/ServerScriptService/ProductConfig.luau`. Add an entry:

```lua
MyNewPack = {
    Type = "DevProduct",        -- or "Gamepass"
    Id = 123456789,             -- the real Roblox product/gamepass ID
    OnGrant = function(Player, PlayerData)
        PlayerData.leaderstats.Credits += 5000
    end,
}
```

That's it. `TransactionManager` picks it up on startup.

### Wiring a purchase button in Studio

On any TextButton or ImageButton in the store UI, set two attributes:
- `ProductId` (number) — the real Roblox ID
- `ProductType` (string) — `"DevProduct"` or `"Gamepass"`

Then from any client script:
```lua
local TransactionClient = require(LocalPlayer.PlayerScripts.Client.TransactionClient)
TransactionClient.BindButton(MyButton)
```

Or wire up every purchase button inside a frame at once (including dynamically-added ones):
```lua
TransactionClient.BindDescendants(StoreFrame)
```

### Querying gamepass ownership at runtime (for continuous effects)

```lua
local TransactionManager = require(ServerScriptService.Server.TransactionManager)
if TransactionManager.IsPassOwned(Player, "CommanderPass") then
    -- apply 2x multiplier, etc
end
```

The `OnGrant` callback in ProductConfig is for **one-time** effects only (e.g. unlock slot 7).
For continuous effects like "earn more credits forever while owning the pass", always query
`IsPassOwned` at runtime instead of putting the logic in `OnGrant`.

### Where granted purchases are tracked

Inside `PlayerData.Transactions`:
- `GrantedPurchases[PurchaseId] = true` — per-receipt dedupe for dev products
- `AppliedPasses[PassName] = true` — one-time gamepass grant flag

This field is lazily created if an old player's data doesn't have it. New players get it
from `DEFAULT_DATA` in `src/ReplicatedStorage/init.luau`.

### Security notes

- Grants happen server-side only, inside `MarketplaceService.ProcessReceipt`
- Unknown product IDs never return `PurchaseGranted` (Roblox retries forever until registered)
- Data-not-loaded scenarios return `NotProcessedYet` (Roblox retries)
- All `OnGrant` calls are pcalled; a throwing handler returns `NotProcessedYet`
- No RemoteEvents in the purchase flow — client calls `MarketplaceService` directly
