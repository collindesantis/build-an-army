-- // Settings, initialized by Collin DeSantis on 8-19-2025
-- // Holds all basic game data

local SETTINGS = {}

SETTINGS.DEFAULT_DATA = {
    -- Schema version. Bump alongside any migration logic in Data.luau:ApplyMigrations.
    ["_Version"] = 1,
    ["leaderstats"] = {
        ["Credits"] = 100
    },
    ["Plot"] = {
        ["Unlocks"] = {
            ["Slot1"] = true,
            ["Slot2"] = true,
            ["Slot3"] = true,
            ["Slot4"] = false,
            ["Slot5"] = false,
            ["Slot6"] = false,
            ["Slot7"] = false,
            ["Slot8"] = false
        }
    },
    ["Inventory"] = {
        ["ActiveSoldiers"] = {},
        ["SoldierInventory"] = {},
        ["ActiveTarget"] = "Target1",
        ["TargetInventory"] = {["Target1"] = true},
    },
    ["Settings"] = {
        ["AutoEquip"] = true,
        ["PotatoMode"] = false
    },
    ["Transactions"] = {
        ["GrantedPurchases"] = {},
        ["AppliedPasses"] = {}
    },
    ["Stats"] = {
        ["PlayTimeSeconds"] = 0,
        -- Highest rebirth count reached (never decreases, even if rebirth count is reset)
        ["HighestRebirth"] = 0,
        -- Lifetime counters used by Plot Tasks (never reset on rebirth)
        ["TargetsKilled"] = 0,
        ["CreditsEarned"] = 0,
        ["SoldiersPurchased"] = 0,
        ["TargetsUpgraded"] = 0,
        ["LanesUnlocked"] = 0,
    },
    -- Task tier progress: keyed by StatKey, value = number of tiers claimed so far.
    -- Entry only created when first tier is claimed, so absence = 0 claimed.
    ["Tasks"] = {},
    -- Analytics bookkeeping. Written only by the server; never reset by rebirth. It DOES ride
    -- along to the client inside LoadPlayer / GetPlayerData like the rest of PlayerData, so
    -- nothing sensitive belongs here.
    -- FtueFired[StepKey] = true once that funnel step has been logged for this player, ever
    -- (so the FTUE funnel counts players, not sessions). PaidCount = lifetime successful
    -- Robux purchases, which is what makes the repeat-buyer / whale signal exact.
    ["Analytics"] = {
        ["FtueFired"] = {},
        ["PaidCount"] = 0
    },
    ["Offers"] = {
        ["StarterPackPurchased"] = false
    },
    -- Per-lane pending cash keyed by lane number (1-8). Persists between sessions.
    ["PendingCash"] = {},
    -- Rebirth scaffolding. Rebirths persist through subsequent rebirths.
    ["Rebirths"] = 0,
    ["RebirthTokens"] = 0,
    -- Tracks which one-shot rebirth picks the player has already taken. Entries persist forever
    -- so the wizard can hide them from the next rebirth's selection pool.
    ["Rebirth"] = {
        ["PickedSoldiers"] = {}, -- [SoldierType]   = true
        ["PickedBoosts"]   = {}  -- [BoostTypeKey]  = true
    },
    -- Active timed boosts, keyed by boost type. At most one entry per type (merge math enforces this).
    -- Entry shape: { Amount = number, ExpiresAt = number (os.time), Source = string }
    -- Permanent boosts from rebirths, keyed by boost type. Value = multiplier amount (e.g. 1.5).
    ["Boosts"] = {
        ["Active"] = {},
        ["Permanent"] = {}
    },
    -- Boost tree ready-to-claim state. PendingBoost = false when generating; table when ready.
    -- PendingBoost shape: { Type = string, Amount = number, Duration = number }
    -- Generation timers are session-only (in-memory in BoostManager); only PendingBoost persists.
    ["BoostTree"] = {
        ["Slot1"] = { ["PendingBoost"] = false },
        ["Slot2"] = { ["PendingBoost"] = false },
        ["Slot3"] = { ["PendingBoost"] = false },
    }
}

-- Shared placeholder art references; real assets get swapped per-soldier later
local PLACEHOLDER_IMAGE = "rbxassetid://73900105861068"
local PLACEHOLDER_MODEL = "Grunt" -- every soldier visually spawns as Grunt until real models exist

-- Tier color palettes (T1 blue, T2 bandit-red, T3 techno-gold, Premium = unique)
local T1_COLOR = Color3.fromRGB(72, 157, 236)
local T1_SHOP_COLOR = Color3.fromRGB(64, 204, 255)
local T1_GRADIENT_1 = Color3.fromHex("#b9e7ff")
local T1_GRADIENT_2 = Color3.fromHex("#69cdff")

local T2_COLOR = Color3.fromRGB(200, 40, 40)
local T2_SHOP_COLOR = Color3.fromRGB(220, 50, 50)
local T2_GRADIENT_1 = Color3.fromHex("#ffb9b9")
local T2_GRADIENT_2 = Color3.fromHex("#ff6969")

local T3_COLOR = Color3.fromRGB(236, 180, 72)
local T3_SHOP_COLOR = Color3.fromRGB(255, 204, 64)
local T3_GRADIENT_1 = Color3.fromHex("#fff3b9")
local T3_GRADIENT_2 = Color3.fromHex("#ffcd69")

