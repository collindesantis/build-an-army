--!strict
-- T2SniperRifle (prefix T2SR) — deterministic native-Part rebuild.
-- Normalized into Rojo source from the tier2-kimi lane-A package; variant
-- modules un-parked into socket-mounted space (see production/tier2-kimi).
-- Conversion: Blender (x,y,z) -> Roblox (x,z,-y). Handle-local == world (Handle at origin).

export type PartRec = { name: string, size: {number}, cf: {number}, color: {number}, mat: string }

local Modules: { [string]: { PartRec } } = {
	["BASE"] = {
		{ name = "T2SR_ButtPad", size = { 0.26, 0.78, 0.36 }, cf = { -3.175, 0.52, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_StockCore", size = { 1.75, 0.44, 0.3 }, cf = { -2.3, 0.5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_StockLower", size = { 1.45, 0.24, 0.26 }, cf = { -2.42, 0.22, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.04, 0.06, 0.115 }, mat = "NAVYDARK" },
		{ name = "T2SR_CheekRise", size = { 0.95, 0.2, 0.28 }, cf = { -2.25, 0.78, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_StockToe", size = { 0.35, 0.14, 0.28 }, cf = { -3.05, 0.155, 0, 0.978148, -0.207912, 0, 0.207912, 0.978148, 0, 0, 0, 1 }, color = { 0.04, 0.06, 0.115 }, mat = "NAVYDARK" },
		{ name = "T2SR_StockBolt", size = { 0.1, 0.1, 0.04 }, cf = { -2.6, 0.5, 0.15, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SlingStudR", size = { 0.08, 0.09, 0.1 }, cf = { -2.7, 0.055, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "Handle", size = { 0.3, 0.34, 0.28 }, cf = { 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_Wrist", size = { 0.7, 0.36, 0.28 }, cf = { -0.27, 0.32, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_Grip", size = { 0.26, 0.66, 0.26 }, cf = { -0.16, -0.24, 0, 0.951057, 0.309017, 0, -0.309017, 0.951057, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_GripCap", size = { 0.3, 0.14, 0.28 }, cf = { -0.3, -0.575, 0, 0.951057, 0.309017, 0, -0.309017, 0.951057, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_TriggerGuardB", size = { 0.62, 0.08, 0.1 }, cf = { -0.02, -0.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_TriggerGuardF", size = { 0.08, 0.2, 0.1 }, cf = { 0.27, -0.1, 0, 0.906308, -0.422618, 0, 0.422618, 0.906308, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_TriggerGuardR", size = { 0.08, 0.16, 0.1 }, cf = { -0.31, -0.09, 0, 0.939693, 0.34202, 0, -0.34202, 0.939693, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_Trigger", size = { 0.06, 0.16, 0.08 }, cf = { 0.05, -0.06, 0, 0.978148, -0.207912, 0, 0.207912, 0.978148, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_Receiver", size = { 2, 0.4, 0.3 }, cf = { -0.3, 0.62, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_ReceiverRear", size = { 0.18, 0.32, 0.26 }, cf = { -1.38, 0.6, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_ScopeRail", size = { 1.7, 0.1, 0.24 }, cf = { -0.25, 0.87, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_RailTop", size = { 1.6, 0.05, 0.14 }, cf = { -0.25, 0.945, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_BoltSleeve", size = { 0.42, 0.14, 0.14 }, cf = { -0.82, 0.62, 0.19, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_BoltShaft", size = { 0.09, 0.09, 0.22 }, cf = { -0.7, 0.6, 0.29, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_BoltKnob", size = { 0.12, 0.16, 0.12 }, cf = { -0.7, 0.53, 0.42, 1, 0, 0, 0, 0.819152, -0.573576, 0, 0.573576, 0.819152 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_EjectPort", size = { 0.55, 0.2, 0.04 }, cf = { 0.1, 0.63, 0.145, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_WitnessMark", size = { 0.1, 0.06, 0.03 }, cf = { -0.2, 0.63, 0.175, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.5, 0.38, 0.1 }, mat = "BRASS" },
		{ name = "T2SR_Chamber", size = { 0.62, 0.32, 0.32 }, cf = { 1, 0.63, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MagWell", size = { 0.42, 0.46, 0.26 }, cf = { 0.28, 0.21, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_Barrel1", size = { 1.36, 0.22, 0.22 }, cf = { 1.92, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_BarrelCollar1", size = { 0.14, 0.27, 0.27 }, cf = { 2.66, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_Barrel2", size = { 1, 0.19, 0.19 }, cf = { 3.22, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_BarrelCollar2", size = { 0.12, 0.24, 0.24 }, cf = { 3.78, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_Barrel3", size = { 0.4, 0.16, 0.16 }, cf = { 4.02, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_Forend", size = { 2.1, 0.27, 0.34 }, cf = { 1.75, 0.335, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_ForendLower", size = { 1.7, 0.16, 0.3 }, cf = { 1.75, 0.14, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.04, 0.06, 0.115 }, mat = "NAVYDARK" },
		{ name = "T2SR_ForendCap", size = { 0.18, 0.4, 0.32 }, cf = { 2.9, 0.4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_BarrelBand", size = { 0.1, 0.28, 0.28 }, cf = { 2.99, 0.6, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_ForendBolt", size = { 0.1, 0.1, 0.04 }, cf = { 1.3, 0.35, 0.16, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["OPTIC_L1"] = {
		{ name = "T2SR_OPTIC_L1_RearBase", size = { 0.3, 0.05, 0.16 }, cf = { -0.8, 0.995, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L1_RearNotchL", size = { 0.06, 0.1, 0.04 }, cf = { -0.8, 1.07, 0.055, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L1_RearNotchR", size = { 0.06, 0.1, 0.04 }, cf = { -0.8, 1.07, -0.055, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L1_FrontPost", size = { 0.05, 0.15, 0.05 }, cf = { 0.3, 1.07, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L1_FrontBase", size = { 0.22, 0.05, 0.14 }, cf = { 0.3, 0.995, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["OPTIC_L2"] = {
		{ name = "T2SR_OPTIC_L2_Base", size = { 0.7, 0.1, 0.16 }, cf = { -0.25, 1.02, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L2_Tube", size = { 0.85, 0.14, 0.14 }, cf = { -0.25, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L2_RingF", size = { 0.08, 0.2, 0.2 }, cf = { -0.03, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L2_RingR", size = { 0.08, 0.2, 0.2 }, cf = { -0.47, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L2_BellF", size = { 0.16, 0.2, 0.2 }, cf = { 0.21, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L2_BellR", size = { 0.12, 0.17, 0.17 }, cf = { -0.71, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
	},
	["OPTIC_L3"] = {
		{ name = "T2SR_OPTIC_L3_Base", size = { 1, 0.12, 0.18 }, cf = { -0.25, 1.03, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L3_Tube", size = { 1.3, 0.16, 0.16 }, cf = { -0.2, 1.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L3_RingF", size = { 0.1, 0.24, 0.24 }, cf = { 0.1, 1.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L3_RingR", size = { 0.1, 0.24, 0.24 }, cf = { -0.6, 1.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L3_BellF", size = { 0.25, 0.26, 0.26 }, cf = { 0.5, 1.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L3_BellR", size = { 0.14, 0.19, 0.19 }, cf = { -0.87, 1.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_OPTIC_L3_TurretTop", size = { 0.12, 0.1, 0.12 }, cf = { -0.2, 1.32, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_OPTIC_L3_TurretSide", size = { 0.1, 0.1, 0.1 }, cf = { -0.2, 1.19, 0.12, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["MAGAZINE_L1"] = {
		{ name = "T2SR_MAGAZINE_L1_TopFeed", size = { 0.3, 0.1, 0.16 }, cf = { 0.28, 0.01, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L1_Body", size = { 0.34, 0.36, 0.2 }, cf = { 0.28, -0.22, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L1_BasePlate", size = { 0.4, 0.08, 0.24 }, cf = { 0.28, -0.44, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L1_FrontLip", size = { 0.06, 0.2, 0.2 }, cf = { 0.44, -0.32, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L1_RearLip", size = { 0.06, 0.16, 0.2 }, cf = { 0.12, -0.3, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["MAGAZINE_L2"] = {
		{ name = "T2SR_MAGAZINE_L2_TopFeed", size = { 0.3, 0.1, 0.16 }, cf = { 0.28, 0.01, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L2_Body", size = { 0.36, 0.6, 0.2 }, cf = { 0.28, -0.34, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L2_BasePlate", size = { 0.42, 0.08, 0.24 }, cf = { 0.28, -0.68, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L2_RibF", size = { 0.05, 0.4, 0.18 }, cf = { 0.465, -0.37, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L2_RibR", size = { 0.05, 0.4, 0.18 }, cf = { 0.095, -0.37, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L2_Witness", size = { 0.08, 0.1, 0.02 }, cf = { 0.28, -0.52, 0.105, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["MAGAZINE_L3"] = {
		{ name = "T2SR_MAGAZINE_L3_FeedNeck", size = { 0.3, 0.12, 0.16 }, cf = { 0.28, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L3_DrumCore", size = { 0.55, 0.55, 0.24 }, cf = { 0.28, -0.3, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L3_DrumSideL", size = { 0.4, 0.4, 0.06 }, cf = { 0.28, -0.3, -0.14, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L3_DrumSideR", size = { 0.4, 0.4, 0.06 }, cf = { 0.28, -0.3, 0.14, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MAGAZINE_L3_DrumDiagF", size = { 0.24, 0.18, 0.26 }, cf = { 0.52, -0.12, 0, 0.707107, 0.707107, 0, -0.707107, 0.707107, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L3_DrumDiagB", size = { 0.24, 0.18, 0.26 }, cf = { 0.04, -0.48, 0, 0.707107, 0.707107, 0, -0.707107, 0.707107, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MAGAZINE_L3_BaseKnob", size = { 0.16, 0.08, 0.16 }, cf = { 0.28, -0.61, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["MUZZLE_L1"] = {
		{ name = "T2SR_MUZZLE_L1_Sleeve", size = { 0.26, 0.2, 0.2 }, cf = { 4.29, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MUZZLE_L1_Ring", size = { 0.06, 0.23, 0.23 }, cf = { 4.24, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L1_Crown", size = { 0.1, 0.24, 0.24 }, cf = { 4.46, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L1_FacePlate", size = { 0.05, 0.18, 0.18 }, cf = { 4.535, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
	},
	["MUZZLE_L2"] = {
		{ name = "T2SR_MUZZLE_L2_Collar", size = { 0.16, 0.24, 0.24 }, cf = { 4.27, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L2_Body", size = { 0.4, 0.26, 0.26 }, cf = { 4.52, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MUZZLE_L2_BaffleL", size = { 0.3, 0.2, 0.06 }, cf = { 4.52, 0.64, 0.16, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L2_BaffleR", size = { 0.3, 0.2, 0.06 }, cf = { 4.52, 0.64, -0.16, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L2_TopVent", size = { 0.24, 0.06, 0.14 }, cf = { 4.52, 0.8, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L2_Face", size = { 0.06, 0.2, 0.2 }, cf = { 4.74, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
	},
	["MUZZLE_L3"] = {
		{ name = "T2SR_MUZZLE_L3_RearCollar", size = { 0.16, 0.24, 0.24 }, cf = { 4.27, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L3_Can", size = { 0.95, 0.34, 0.34 }, cf = { 4.825, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_MUZZLE_L3_CanRing", size = { 0.08, 0.36, 0.36 }, cf = { 4.52, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L3_FrontCap", size = { 0.1, 0.3, 0.3 }, cf = { 5.33, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_MUZZLE_L3_FaceHole", size = { 0.05, 0.14, 0.14 }, cf = { 5.36, 0.64, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
	},
	["SUPPORT_L1"] = {
		{ name = "T2SR_SUPPORT_L1_Stud", size = { 0.1, 0.1, 0.12 }, cf = { 1.8, 0.03, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SUPPORT_L1_LoopL", size = { 0.05, 0.22, 0.08 }, cf = { 1.73, -0.1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_SUPPORT_L1_LoopR", size = { 0.05, 0.22, 0.08 }, cf = { 1.87, -0.1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_SUPPORT_L1_LoopB", size = { 0.19, 0.05, 0.08 }, cf = { 1.8, -0.22, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
	},
	["SUPPORT_L2"] = {
		{ name = "T2SR_SUPPORT_L2_Plate", size = { 0.3, 0.06, 0.2 }, cf = { 1.8, 0.04, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SUPPORT_L2_Stub", size = { 0.16, 0.34, 0.18 }, cf = { 1.82, -0.14, 0, 0.965926, -0.258819, 0, 0.258819, 0.965926, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_SUPPORT_L2_FingerRidge", size = { 0.06, 0.08, 0.19 }, cf = { 1.9, -0.22, 0, 0.965926, -0.258819, 0, 0.258819, 0.965926, 0, 0, 0, 1 }, color = { 0.04, 0.06, 0.115 }, mat = "NAVYDARK" },
		{ name = "T2SR_SUPPORT_L2_Base", size = { 0.2, 0.08, 0.2 }, cf = { 1.86, -0.34, 0, 0.965926, -0.258819, 0, 0.258819, 0.965926, 0, 0, 0, 1 }, color = { 0.055, 0.085, 0.155 }, mat = "NAVY" },
		{ name = "T2SR_SUPPORT_L2_RearHook", size = { 0.08, 0.14, 0.18 }, cf = { 1.7, -0.04, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
	["SUPPORT_L3"] = {
		{ name = "T2SR_SUPPORT_L3_Hub", size = { 0.24, 0.14, 0.22 }, cf = { 1.8, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SUPPORT_L3_Pin", size = { 0.08, 0.08, 0.3 }, cf = { 1.8, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_SUPPORT_L3_LegL", size = { 0.07, 0.7, 0.07 }, cf = { 1.74, -0.34, 0.1, 1, 0, 0, 0, 0.951057, 0.309017, 0, -0.309017, 0.951057 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_SUPPORT_L3_LegR", size = { 0.07, 0.7, 0.07 }, cf = { 1.74, -0.34, -0.1, 1, 0, 0, 0, 0.951057, -0.309017, 0, 0.309017, 0.951057 }, color = { 0.045, 0.05, 0.06 }, mat = "STEEL" },
		{ name = "T2SR_SUPPORT_L3_FootL", size = { 0.14, 0.08, 0.14 }, cf = { 1.74, -0.69, 0.23, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SUPPORT_L3_FootR", size = { 0.14, 0.08, 0.14 }, cf = { 1.74, -0.69, -0.23, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
		{ name = "T2SR_SUPPORT_L3_LockKnob", size = { 0.08, 0.08, 0.08 }, cf = { 1.93, 0.04, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, color = { 0.16, 0.17, 0.19 }, mat = "METAL" },
	},
}

local FIRE_POS = Vector3.new(4.56, 0.64, 0) -- default L1 crown muzzle face

local DEFAULTS = { OPTIC = "OPTIC_L2", MAGAZINE = "MAGAZINE_L1", MUZZLE = "MUZZLE_L1", SUPPORT = "SUPPORT_L1" }

local function spawnPart(r: PartRec): BasePart
	local p = Instance.new("Part")
	p.Name = r.name
	p.Size = Vector3.new(r.size[1], r.size[2], r.size[3])
	p.CFrame = CFrame.new(r.cf[1], r.cf[2], r.cf[3], r.cf[4], r.cf[5], r.cf[6], r.cf[7], r.cf[8], r.cf[9], r.cf[10], r.cf[11], r.cf[12])
	p.Color = Color3.new(r.color[1], r.color[2], r.color[3])
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p:SetAttribute("MaterialRole", r.mat)
	return p
end

local function build(moduleNames: { string }): Model
	local model = Instance.new("Model")
	model.Name = "T2SniperRifle"
	local handle: BasePart? = nil
	local parts: { BasePart } = {}
	for _, mod in moduleNames do
		for _, r in Modules[mod] do
			local p = spawnPart(r)
			p:SetAttribute("Module", mod)
			p.Parent = model
			if r.name == "Handle" then handle = p end
			table.insert(parts, p)
		end
	end
	assert(handle, "T2SniperRifle: Handle missing")
	local fire = Instance.new("Part")
	fire.Name = "Fire"
	fire.Size = Vector3.new(0.05, 0.05, 0.05)
	fire.CFrame = CFrame.new(FIRE_POS)
	fire.Transparency = 1
	fire.Anchored = false
	fire.CanCollide = false
	fire.CanTouch = false
	fire.CanQuery = false
	fire.Massless = true
	fire:SetAttribute("Module", "BASE")
	fire:SetAttribute("MaterialRole", "MARKER")
	fire.Parent = model
	table.insert(parts, fire)
	model.PrimaryPart = handle
	for _, p in parts do
		if p ~= handle then
			local w = Instance.new("WeldConstraint")
			w.Part0 = handle
			w.Part1 = p
			w.Parent = handle
		end
	end
	return model
end

local function BuildDefault(): Model
	return build({ "BASE", DEFAULTS.OPTIC, DEFAULTS.MAGAZINE, DEFAULTS.MUZZLE, DEFAULTS.SUPPORT })
end

local function BuildVariant(name: string): Model?
	local fam, lvl = name:match("^(%u+)_L(%d)$")
	if not fam or not DEFAULTS[fam] then return nil end
	local key = fam .. "_L" .. lvl
	if not Modules[key] then return nil end
	local set = { "BASE" }
	for _, f in { "OPTIC", "MAGAZINE", "MUZZLE", "SUPPORT" } do
		table.insert(set, f == fam and key or DEFAULTS[f])
	end
	return build(set)
end

return {
	AssetName = "T2SniperRifle",
	BuildDefault = BuildDefault,
	BuildVariant = BuildVariant,
	Manifest = {
		TotalVisible = 104,
		TotalTriangles = 1248,
		DefaultParts = 56, -- 55 visible + Fire marker
		DefaultLengthStuds = 7.865,
		DefaultSize = Vector3.new(7.865, 1.9479, 0.695),
		MaxMountErrorStuds = 0,
		Defaults = DEFAULTS,
	},
}
