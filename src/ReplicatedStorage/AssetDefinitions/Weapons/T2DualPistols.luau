--!strict
-- T2DualPistols (prefix T2DP) — deterministic native-Part rebuild.
-- Normalized into Rojo source from the tier2-kimi lane-B package; variants were
-- exported already socket-mounted. Rotations identity. Handle = right pistol grip.

local Modules: { [string]: { { name: string, size: {number}, cf: {number}, color: {number}, mat: string } } } = {
	["BASE"] = {
		{ name = "Handle", size = { 0.52,0.56,0.42 }, cf = { 0,0,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_Barrel", size = { 0.2,0.28,0.3 }, cf = { 2.34,0.77,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_L_Beavertail", size = { 0.16,0.42,0.3 }, cf = { -0.24,0.13,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_EjectPort", size = { 0.6,0.04,0.28 }, cf = { 1.25,1.04,-1.3 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_L_Frame", size = { 1.88,0.46,0.44 }, cf = { 0.8,0.37,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_GripLower", size = { 0.46,0.72,0.4 }, cf = { 0.01,-0.46,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_GripUpper", size = { 0.52,0.56,0.42 }, cf = { 0,0,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_GuardBottom", size = { 0.94,0.18,0.16 }, cf = { 0.67,-0.25,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_GuardFront", size = { 0.16,0.54,0.16 }, cf = { 1.06,-0.03,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_Hammer", size = { 0.12,0.3,0.16 }, cf = { -0.26,0.37,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_L_Heel", size = { 0.16,0.62,0.38 }, cf = { -0.22,-0.49,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_PanelInner", size = { 0.38,0.76,0.075 }, cf = { 0.01,-0.32,-0.9825 }, color = { 0.3035,0.3575,0.4673 }, mat = "NavyLight" },
		{ name = "T2DP_L_PanelOuter", size = { 0.38,0.76,0.09 }, cf = { 0.01,-0.32,-1.425 }, color = { 0.3035,0.3575,0.4673 }, mat = "NavyLight" },
		{ name = "T2DP_L_Rail", size = { 0.84,0.18,0.46 }, cf = { 1.37,0.11,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_L_Safety", size = { 0.2,0.12,0.12 }, cf = { 0.04,0.36,-1.44 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_L_SafetyDot", size = { 0.08,0.06,0.03 }, cf = { 0.04,0.36,-1.505 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_L_Slide", size = { 2.52,0.54,0.5 }, cf = { 1.04,0.75,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_L_SlideMark", size = { 0.2,0.1,0.04 }, cf = { 1.65,0.77,-1.46 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_L_SlideRear", size = { 0.1,0.6,0.54 }, cf = { -0.25,0.74,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_L_Trigger", size = { 0.14,0.36,0.1 }, cf = { 0.59,0,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_R_Barrel", size = { 0.2,0.28,0.3 }, cf = { 2.34,0.77,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_R_Beavertail", size = { 0.16,0.42,0.3 }, cf = { -0.24,0.13,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_EjectPort", size = { 0.6,0.04,0.28 }, cf = { 1.25,1.04,0.1 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_R_Frame", size = { 1.88,0.46,0.44 }, cf = { 0.8,0.37,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_GripLower", size = { 0.46,0.72,0.4 }, cf = { 0.01,-0.46,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_GuardBottom", size = { 0.94,0.18,0.16 }, cf = { 0.67,-0.25,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_GuardFront", size = { 0.16,0.54,0.16 }, cf = { 1.06,-0.03,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_Hammer", size = { 0.12,0.3,0.16 }, cf = { -0.26,0.37,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_R_Heel", size = { 0.16,0.62,0.38 }, cf = { -0.22,-0.49,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_PanelInner", size = { 0.38,0.76,0.075 }, cf = { 0.01,-0.32,-0.2175 }, color = { 0.3035,0.3575,0.4673 }, mat = "NavyLight" },
		{ name = "T2DP_R_PanelOuter", size = { 0.38,0.76,0.09 }, cf = { 0.01,-0.32,0.225 }, color = { 0.3035,0.3575,0.4673 }, mat = "NavyLight" },
		{ name = "T2DP_R_Rail", size = { 0.84,0.18,0.46 }, cf = { 1.37,0.11,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_R_Safety", size = { 0.2,0.12,0.12 }, cf = { 0.04,0.36,0.24 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_R_SafetyDot", size = { 0.08,0.06,0.03 }, cf = { 0.04,0.36,0.305 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_R_Slide", size = { 2.52,0.54,0.5 }, cf = { 1.04,0.75,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_R_SlideRear", size = { 0.1,0.6,0.54 }, cf = { -0.25,0.74,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_R_SlideStop", size = { 0.3,0.08,0.1 }, cf = { 0.7,0.34,0.24 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_R_Trigger", size = { 0.14,0.36,0.1 }, cf = { 0.59,0,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
	},
	["OPTIC_L1"] = {
		{ name = "T2DP_OPTIC_L1_FrontPost_L", size = { 0.1,0.16,0.08 }, cf = { 2.23,1.06,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L1_FrontPost_R", size = { 0.1,0.16,0.08 }, cf = { 2.23,1.06,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L1_RearEarA_L", size = { 0.1,0.18,0.09 }, cf = { -0.1,1.07,-1.125 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L1_RearEarA_R", size = { 0.1,0.18,0.09 }, cf = { -0.1,1.07,0.075 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L1_RearEarB_L", size = { 0.1,0.18,0.09 }, cf = { -0.1,1.07,-1.275 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L1_RearEarB_R", size = { 0.1,0.18,0.09 }, cf = { -0.1,1.07,-0.075 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
	},
	["OPTIC_L2"] = {
		{ name = "T2DP_OPTIC_L2_Base_L", size = { 0.4,0.1,0.28 }, cf = { 0.6,1.03,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_OPTIC_L2_Base_R", size = { 0.4,0.1,0.28 }, cf = { 0.6,1.03,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_OPTIC_L2_Hood_L", size = { 0.28,0.2,0.24 }, cf = { 0.6,1.18,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L2_Hood_R", size = { 0.28,0.2,0.24 }, cf = { 0.6,1.18,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L2_Lens_L", size = { 0.06,0.12,0.12 }, cf = { 0.47,1.17,-1.2 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_OPTIC_L2_Lens_R", size = { 0.06,0.12,0.12 }, cf = { 0.47,1.17,-0 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
	},
	["OPTIC_L3"] = {
		{ name = "T2DP_OPTIC_L3_Ocular_L", size = { 0.13,0.22,0.22 }, cf = { -0.035,1.21,-1.2 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_OPTIC_L3_Ocular_R", size = { 0.13,0.22,0.22 }, cf = { -0.035,1.21,-0 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_OPTIC_L3_RingF_L", size = { 0.12,0.34,0.26 }, cf = { 1.09,1.17,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L3_RingF_R", size = { 0.12,0.34,0.26 }, cf = { 1.09,1.17,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L3_RingR_L", size = { 0.12,0.34,0.26 }, cf = { 0.19,1.17,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L3_RingR_R", size = { 0.12,0.34,0.26 }, cf = { 0.19,1.17,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_OPTIC_L3_Tube_L", size = { 1.2,0.18,0.18 }, cf = { 0.6,1.21,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_OPTIC_L3_Tube_R", size = { 1.2,0.18,0.18 }, cf = { 0.6,1.21,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
	},
	["MAGAZINE_L1"] = {
		{ name = "T2DP_MAG_L1_Baseplate_L", size = { 0.48,0.14,0.4 }, cf = { 0.02,-0.93,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L1_Baseplate_R", size = { 0.48,0.14,0.4 }, cf = { 0.02,-0.93,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L1_Body_L", size = { 0.4,0.16,0.34 }, cf = { 0.02,-0.82,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_MAG_L1_Body_R", size = { 0.4,0.16,0.34 }, cf = { 0.02,-0.82,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
	},
	["MAGAZINE_L2"] = {
		{ name = "T2DP_MAG_L2_Baseplate_L", size = { 0.48,0.14,0.4 }, cf = { 0.02,-1.25,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L2_Baseplate_R", size = { 0.48,0.14,0.4 }, cf = { 0.02,-1.25,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L2_Body_L", size = { 0.4,0.48,0.34 }, cf = { 0.02,-0.98,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_MAG_L2_Body_R", size = { 0.4,0.48,0.34 }, cf = { 0.02,-0.98,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_MAG_L2_Witness_L", size = { 0.12,0.24,0.04 }, cf = { 0.12,-1.04,-1.37 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_MAG_L2_Witness_R", size = { 0.12,0.24,0.04 }, cf = { 0.12,-1.04,0.17 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
	},
	["MAGAZINE_L3"] = {
		{ name = "T2DP_MAG_L3_Drum_L", size = { 0.6,0.46,0.48 }, cf = { 0.08,-1.09,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L3_Drum_R", size = { 0.6,0.46,0.48 }, cf = { 0.08,-1.09,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MAG_L3_Feed_L", size = { 0.32,0.16,0.3 }, cf = { 0.02,-0.82,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_MAG_L3_Feed_R", size = { 0.32,0.16,0.3 }, cf = { 0.02,-0.82,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_MAG_L3_Plate_L", size = { 0.36,0.3,0.04 }, cf = { 0.08,-1.09,-1.44 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_MAG_L3_Plate_R", size = { 0.36,0.3,0.04 }, cf = { 0.08,-1.09,0.24 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
	},
	["MUZZLE_L1"] = {
		{ name = "T2DP_MUZZLE_L1_Crown_L", size = { 0.26,0.42,0.42 }, cf = { 2.51,0.77,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L1_Crown_R", size = { 0.26,0.42,0.42 }, cf = { 2.51,0.77,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L1_Face_L", size = { 0.05,0.16,0.16 }, cf = { 2.645,0.77,-1.2 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_MUZZLE_L1_Face_R", size = { 0.05,0.16,0.16 }, cf = { 2.645,0.77,-0 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
	},
	["MUZZLE_L2"] = {
		{ name = "T2DP_MUZZLE_L2_Body_L", size = { 0.4,0.44,0.48 }, cf = { 2.58,0.77,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_MUZZLE_L2_Body_R", size = { 0.4,0.44,0.48 }, cf = { 2.58,0.77,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_MUZZLE_L2_FinB_L", size = { 0.2,0.12,0.32 }, cf = { 2.62,0.49,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L2_FinB_R", size = { 0.2,0.12,0.32 }, cf = { 2.62,0.49,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L2_FinT_L", size = { 0.2,0.12,0.32 }, cf = { 2.62,1.05,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L2_FinT_R", size = { 0.2,0.12,0.32 }, cf = { 2.62,1.05,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
	},
	["MUZZLE_L3"] = {
		{ name = "T2DP_MUZZLE_L3_Can_L", size = { 0.78,0.46,0.46 }, cf = { 2.77,0.77,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L3_Can_R", size = { 0.78,0.46,0.46 }, cf = { 2.77,0.77,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_MUZZLE_L3_Cap_L", size = { 0.12,0.5,0.5 }, cf = { 3.22,0.77,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_MUZZLE_L3_Cap_R", size = { 0.12,0.5,0.5 }, cf = { 3.22,0.77,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_MUZZLE_L3_Face_L", size = { 0.05,0.18,0.18 }, cf = { 3.305,0.77,-1.2 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
		{ name = "T2DP_MUZZLE_L3_Face_R", size = { 0.05,0.18,0.18 }, cf = { 3.305,0.77,-0 }, color = { 0.1517,0.1517,0.1718 }, mat = "Black" },
	},
	["SUPPORT_L1"] = {
		{ name = "T2DP_SUPPORT_L1_Pin_L", size = { 0.08,0.08,0.28 }, cf = { 1.35,-0.12,-1.2 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_SUPPORT_L1_Pin_R", size = { 0.08,0.08,0.28 }, cf = { 1.35,-0.12,-0 }, color = { 0.9309,0.8095,0.3133 }, mat = "Yellow" },
		{ name = "T2DP_SUPPORT_L1_Tab_L", size = { 0.2,0.34,0.2 }, cf = { 1.35,-0.03,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_SUPPORT_L1_Tab_R", size = { 0.2,0.34,0.2 }, cf = { 1.35,-0.03,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
	},
	["SUPPORT_L2"] = {
		{ name = "T2DP_SUPPORT_L2_Pad_L", size = { 0.32,0.18,0.26 }, cf = { 1.39,-0.35,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_SUPPORT_L2_Pad_R", size = { 0.32,0.18,0.26 }, cf = { 1.39,-0.35,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_SUPPORT_L2_Stop_L", size = { 0.24,0.48,0.22 }, cf = { 1.39,-0.1,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_SUPPORT_L2_Stop_R", size = { 0.24,0.48,0.22 }, cf = { 1.39,-0.1,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
	},
	["SUPPORT_L3"] = {
		{ name = "T2DP_SUPPORT_L3_Base_L", size = { 0.5,0.2,0.28 }, cf = { 1.44,-0.42,-1.2 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_SUPPORT_L3_Base_R", size = { 0.5,0.2,0.28 }, cf = { 1.44,-0.42,-0 }, color = { 0.2348,0.2828,0.3886 }, mat = "Navy" },
		{ name = "T2DP_SUPPORT_L3_FinF_L", size = { 0.2,0.42,0.16 }, cf = { 1.55,-0.15,-1.2 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_SUPPORT_L3_FinF_R", size = { 0.2,0.42,0.16 }, cf = { 1.55,-0.15,-0 }, color = { 0.2601,0.2601,0.2828 }, mat = "Charcoal" },
		{ name = "T2DP_SUPPORT_L3_Post_L", size = { 0.22,0.54,0.2 }, cf = { 1.38,-0.13,-1.2 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
		{ name = "T2DP_SUPPORT_L3_Post_R", size = { 0.22,0.54,0.2 }, cf = { 1.38,-0.13,-0 }, color = { 0.41,0.4236,0.4492 }, mat = "Steel" },
	},
}

local FIRE1_POS = Vector3.new(2.67,0.77,-0) -- right pistol muzzle face
local FIRE2_POS = Vector3.new(2.67,0.77,-1.2) -- left pistol muzzle face

-- LEFT_GUN_DELTA: rigid correction for the authored left pistol, from the external
-- visual review (Codex, 2026-08-13). The authored left pistol floated under the M4
-- idle pose; this delta yields equal 1.752-stud grip relationships and the reviewed
-- angled-akimbo pose. Applied before welding to every left-pistol part (^T2DP_L_ or
-- _L$) and to Fire2. The right pistol, Handle, Fire1, and WEAPON_DATA C0/C1 are
-- deliberately untouched.
local LEFT_GUN_DELTA = CFrame.new(
	1.138073, 1.002634, 0.642734,
	0.920940, 0.323412, 0.217425,
	-0.327541, 0.944669, -0.017809,
	-0.211155, -0.054815, 0.975914
)

local DEFAULTS = { OPTIC = "OPTIC_L1", MAGAZINE = "MAGAZINE_L1", MUZZLE = "MUZZLE_L1", SUPPORT = "SUPPORT_L1" }

local function spawnPart(r)
	local p = Instance.new("Part")
	p.Name = r.name
	p.Size = Vector3.new(r.size[1], r.size[2], r.size[3])
	p.CFrame = CFrame.new(table.unpack(r.cf))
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
	model.Name = "T2DualPistols"
	local handle: BasePart? = nil
	local parts: { BasePart } = {}
	for _, mod in moduleNames do
		for _, r in Modules[mod] do
			local p = spawnPart(r)
			if r.name:match("^T2DP_L_") or r.name:match("_L$") then
				p.CFrame = LEFT_GUN_DELTA * p.CFrame
			end
			p:SetAttribute("Module", mod)
			p.Parent = model
			if r.name == "Handle" then handle = p end
			table.insert(parts, p)
		end
	end
	assert(handle, "T2DualPistols: Handle missing")
	local function marker(name, pos, xf)
		local f = Instance.new("Part")
		f.Name = name
		f.Size = Vector3.new(0.05, 0.05, 0.05)
		f.CFrame = xf and (xf * CFrame.new(pos)) or CFrame.new(pos)
		f.Transparency = 1
		f.Anchored = false
		f.CanCollide = false
		f.CanTouch = false
		f.CanQuery = false
		f.Massless = true
		f:SetAttribute("Module", "BASE")
		f:SetAttribute("MaterialRole", "MARKER")
		f.Parent = model
		table.insert(parts, f)
	end
	marker("Fire1", FIRE1_POS)
	marker("Fire2", FIRE2_POS, LEFT_GUN_DELTA)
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
	local fam, lvl = name:match("^(%u+)_(L%d)$")
	if not fam or not DEFAULTS[fam] then return nil end
	local key = fam .. "_" .. lvl
	if not Modules[key] then return nil end
	local set = { "BASE" }
	for _, f in { "OPTIC", "MAGAZINE", "MUZZLE", "SUPPORT" } do
		table.insert(set, f == fam and key or DEFAULTS[f])
	end
	return build(set)
end

return {
	AssetName = "T2DualPistols",
	BuildDefault = BuildDefault,
	BuildVariant = BuildVariant,
	Manifest = {
		TotalVisible = 104,
		TotalTriangles = 1248,
		DefaultParts = 58,
		DefaultSize = Vector3.new(2.99, 2.16, 1.84), -- pre-delta authored bounds
		LeftGunDelta = true, -- external-review akimbo correction applied at build
		MaxMountErrorStuds = 0,
		Defaults = DEFAULTS,
	},
}