SETTINGS.SOLDIER_DATA = {
    -- ============================================================
    -- TIER 1 — Starter soldiers, blue aesthetic, high stock
    -- ============================================================

    ["Grunt"] = {
        ["Tier"] = 1,
        ["Model"] = "Grunt",
        ["Price"] = 100,
        ["RobuxPrice"] = 5,
        ["RobuxProductId"] = 3571890717,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        ["Weapon"] = "M4",
        ["SellValue"] = 50,
        ["Special"] = false,
        ["Description"] = "Given in tutorial but can purchase more",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.9,
            ["Damage"] = 10,
            ["BulletSpeed"] = 40,
            ["SpreadIntensity"] = 1.5
        }
    },

    ["Shotgunner"] = {
        ["Tier"] = 1,
        ["Model"] = "Shotgunner",
        ["Price"] = 175,
        ["RobuxPrice"] = 8,
        ["RobuxProductId"] = 3571890784,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        ["Weapon"] = "Pump",
        ["SellValue"] = 88,
        ["Special"] = false,
        ["Description"] = "Given in tutorial but can purchase more",
        ["WeaponType"] = "Shotgun",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.35,
            ["Damage"] = 19,
            ["BulletSpeed"] = 50,
            ["Pellets"] = 5, -- Visual only; server treats shotgun as a slug
            ["SpreadIntensity"] = 2.5
        }
    },

    ["Heavy"] = {
        ["Tier"] = 1,
        ["Model"] = "Heavy",
        ["Price"] = 350,
        ["RobuxPrice"] = 10,
        ["RobuxProductId"] = 3571890840,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        ["Weapon"] = "LMG",
        ["SellValue"] = 175,
        ["Special"] = false,
        ["Description"] = "First purchase",
        ["WeaponType"] = "Burst",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.2,
            ["Damage"] = 4,
            ["BulletSpeed"] = 45,
            ["Bullets"] = 3,
            ["DelayBetweenBullets"] = 0.2,
            ["SpreadIntensity"] = 1
        }
    },

    ["Marksman"] = {
        ["Tier"] = 1,
        ["Model"] = "Marksman",
        ["Price"] = 80,
        ["RobuxPrice"] = 6,
        ["RobuxProductId"] = 0,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = Color3.fromRGB(110, 95, 55),
        ["ShopColor"] = Color3.fromRGB(168, 142, 78),
        ["ShopGradient1"] = Color3.fromHex("#e8d4a0"),
        ["ShopGradient2"] = Color3.fromHex("#8a7040"),
        ["Weapon"] = "BoltAction",
        ["SellValue"] = 40,
        ["Special"] = false,
        ["Description"] = "Bolt-action field rifle. Slow, accurate, hits hard.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.8,
            ["Damage"] = 18,
            ["BulletSpeed"] = 160,
            ["SpreadIntensity"] = 0.4
        }
    },

    ["Sniper"] = {
        ["Tier"] = 1,
        ["Model"] = "Sniper", -- Tier-2 Kimi visual wave: recolored Grunt clone
        ["Price"] = 1000,
        ["RobuxPrice"] = 12,
        ["RobuxProductId"] = 3571890882,
        ["Rarity"] = 0.9,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        ["Weapon"] = "T2SniperRifle",
        ["SellValue"] = 500,
        ["Special"] = false,
        ["Description"] = "High damage, slow cycle",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 3.0,
            ["Damage"] = 25,
            ["BulletSpeed"] = 200,
            ["SpreadIntensity"] = 0.5
        }
    },

    ["Dualie"] = {
        ["Tier"] = 1,
        ["Model"] = "Dualie",
        ["Price"] = 1100,
        ["RobuxPrice"] = 13,
        ["RobuxProductId"] = 3571890933,
        ["Rarity"] = 0.85,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        -- WeaponType "Dual" fires from Fire1/Fire2. Tier-2 Kimi wave binds the
        -- purpose-built T2DualPistols model, which has Fire1/Fire2 muzzle markers.
        ["Weapon"] = "T2DualPistols",
        ["SellValue"] = 550,
        ["Special"] = false,
        ["Description"] = "Fast dual fire",
        ["WeaponType"] = "Dual",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.75,
            ["Damage"] = 6,
            ["BulletSpeed"] = 65,
            ["DelayBetweenBullets"] = 0.15,
            ["SpreadIntensity"] = 1
        }
    },

    ["Spray 'n Pray"] = {
        ["Tier"] = 1,
        ["Model"] = "SprayNPray", -- Tier-2 Kimi visual wave: recolored Heavy clone
        ["Price"] = 1200,
        ["RobuxPrice"] = 15,
        ["RobuxProductId"] = 3571890996,
        ["Rarity"] = 0.8,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T1_COLOR,
        ["ShopColor"] = T1_SHOP_COLOR,
        ["ShopGradient1"] = T1_GRADIENT_1,
        ["ShopGradient2"] = T1_GRADIENT_2,
        ["Weapon"] = "T2SMG",
        ["SellValue"] = 600,
        ["Special"] = false,
        ["Description"] = "3-round burst",
        ["WeaponType"] = "Burst",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.05,
            ["Damage"] = 5,
            ["BulletSpeed"] = 55,
            ["Bullets"] = 3,
            ["DelayBetweenBullets"] = 0.15,
            ["SpreadIntensity"] = 1.5
        }
    },

    -- ============================================================
    -- TIER 2 — Bandit theme, deep red, stock-gated
    -- ============================================================

    ["Pirate"] = {
        ["Tier"] = 2,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 3500,
        ["RobuxPrice"] = 55,
        ["RobuxProductId"] = 3571891042,
        ["Rarity"] = 0.5,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T2_COLOR,
        ["ShopColor"] = T2_SHOP_COLOR,
        ["ShopGradient1"] = T2_GRADIENT_1,
        ["ShopGradient2"] = T2_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with revolver model
        ["SellValue"] = 1750,
        ["Special"] = false,
        ["Description"] = "Revolver. Stock-gated.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.1,
            ["Damage"] = 18,
            ["BulletSpeed"] = 140,
            ["SpreadIntensity"] = 0.8
        }
    },

    ["Bandit"] = {
        ["Tier"] = 2,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 7000,
        ["RobuxPrice"] = 75,
        ["RobuxProductId"] = 3571891099,
        ["Rarity"] = 0.35,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T2_COLOR,
        ["ShopColor"] = T2_SHOP_COLOR,
        ["ShopGradient1"] = T2_GRADIENT_1,
        ["ShopGradient2"] = T2_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with AK model
        ["SellValue"] = 3500,
        ["Special"] = false,
        ["Description"] = "AK. Fast sustained DPS.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.8,
            ["Damage"] = 14,
            ["BulletSpeed"] = 120,
            ["SpreadIntensity"] = 1.2
        }
    },

    ["Raider"] = {
        ["Tier"] = 2,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 10000,
        ["RobuxPrice"] = 105,
        ["RobuxProductId"] = 3571891173,
        ["Rarity"] = 0.25,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T2_COLOR,
        ["ShopColor"] = T2_SHOP_COLOR,
        ["ShopGradient1"] = T2_GRADIENT_1,
        ["ShopGradient2"] = T2_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with Pump when Raider model exists
        ["SellValue"] = 5000,
        ["Special"] = false,
        ["Description"] = "Shotgun slug. Rare stock.",
        ["WeaponType"] = "Shotgun",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.5,
            ["Damage"] = 20,
            ["BulletSpeed"] = 110,
            ["Pellets"] = 3, -- Visual only; server treats shotgun as a slug
            ["SpreadIntensity"] = 1.5
        }
    },

    -- ============================================================
    -- TIER 3 — Techno / art deco theme, gold, ultra-rare
    -- ============================================================

    ["Vector"] = {
        ["Tier"] = 3,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 40000,
        ["RobuxPrice"] = 199,
        ["RobuxProductId"] = 3571891260,
        ["Rarity"] = 0.15,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T3_COLOR,
        ["ShopColor"] = T3_SHOP_COLOR,
        ["ShopGradient1"] = T3_GRADIENT_1,
        ["ShopGradient2"] = T3_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with Vector SMG
        ["SellValue"] = 20000,
        ["Special"] = false,
        ["Description"] = "SMG burst. Very rare.",
        ["WeaponType"] = "Burst",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.9,
            ["Damage"] = 7,
            ["BulletSpeed"] = 150,
            ["Bullets"] = 3,
            ["DelayBetweenBullets"] = 0.1,
            ["SpreadIntensity"] = 1
        }
    },

    ["One Shot"] = {
        ["Tier"] = 3,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 80000,
        ["RobuxPrice"] = 249,
        ["RobuxProductId"] = 3571891347,
        ["Rarity"] = 0.10,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T3_COLOR,
        ["ShopColor"] = T3_SHOP_COLOR,
        ["ShopGradient1"] = T3_GRADIENT_1,
        ["ShopGradient2"] = T3_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with high-tech sniper
        ["SellValue"] = 40000,
        ["Special"] = false,
        ["Description"] = "Massive hit. Ultra rare.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 4.0,
            ["Damage"] = 60,
            ["BulletSpeed"] = 250,
            ["SpreadIntensity"] = 0.2
        }
    },

    ["Akimbo"] = {
        ["Tier"] = 3,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 120000,
        ["RobuxPrice"] = 299,
        ["RobuxProductId"] = 3571891397,
        ["Rarity"] = 0.08,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = T3_COLOR,
        ["ShopColor"] = T3_SHOP_COLOR,
        ["ShopGradient1"] = T3_GRADIENT_1,
        ["ShopGradient2"] = T3_GRADIENT_2,
        ["Weapon"] = "M4", -- TODO: replace with dual MAC model when Akimbo model exists
        ["SellValue"] = 60000,
        ["Special"] = false,
        ["Description"] = "Dual MACs. Highest DPS.",
        ["WeaponType"] = "Dual",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.7,
            ["Damage"] = 9,
            ["BulletSpeed"] = 140,
            ["DelayBetweenBullets"] = 0.1,
            ["SpreadIntensity"] = 1.2
        }
    },

    -- ============================================================
    -- PREMIUM — Robux-only exclusives with global percentage boosts
    -- Not listed in SHOP_ORDER; purchased via RobuxStore only.
    -- Price=0 + Special=true prevents accidental cash purchase.
    -- ============================================================

    ["Hyper Sniper"] = {
        ["Tier"] = 0,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 0,
        ["RobuxPrice"] = 149,
        ["RobuxProductId"] = 3571891467,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = Color3.fromRGB(245, 245, 220),
        ["ShopColor"] = Color3.fromRGB(255, 250, 205),
        ["ShopGradient1"] = Color3.fromHex("#fffacd"),
        ["ShopGradient2"] = Color3.fromHex("#f5dc80"),
        ["Weapon"] = "M4", -- TODO: replace with techno-angelic sniper model
        ["SellValue"] = 0,
        ["Special"] = true,
        ["Description"] = "PREMIUM. Techno/angelic armor. 1.2x cash boost.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.0,
            ["Damage"] = 20,
            ["BulletSpeed"] = 150,
            ["SpreadIntensity"] = 0.3
        }
    },

    ["Shadow Ops"] = {
        ["Tier"] = 0,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 0,
        ["RobuxPrice"] = 109,
        ["RobuxProductId"] = 3571891518,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        ["Color"] = Color3.fromRGB(40, 40, 40),
        ["ShopColor"] = Color3.fromRGB(60, 20, 20),
        ["ShopGradient1"] = Color3.fromHex("#8b0000"),
        ["ShopGradient2"] = Color3.fromHex("#1a0000"),
        ["Weapon"] = "M4", -- TODO: replace with dual SMG model when Shadow Ops model exists
        ["SellValue"] = 0,
        ["Special"] = true,
        ["Description"] = "PREMIUM. Black/red armor. 1.2x damage boost.",
        ["WeaponType"] = "Dual",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.8,
            ["Damage"] = 8,
            ["BulletSpeed"] = 160,
            ["DelayBetweenBullets"] = 0.1,
            ["SpreadIntensity"] = 1
        }
    },

    -- ============================================================
    -- REBIRTH SOLDIERS — Awarded one per rebirth, marked Special so the
    -- inventory wipe on next rebirth preserves them. Kits are placeholder;
    -- real designs are deferred per IMPLEMENTATION_CONTEXT.md.
    -- ============================================================

    ["Machine Gunner"] = {
        ["Tier"] = 4,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 0,
        ["RobuxPrice"] = 0,
        ["RobuxProductId"] = 0,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        -- Magenta identity. Wizard / inventory visuals are baked from these values.
        ["Color"] = Color3.fromRGB(232, 60, 130),
        ["ShopColor"] = Color3.fromRGB(232, 60, 130),
        ["ShopGradient1"] = Color3.fromRGB(255, 194, 224),
        ["ShopGradient2"] = Color3.fromRGB(190, 40, 110),
        ["Weapon"] = "M4", -- TODO: dedicated rebirth model
        ["SellValue"] = 0,
        ["Special"] = true, -- Persists across future rebirths and is unsellable
        ["Description"] = "REBIRTH. Sustained automatic fire.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 0.4,
            ["Damage"] = 18,
            ["BulletSpeed"] = 180,
            ["SpreadIntensity"] = 0.8
        }
    },

    ["Mortar"] = {
        ["Tier"] = 4,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 0,
        ["RobuxPrice"] = 0,
        ["RobuxProductId"] = 0,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        -- Burnt-orange identity.
        ["Color"] = Color3.fromRGB(230, 130, 50),
        ["ShopColor"] = Color3.fromRGB(230, 130, 50),
        ["ShopGradient1"] = Color3.fromRGB(255, 205, 160),
        ["ShopGradient2"] = Color3.fromRGB(180, 75, 30),
        ["Weapon"] = "M4", -- TODO: dedicated rebirth model
        ["SellValue"] = 0,
        ["Special"] = true,
        ["Description"] = "REBIRTH. Slow heavy hits.",
        ["WeaponType"] = "Automatic",
        ["WeaponInfo"] = {
            ["FireRate"] = 2.0,
            ["Damage"] = 120,
            ["BulletSpeed"] = 90,
            ["SpreadIntensity"] = 0.5
        }
    },

    ["The Gang"] = {
        ["Tier"] = 4,
        ["Model"] = PLACEHOLDER_MODEL,
        ["Price"] = 0,
        ["RobuxPrice"] = 0,
        ["RobuxProductId"] = 0,
        ["Rarity"] = 1.0,
        ["Image"] = PLACEHOLDER_IMAGE,
        -- Deep-teal identity.
        ["Color"] = Color3.fromRGB(60, 180, 175),
        ["ShopColor"] = Color3.fromRGB(60, 180, 175),
        ["ShopGradient1"] = Color3.fromRGB(165, 240, 235),
        ["ShopGradient2"] = Color3.fromRGB(40, 120, 120),
        ["Weapon"] = "M4", -- TODO: dedicated rebirth model
        ["SellValue"] = 0,
        ["Special"] = true,
        ["Description"] = "REBIRTH. Burst squad fire.",
        ["WeaponType"] = "Burst",
        ["WeaponInfo"] = {
            ["FireRate"] = 1.0,
            ["Damage"] = 14,
            ["BulletSpeed"] = 140,
            ["Bullets"] = 5,
            ["DelayBetweenBullets"] = 0.08,
            ["SpreadIntensity"] = 1.2
        }
    }
}

