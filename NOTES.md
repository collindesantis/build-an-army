# NOTES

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

- **Session-breaking, worth fixing:** the "server never answered" path in
  `LootCrates.client.luau` (the `State.Reward == nil` branch of `StartSpin`) calls
  `CloseCrateFrame()` from inside the spin thread itself, and `CloseCrateFrame` runs
  `task.cancel(SpinThread)` on that same running thread. Self-cancel throws, so the prompt
  re-arm and the "Crate didn't respond" notify never run, and `SpinState` is never cleared —
  `OnPromptTriggered`'s `if SpinState then return end` then blocks every crate for the rest
  of the session, with the reveal panel stuck open. Only reachable when a claim goes
  unanswered for 6s (lag / dropped remote). The other three `CloseCrateFrame` call sites are
  invoked from other threads and are correct. Fix = capture what's needed, then cancel last
  (or `SpinThread = nil` before cancelling and let the thread return).
- `LOOT_CRATES.Enabled` is only honored server-side. With it false, `Init()` never creates the
  remotes and the client blocks forever on `WaitForChild("CrateSpawn")` (infinite-yield warning).
  Harmless but the kill switch is half-wired — the client never checks `Enabled`.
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