-- Standard shop order (cash-purchasable soldiers, low tier to high)
SETTINGS.SHOP_ORDER = {
    "Grunt", "Shotgunner", "Heavy", "Marksman", "Sniper", "Dualie", "Spray 'n Pray",
    "Pirate", "Bandit", "Raider",
    "Vector", "One Shot", "Akimbo"
}

-- Soldier strength order (best → worst). Used by AutoEquip (best first) and sell list display.
-- Ordered by RawDPS from the economy spreadsheet so AutoEquip always picks the highest-DPS
-- owned soldiers regardless of how much they cost.
SETTINGS.RATING_ORDER = {
    -- Rebirth soldiers sit above the standard roster so AutoEquip favors them.
    "Machine Gunner",
    "Mortar",
    "The Gang",
    "Akimbo",        -- 25.71 DPS
    "Vector",        -- 23.33 DPS
    "Hyper Sniper",  -- 20.00 DPS (premium)
    "Shadow Ops",    -- 20.00 DPS (premium)
    "Bandit",        -- 17.50 DPS
    "Pirate",        -- 16.36 DPS
    "One Shot",      -- 15.00 DPS
    "Raider",        -- 13.33 DPS
    "Dualie",        -- 10.00 DPS
    "Marksman",      -- 10.00 DPS (18 / 1.8)
    "Spray 'n Pray", -- 8.57 DPS
    "Sniper",        -- 8.33 DPS
    "Shotgunner",    -- 8.33 DPS
    "Heavy",         -- 7.50 DPS
    "Grunt"          -- 6.67 DPS
}

-- Premium soldiers (sold via Robux store, not the standard shop)
SETTINGS.PREMIUM_ORDER = {
    "Hyper Sniper", "Shadow Ops"
}

SETTINGS.WEAPON_DATA = {
    ["M4"] = {
        ["C0"] = CFrame.new(-0.697, -2.093, 0.167) * CFrame.Angles(math.rad(-90), 0, 0),
        ["C1"] = CFrame.new(0, -0.062, -0.489)
    },
    ["DualM4"] = {
        ["C0"] = CFrame.new(-0.697, -2.093, 0.167) * CFrame.Angles(math.rad(-90), 0, 0),
        ["C1"] = CFrame.new(0, -0.062, -0.489)
    },
    ["LMG"] = {
        ["C0"] = CFrame.new(-6.139, -1.442, -5.008) * CFrame.Angles(0, math.rad(-90), 0),
        ["C1"] = CFrame.new(0, 0, 0)
    },
    ["Pump"] = {
        ["C0"] = CFrame.new(1.163, -2.376, -4.896) * CFrame.Angles(0, math.rad(-90), 0),
        ["C1"] = CFrame.new(0, 0, 0)
    },
    -- M4 NHR convention (C0 -90 X) plus Handle-axis remap: our muzzle is +X, M4 muzzle is -Z.
    ["BoltAction"] = {
        ["C0"] = CFrame.new(-0.697, -2.093, 0.167) * CFrame.Angles(math.rad(-90), 0, 0),
        -- Ry(-90) maps our Handle +X muzzle onto M4 -Z. Rx(+90) rolls sights to world/character up
        -- (90 deg clockwise if looking into the muzzle).
        ["C1"] = CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(0, -0.062, -0.489)
    },
    -- Tier-2 grips solved against their first custom-idle poses and reviewed from
    -- the true front viewport. Sniper reuses the proven BoltAction axis remap;
    -- Dualie and SMG keep their authored Handle basis through identity C1 values.
    ["T2SniperRifle"] = {
        -- Same +X-muzzle convention and prone arm solution as Grok's BoltAction.
        ["C0"] = CFrame.new(-0.697, -2.093, 0.167) * CFrame.Angles(math.rad(-90), 0, 0),
        ["C1"] = CFrame.Angles(math.rad(90), 0, 0)
            * CFrame.Angles(0, math.rad(-90), 0)
            * CFrame.new(0, -0.062, -0.489)
    },
    ["T2DualPistols"] = {
        ["C0"] = CFrame.new(
            -0.354544, -0.351601, 0.505662,
            0.000528, 0.011455, 0.999934,
            -0.998939, 0.046059, 0,
            -0.046056, -0.998873, 0.011467
        ),
        ["C1"] = CFrame.identity,
        -- Mirrored hand position with the right pistol's forward muzzle direction.
        -- A pure C0 reflection reverses +X and makes the left pistol point backward.
        ["C0Left"] = CFrame.new(
            0.354544, -0.351585, 0.505647,
            -0.000608, -0.011353, 0.999936,
            -0.998939, 0.046059, -0.000084,
            -0.046056, -0.998875, -0.011369
        ),
        ["C1Left"] = CFrame.identity
    },
    ["T2SMG"] = {
        -- 0.9 stud toward screen-right in the true-front (+Z-looking) review;
        -- rotation is deliberately unchanged from the accepted two-hand carry.
        ["C0"] = CFrame.new(
            -1.898462, -0.973854, 0.506063,
            0, 0, 1,
            -0.999202, 0.039953, 0,
            -0.039953, -0.999202, 0
        ),
        ["C1"] = CFrame.identity
    }
}

-- Target Model field points to the Instance under ReplicatedStorage.Types.Targets to clone.
-- Targets 1-3 use their own existing models; new tiers 4-7 alias Target1 until real assets land.
SETTINGS.TARGET_DATA = {
    ["Target1"] = {
        ["DisplayName"] = "Practice Target 1",
        ["Model"] = "Target1",
        ["TotalHealth"] = 50,
        ["TotalRespawnTime"] = 4.0,
        ["Reward"] = 15,
        ["Color"] = Color3.fromRGB(255, 66, 66),
        ["Price"] = 0
    },
    ["Target2"] = {
        ["DisplayName"] = "Practice Target 2",
        ["Model"] = "Target2",
        ["TotalHealth"] = 80,
        ["TotalRespawnTime"] = 3.8,
        ["Reward"] = 28,
        ["Color"] = Color3.fromRGB(255, 66, 66),
        ["Price"] = 800
    },
    ["Target3"] = {
        ["DisplayName"] = "Practice Target 3",
        ["Model"] = "Target3",
        ["TotalHealth"] = 130,
        ["TotalRespawnTime"] = 3.5,
        ["Reward"] = 50,
        ["Color"] = Color3.fromRGB(255, 66, 66),
        ["Price"] = 1600
    },
    ["Target4"] = {
        ["DisplayName"] = "Light Armor Dummy",
        ["Model"] = "Target1", -- TODO: replace with real Light Armor Dummy model
        ["TotalHealth"] = 250,
        ["TotalRespawnTime"] = 3.0,
        ["Reward"] = 110,
        ["Color"] = Color3.fromRGB(180, 180, 200),
        ["Price"] = 5000
    },
    ["Target5"] = {
        ["DisplayName"] = "Heavy Armor Dummy",
        ["Model"] = "Target1", -- TODO: replace with real Heavy Armor Dummy model
        ["TotalHealth"] = 500,
        ["TotalRespawnTime"] = 2.5,
        ["Reward"] = 260,
        ["Color"] = Color3.fromRGB(120, 120, 140),
        ["Price"] = 15000
    },
    ["Target6"] = {
        ["DisplayName"] = "Diamond Core",
        ["Model"] = "Target1", -- TODO: replace with real Diamond Core model
        ["TotalHealth"] = 1000,
        ["TotalRespawnTime"] = 2.0,
        ["Reward"] = 650,
        ["Color"] = Color3.fromRGB(150, 230, 255),
        ["Price"] = 50000
    },
    ["Target7"] = {
        ["DisplayName"] = "Emerald Core",
        ["Model"] = "Target1", -- TODO: replace with real Emerald Core model
        ["TotalHealth"] = 1800,
        ["TotalRespawnTime"] = 1.5,
        ["Reward"] = 1500,
        ["Color"] = Color3.fromRGB(80, 230, 120),
        ["Price"] = 150000
    }
}

SETTINGS.TARGET_ORDER = {
    "Target1", "Target2", "Target3", "Target4", "Target5", "Target6", "Target7"
}

-- Lane unlock prices. Numeric = credit cost. Strings = special unlock source.
-- Lanes 6 and 7 are credit-priced but gated on rebirth count (see SLOT_REBIRTH_REQUIREMENTS).
-- "Commander" = unlocked via Commander Pass (lane 8).
SETTINGS.SLOT_PRICES = {
    [4] = 2500,
    [5] = 10000,
    [6] = 100000,
    [7] = 1000000,
    [8] = "Commander"
}

-- Rebirth prerequisites for credit-priced lanes. Player needs at least N rebirths
-- before the lane can be purchased. Lanes not listed have no rebirth prereq.
SETTINGS.SLOT_REBIRTH_REQUIREMENTS = {
    [6] = 1,
    [7] = 2
}

SETTINGS.DISTANCES = {
    ["Worlds"] = {
        ["Default"] = 55,
    }
}

-- Idle reward configuration (percentage of live rate earned offline, capped)
SETTINGS.IDLE_CONFIG = {
    ["FreeRate"] = 0.15,        -- 15% of live rate for free players
    ["CommanderRate"] = 0.30,   -- 30% of live rate for Commander Pass owners
    ["FreeCap"] = 43200,        -- 12 hours in seconds
    ["CommanderCap"] = 43200,   -- 12 hours in seconds
    ["MinTimeAway"] = 60        -- Don't bother calculating for sessions under 1 minute
}

-- Stock rotation configuration
SETTINGS.STOCK_CONFIG = {
    ["RotationSeconds"] = 720  -- 12 minutes between shop refreshes
}

-- All valid boost type identifiers. Used for validation, cache building, and random tree generation.
SETTINGS.BOOST_TYPES = {
    "CashMultiplier", "DamageMultiplier", "FireRateMultiplier", "TargetMultiplier"
}

-- Boost tree slot config. Slot1 is always unlocked; Slot2/3 require rebirths.
-- GenerationSeconds and BoostDuration are tuning targets (not final economy values).
SETTINGS.BOOST_TREE = {
    ["Slot1"] = { ["RebirthRequired"] = 0, ["BoostAmount"] = 1.5, ["GenerationSeconds"] = 480, ["BoostDuration"] = 120  },
    ["Slot2"] = { ["RebirthRequired"] = 1, ["BoostAmount"] = 2.0, ["GenerationSeconds"] = 360, ["BoostDuration"] = 150  },
    ["Slot3"] = { ["RebirthRequired"] = 2, ["BoostAmount"] = 2.5, ["GenerationSeconds"] = 300, ["BoostDuration"] = 180  },
}

-- Rebirth system configuration. Cap is enforced server-side in RebirthManager.
SETTINGS.REBIRTH_CONFIG = {
    ["MaxRebirths"] = 2,
    -- Credit cost gating each rebirth tier (indexed by the rebirth number being purchased).
    ["Costs"] = {
        [1] = 10000,
        [2] = 250000
    },
    -- Credits the player ends with immediately after the reset.
    ["StartingCredits"] = 100
}

-- The 3 rebirth soldier options, keyed by the Soldiers folder slot name in RebirthWizardFrame.
-- Each entry references a SOLDIER_DATA key. Once picked, the soldier is removed from the next
-- rebirth's pool via PlayerData.Rebirth.PickedSoldiers.
SETTINGS.REBIRTH_SOLDIERS = {
    ["Slot1"] = "Machine Gunner",
    ["Slot2"] = "Mortar",
    ["Slot3"] = "The Gang"
}

-- The 3 permanent boost options, keyed by the Boosts folder frame name in RebirthWizardFrame.
-- All boost types are global multipliers that flow through BoostManager.AddPermanentBoost.
SETTINGS.REBIRTH_BOOSTS = {
    ["DamageBoost"]   = { ["Type"] = "DamageMultiplier",   ["Amount"] = 1.5  },
    ["FirerateBoost"] = { ["Type"] = "FireRateMultiplier", ["Amount"] = 1.5  },
    ["TargetBoost"]   = { ["Type"] = "TargetMultiplier",   ["Amount"] = 1.33 }
}

-- Cash pack Robux products (credit amounts granted per pack)
SETTINGS.CASH_PACKS = {
    ["Small"] = {["Credits"] = 1500, ["RobuxPrice"] = 29, ["ProductId"] = 3571886775},
    ["Medium"] = {["Credits"] = 5000, ["RobuxPrice"] = 59, ["ProductId"] = 3571886874},
    ["Large"] = {["Credits"] = 15000, ["RobuxPrice"] = 109, ["ProductId"] = 3571886955}
}

-- Starter Pack bundle contents (Robux product)
SETTINGS.STARTER_PACK = {
    ["ProductId"] = 3571909460,
    ["RobuxPrice"] = 79,
    ["Soldiers"] = {"Bandit", "Raider"},
    ["Credits"] = 5000,
    ["OfferSeconds"] = 180
}

SETTINGS.COMMANDER_PASS = {
    ["ProductId"] = 1788631710,
    ["RobuxPrice"] = 199
}

-- Premium soldier passive boosts — applied at runtime when the player owns the soldier
SETTINGS.PREMIUM_BOOSTS = {
    ["Hyper Sniper"] = {["CashMultiplier"] = 1.2},
    ["Shadow Ops"] = {["DamageMultiplier"] = 1.2}
}

SETTINGS.SOUNDS = {
    UI = {
        Click = "rbxassetid://6324790483"
    },
    Purchase = {
        Buy = "rbxassetid://14621507602"
    },
    Error = {
        Alert = "rbxassetid://3779045779"
    },
    Combat = {
        Hitmarker = "rbxassetid://1129547534"
    }
}

-- Ordered task category definitions. Each entry drives one card in the Plot Tasks UI.
-- Milestones are cumulative lifetime thresholds; Reward is always in credits (cash).
-- Colors match the design spec in IMPLEMENTATION_CONTEXT.md.
SETTINGS.TASK_DATA = {
    {
        StatKey     = "TargetsKilled",
        Description = "Defeat targets",
        Background  = Color3.fromRGB(180, 220, 255),
        ProgressBar = Color3.fromRGB(140, 185, 225),
        Milestones  = {
            { Threshold = 10,     Reward = 50      },
            { Threshold = 50,     Reward = 250     },
            { Threshold = 250,    Reward = 1000    },
            { Threshold = 1000,   Reward = 5000    },
            { Threshold = 5000,   Reward = 25000   },
            { Threshold = 25000,  Reward = 100000  },
            { Threshold = 100000, Reward = 500000  },
            { Threshold = 500000, Reward = 2000000 },
        }
    },
    {
        StatKey     = "CreditsEarned",
        Description = "Earn credits",
        Background  = Color3.fromRGB(255, 245, 180),
        ProgressBar = Color3.fromRGB(225, 210, 140),
        Milestones  = {
            { Threshold = 1000,       Reward = 50     },
            { Threshold = 25000,      Reward = 250    },
            { Threshold = 500000,     Reward = 1000   },
            { Threshold = 10000000,   Reward = 5000   },
            { Threshold = 250000000,  Reward = 25000  },
            { Threshold = 5000000000, Reward = 100000 },
        }
    },
    {
        StatKey     = "SoldiersPurchased",
        Description = "Purchase soldiers",
        Background  = Color3.fromRGB(190, 255, 200),
        ProgressBar = Color3.fromRGB(150, 210, 165),
        Milestones  = {
            { Threshold = 1,   Reward = 50    },
            { Threshold = 5,   Reward = 250   },
            { Threshold = 15,  Reward = 1000  },
            { Threshold = 40,  Reward = 5000  },
            { Threshold = 100, Reward = 25000 },
        }
    },
    {
        StatKey     = "TargetsUpgraded",
        Description = "Upgrade targets",
        Background  = Color3.fromRGB(255, 220, 190),
        ProgressBar = Color3.fromRGB(220, 180, 150),
        Milestones  = {
            { Threshold = 1,  Reward = 100   },
            { Threshold = 3,  Reward = 500   },
            { Threshold = 6,  Reward = 2000  },
            { Threshold = 10, Reward = 10000 },
        }
    },
    {
        StatKey     = "LanesUnlocked",
        Description = "Unlock lanes",
        Background  = Color3.fromRGB(220, 200, 255),
        ProgressBar = Color3.fromRGB(180, 160, 220),
        Milestones  = {
            { Threshold = 1, Reward = 500   },
            { Threshold = 2, Reward = 1000  },
            { Threshold = 3, Reward = 5000  },
            { Threshold = 4, Reward = 25000 },
        }
    },
    {
        StatKey     = "Rebirths",
        Description = "Rebirth",
        Background  = Color3.fromRGB(255, 190, 220),
        ProgressBar = Color3.fromRGB(215, 150, 185),
        Milestones  = {
            { Threshold = 1, Reward = 10000 },
            { Threshold = 2, Reward = 50000 },
        }
    },
    {
        StatKey     = "PlayTimeMinutes",
        Description = "Play the game (minutes)",
        Background  = Color3.fromRGB(230, 220, 255),
        ProgressBar = Color3.fromRGB(190, 178, 220),
        Milestones  = {
            { Threshold = 5,   Reward = 50    },
            { Threshold = 15,  Reward = 250   },
            { Threshold = 45,  Reward = 1000  },
            { Threshold = 120, Reward = 5000  },
            { Threshold = 300, Reward = 25000 },
        }
    },
}

-- Loot crate drop system (per-player supply drops). Server owns the spawn schedule,
-- positions, and reward rolls; clients render only their own crates and claim by ticket Id.
SETTINGS.LOOT_CRATES = {
    ["Enabled"] = true,
    -- Seconds after join before the first crate drops (teaches the mechanic early)
    ["FirstSpawnDelay"] = 90,
    -- Random seconds between drops after the first (4-8 minutes)
    ["MinInterval"] = 240,
    ["MaxInterval"] = 480,
    -- Max unclaimed crates out per player; when a new crate drops at cap the oldest despawns
    ["MaxActive"] = 3,
    -- Drop distance range from the player (studs); server raycasts down for valid ground
    ["MinDistance"] = 30,
    ["MaxDistance"] = 80,
    -- Fall visuals: drop height (studs) and descent time (seconds)
    ["FallHeight"] = 70,
    ["FallTime"] = 3.2,

    -- Reward kind weights (relative). Server rolls once per crate.
    ["RewardWeights"] = {
        ["Credits"] = 60,
        ["Boost"] = 35,
        ["Soldier"] = 5,
    },

    -- Credits = active target's per-kill reward x random(Min, Max); CashMultiplier then applies
    ["CreditRoll"] = { ["Min"] = 10, ["Max"] = 25 },

    -- Light timed boosts only — free sources never reach 3x (store boosts stay strictly better)
    ["BoostRolls"] = {
        { ["BoostType"] = "CashMultiplier",     ["Amount"] = 1.25, ["Duration"] = 300, ["Weight"] = 25 },
        { ["BoostType"] = "CashMultiplier",     ["Amount"] = 1.5,  ["Duration"] = 180, ["Weight"] = 15 },
        { ["BoostType"] = "DamageMultiplier",   ["Amount"] = 1.25, ["Duration"] = 300, ["Weight"] = 20 },
        { ["BoostType"] = "DamageMultiplier",   ["Amount"] = 1.5,  ["Duration"] = 180, ["Weight"] = 10 },
        { ["BoostType"] = "FireRateMultiplier", ["Amount"] = 1.25, ["Duration"] = 300, ["Weight"] = 15 },
        { ["BoostType"] = "FireRateMultiplier", ["Amount"] = 1.5,  ["Duration"] = 180, ["Weight"] = 10 },
        { ["BoostType"] = "TargetMultiplier",   ["Amount"] = 1.33, ["Duration"] = 180, ["Weight"] = 5  },
    },

    -- Rare soldier drops (relative weights within the soldier roll)
    ["SoldierRolls"] = {
        { ["SoldierType"] = "Pirate",   ["Weight"] = 40   },
        { ["SoldierType"] = "Bandit",   ["Weight"] = 30   },
        { ["SoldierType"] = "Raider",   ["Weight"] = 20   },
        { ["SoldierType"] = "Vector",   ["Weight"] = 8    },
        { ["SoldierType"] = "One Shot", ["Weight"] = 1.5  },
        { ["SoldierType"] = "Akimbo",   ["Weight"] = 0.5  },
    },

    -- Reel display metadata for boost tiles (icons match the boost tree / HUD cards)
    ["BoostDisplay"] = {
        ["CashMultiplier"]     = { ["Icon"] = "rbxassetid://74950070306966",  ["Color"] = Color3.fromRGB(255, 217, 66), ["Label"] = "CASH" },
        ["DamageMultiplier"]   = { ["Icon"] = "rbxassetid://107438473232059", ["Color"] = Color3.fromRGB(255, 60, 60),  ["Label"] = "DAMAGE" },
        ["FireRateMultiplier"] = { ["Icon"] = "rbxassetid://111102292815002", ["Color"] = Color3.fromRGB(85, 255, 0),   ["Label"] = "FIRE RATE" },
        ["TargetMultiplier"]   = { ["Icon"] = "rbxassetid://129729627146129", ["Color"] = Color3.fromRGB(62, 245, 255), ["Label"] = "TARGET" },
    },
}

return SETTINGS
