-- T2SMG (prefix T2SMG) — deterministic native-Part rebuild.
-- Normalized into Rojo source from the tier2-kimi lane-C package; variants were
-- exported already socket-mounted. Eject marker tagged so PlotVisualizer keeps it hidden.
-- Weapon space: muzzle +X, up +Y (Roblox). 1 unit = 1 stud.
local DEFAULTS = { OPTIC="L1", MAGAZINE="L2", MUZZLE="L1", SUPPORT="L2" }
local BASE = {
    { name="Handle", size={0.34, 1.05, 0.34}, cf={0, 0, 0, 0.978148, 0.207912, 0, -0.207912, 0.978148, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_Barrel", size={0.6, 0.2, 0.2}, cf={2, 0.72, 0, 1, 1.77986e-07, 0, 5.26324e-07, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_BarrelNut", size={0.12, 0.26, 0.26}, cf={1.86, 0.720001, 0, 1, 3.93793e-07, 0, -3.13282e-06, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_ButtPlate", size={0.16, 0.55, 0.34}, cf={-1.78, 0.66, 0, 1, -1.71643e-07, 0, 1.29384e-06, 1, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_ChargingHandle", size={0.16, 0.1, 0.14}, cf={-0.42, 0.95, -0.28, 1, 1.84084e-06, 0, 1.29384e-06, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_ChargingSlot", size={0.55, 0.07, 0.05}, cf={-0.3, 0.95, -0.225, 1, 2.1527e-06, 0, -1.55352e-07, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_CheekPad", size={0.5, 0.14, 0.16}, cf={-1.4, 0.91, 0, 1, -2.22796e-07, 0, 9.39366e-07, 1, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_EjectPort", size={0.4, 0.16, 0.05}, cf={0.35, 0.84, 0.225, 1, -5.10611e-07, 0, -1.18543e-06, 1, 0, 0, 0, 1}, color={0.1600, 0.1650, 0.1750}, mat="T2SMG_MidMetal", mod="T2SMG_BASE" },
    { name="T2SMG_GripBase", size={0.4, 0.16, 0.38}, cf={-0.11643, -0.547762, 0, 0.978148, 0.207912, 0, -0.207912, 0.978148, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_GripPanelL", size={0.26, 0.7, 0.06}, cf={-0.0166328, -0.0782513, -0.18, 0.978148, 0.207912, 0, -0.207912, 0.978148, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_GripPanelR", size={0.26, 0.7, 0.06}, cf={-0.0166328, -0.0782513, 0.18, 0.978148, 0.207912, 0, -0.207912, 0.978148, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_Handguard", size={0.85, 0.42, 0.4}, cf={1.42, 0.66, 0, 1, 4.92581e-08, 0, -5.60493e-07, 1, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_HandguardPanelL", size={0.6, 0.3, 0.06}, cf={1.42, 0.66, -0.21, 1, -3.76297e-07, 0, 5.26324e-07, 1, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_HandguardPanelR", size={0.6, 0.3, 0.06}, cf={1.42, 0.66, 0.21, 1, -3.76297e-07, 0, 5.26324e-07, 1, 0, 0, 0, 1}, color={0.0450, 0.0600, 0.1000}, mat="T2SMG_Navy", mod="T2SMG_BASE" },
    { name="T2SMG_MagRelease", size={0.1, 0.1, 0.08}, cf={0.6, 0.52, -0.24, 1, 1.84084e-06, 0, -8.31986e-07, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_MagWell", size={0.5, 0.35, 0.36}, cf={0.8, 0.42, 0, 1, -3.71431e-07, 0, 9.39366e-07, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_MagWellRim", size={0.56, 0.08, 0.4}, cf={0.8, 0.26, 0, 1, 2.93236e-06, 0, -3.50838e-07, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_PinFront", size={0.08, 0.08, 0.5}, cf={0.85, 0.86, 0, 1, 2.93236e-06, 0, 1.73566e-06, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_PinRear", size={0.08, 0.08, 0.5}, cf={-0.7, 0.86, 0, 1, 2.93236e-06, 0, 1.73566e-06, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_RailSegA", size={0.18, 0.08, 0.34}, cf={-0.55, 1.15, 0, 1, 2.93236e-06, 0, -8.35341e-08, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_RailSegB", size={0.18, 0.08, 0.34}, cf={0.0500001, 1.15, 0, 1, 2.93236e-06, 0, -8.35341e-08, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_RailSegC", size={0.18, 0.08, 0.34}, cf={0.65, 1.15, 0, 1, 2.93236e-06, 0, -8.35341e-08, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_RearPlate", size={0.12, 0.44, 0.4}, cf={-1, 0.72, 0, 1, -6.77678e-08, 0, -3.13282e-06, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_Receiver", size={2, 0.5, 0.44}, cf={0.05, 0.72, 0, 1, 5.10556e-07, 0, -1.23034e-07, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_ReceiverStep", size={2, 0.14, 0.48}, cf={0.0499998, 0.56, 0, 1, -2.22796e-07, 0, -1.23034e-07, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_ReceiverTop", size={1.7, 0.14, 0.4}, cf={7.6974e-08, 1.04, 0, 1, -2.22796e-07, 0, 4.3657e-08, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_RecoilPad", size={0.08, 0.6, 0.36}, cf={-1.9, 0.660001, 0, 1, 1.77986e-07, 0, 1.73566e-06, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_BASE" },
    { name="T2SMG_Selector", size={0.12, 0.12, 0.08}, cf={-0.28, 0.6, -0.24, 1, -1.65828e-06, 0, -3.13282e-06, 1, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_BASE" },
    { name="T2SMG_StockRod", size={0.9, 0.12, 0.12}, cf={-1.37, 0.82, 0, 1, -1.65828e-06, 0, -4.98973e-09, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_StockRodLow", size={0.8, 0.1, 0.1}, cf={-1.34, 0.52, 0, 1, 1.84084e-06, 0, 9.83846e-08, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_Trigger", size={0.09, 0.32, 0.09}, cf={0.24, 0.32, 0, 0.994522, 0.104528, 0, -0.104524, 0.994522, 0, 0, 0, 1}, color={0.1600, 0.1650, 0.1750}, mat="T2SMG_MidMetal", mod="T2SMG_BASE" },
    { name="T2SMG_TriggerGuardBottom", size={0.6, 0.08, 0.1}, cf={0.3, 0.145, 0, 1, 2.93236e-06, 0, 5.26324e-07, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_TriggerGuardFront", size={0.08, 0.34, 0.1}, cf={0.57, 0.32, 0, 1, 1.29581e-08, 0, 1.73566e-06, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_UnderRail", size={0.7, 0.08, 0.2}, cf={1.45, 0.410001, 0, 1, 2.93236e-06, 0, 3.3228e-07, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_BASE" },
    { name="T2SMG_Witness", size={0.14, 0.06, 0.06}, cf={0.72, 0.9, 0.23, 1, 1.11315e-06, 0, 3.06475e-06, 1, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_BASE" },
}
local VARIANTS = {
  ["MAGAZINE_L1"] = {
      { name="T2SMG_MAGAZINE_L1_Baseplate", size={0.38, 0.1, 0.3}, cf={0.8, -0.595, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L1" },
      { name="T2SMG_MAGAZINE_L1_Body", size={0.32, 0.62, 0.26}, cf={0.8, -0.235, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L1" },
      { name="T2SMG_MAGAZINE_L1_FrontRib", size={0.04, 0.5, 0.26}, cf={0.98, -0.235, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L1" },
      { name="T2SMG_MAGAZINE_L1_Insert", size={0.34, 0.2, 0.28}, cf={0.8, 0.165, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L1" },
  },
  ["MAGAZINE_L2"] = {
      { name="T2SMG_MAGAZINE_L2_Baseplate", size={0.38, 0.1, 0.3}, cf={0.919899, -1.05052, 0, 0.984808, -0.17365, 0, 0.173647, 0.984808, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L2" },
      { name="T2SMG_MAGAZINE_L2_Insert", size={0.34, 0.2, 0.28}, cf={0.8, 0.165, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L2" },
      { name="T2SMG_MAGAZINE_L2_LowerBody", size={0.32, 0.55, 0.26}, cf={0.8652, -0.740304, 0, 0.984808, -0.173647, 0, 0.173647, 0.984808, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L2" },
      { name="T2SMG_MAGAZINE_L2_UpperBody", size={0.32, 0.55, 0.26}, cf={0.8, -0.205, 0, 0.997564, -0.0697564, 0, 0.0697564, 0.997564, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L2" },
      { name="T2SMG_MAGAZINE_L2_WitnessStrip", size={0.06, 0.3, 0.03}, cf={0.796512, -0.155122, 0.145, 0.997565, -0.0697567, 0, 0.0697498, 0.997564, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_MAGAZINE_L2" },
  },
  ["MAGAZINE_L3"] = {
      { name="T2SMG_MAGAZINE_L3_DrumBody", size={0.52, 0.5, 0.46}, cf={0.8, -0.225, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MAGAZINE_L3" },
      { name="T2SMG_MAGAZINE_L3_DrumPlateL", size={0.4, 0.4, 0.05}, cf={0.8, -0.225, -0.245, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L3" },
      { name="T2SMG_MAGAZINE_L3_DrumPlateR", size={0.4, 0.4, 0.05}, cf={0.8, -0.225, 0.245, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L3" },
      { name="T2SMG_MAGAZINE_L3_Neck", size={0.34, 0.24, 0.28}, cf={0.8, 0.145, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MAGAZINE_L3" },
      { name="T2SMG_MAGAZINE_L3_WindKey", size={0.1, 0.16, 0.12}, cf={0.8, -0.035, 0.29, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_MAGAZINE_L3" },
  },
  ["MUZZLE_L1"] = {
      { name="T2SMG_MUZZLE_L1_FrontCap", size={0.06, 0.2, 0.2}, cf={2.515, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L1" },
      { name="T2SMG_MUZZLE_L1_KnurlRing", size={0.08, 0.3, 0.3}, cf={2.45, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MUZZLE_L1" },
      { name="T2SMG_MUZZLE_L1_NotchYellow", size={0.05, 0.06, 0.08}, cf={2.47, 0.88, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_MUZZLE_L1" },
      { name="T2SMG_MUZZLE_L1_Sleeve", size={0.2, 0.24, 0.24}, cf={2.37, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L1" },
  },
  ["MUZZLE_L2"] = {
      { name="T2SMG_MUZZLE_L2_Body", size={0.42, 0.3, 0.3}, cf={2.48, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MUZZLE_L2" },
      { name="T2SMG_MUZZLE_L2_BotPort", size={0.3, 0.08, 0.2}, cf={2.49, 0.53, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L2" },
      { name="T2SMG_MUZZLE_L2_Nose", size={0.08, 0.22, 0.22}, cf={2.72, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MUZZLE_L2" },
      { name="T2SMG_MUZZLE_L2_SidePlateR", size={0.3, 0.22, 0.04}, cf={2.49, 0.72, 0.17, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L2" },
      { name="T2SMG_MUZZLE_L2_TopPort", size={0.3, 0.08, 0.2}, cf={2.49, 0.91, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L2" },
  },
  ["MUZZLE_L3"] = {
      { name="T2SMG_MUZZLE_L3_CanBody", size={0.7, 0.36, 0.36}, cf={2.78, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MUZZLE_L3" },
      { name="T2SMG_MUZZLE_L3_FrontCap", size={0.1, 0.3, 0.3}, cf={3.16, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_MUZZLE_L3" },
      { name="T2SMG_MUZZLE_L3_RearCollar", size={0.16, 0.3, 0.3}, cf={2.35, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L3" },
      { name="T2SMG_MUZZLE_L3_RibA", size={0.06, 0.39, 0.39}, cf={2.57, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L3" },
      { name="T2SMG_MUZZLE_L3_RibB", size={0.06, 0.39, 0.39}, cf={2.93, 0.72, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_MUZZLE_L3" },
  },
  ["OPTIC_L1"] = {
      { name="T2SMG_OPTIC_L1_FrontBase", size={0.14, 0.08, 0.26}, cf={0.9, 1.15, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L1" },
      { name="T2SMG_OPTIC_L1_FrontPost", size={0.06, 0.2, 0.08}, cf={0.9, 1.29, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_OPTIC_L1" },
      { name="T2SMG_OPTIC_L1_RearBase", size={0.16, 0.1, 0.3}, cf={-0.5, 1.16, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L1" },
      { name="T2SMG_OPTIC_L1_RearNotch", size={0.16, 0.12, 0.34}, cf={-0.5, 1.27, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L1" },
  },
  ["OPTIC_L2"] = {
      { name="T2SMG_OPTIC_L2_Base", size={0.5, 0.08, 0.3}, cf={0.15, 1.15, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L2" },
      { name="T2SMG_OPTIC_L2_Housing", size={0.42, 0.24, 0.34}, cf={0.15, 1.45, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L2" },
      { name="T2SMG_OPTIC_L2_LensFront", size={0.05, 0.16, 0.26}, cf={0.365, 1.45, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.1600, 0.1650, 0.1750}, mat="T2SMG_MidMetal", mod="T2SMG_OPTIC_L2" },
      { name="T2SMG_OPTIC_L2_Riser", size={0.24, 0.14, 0.24}, cf={0.15, 1.26, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_OPTIC_L2" },
      { name="T2SMG_OPTIC_L2_TopDial", size={0.1, 0.08, 0.1}, cf={0.15, 1.61, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.8000, 0.6000, 0.0800}, mat="T2SMG_Yellow", mod="T2SMG_OPTIC_L2" },
  },
  ["OPTIC_L3"] = {
      { name="T2SMG_OPTIC_L3_ObjectiveBell", size={0.22, 0.34, 0.34}, cf={0.65, 1.37, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L3" },
      { name="T2SMG_OPTIC_L3_Ocular", size={0.16, 0.28, 0.28}, cf={-0.27, 1.37, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L3" },
      { name="T2SMG_OPTIC_L3_RingFront", size={0.12, 0.14, 0.32}, cf={0.47, 1.18, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_OPTIC_L3" },
      { name="T2SMG_OPTIC_L3_RingRear", size={0.12, 0.14, 0.32}, cf={-0.13, 1.18, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_OPTIC_L3" },
      { name="T2SMG_OPTIC_L3_Tube", size={0.8, 0.24, 0.24}, cf={0.17, 1.37, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_OPTIC_L3" },
      { name="T2SMG_OPTIC_L3_Turret", size={0.1, 0.12, 0.1}, cf={0.17, 1.55, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_OPTIC_L3" },
  },
  ["SUPPORT_L1"] = {
      { name="T2SMG_SUPPORT_L1_LoopBar", size={0.1, 0.06, 0.25}, cf={1.53, 0.07, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L1" },
      { name="T2SMG_SUPPORT_L1_LoopLegL", size={0.1, 0.22, 0.05}, cf={1.53, 0.2, -0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L1" },
      { name="T2SMG_SUPPORT_L1_LoopLegR", size={0.1, 0.22, 0.05}, cf={1.53, 0.2, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L1" },
      { name="T2SMG_SUPPORT_L1_StopNub", size={0.12, 0.14, 0.2}, cf={1.45, 0.32, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L1" },
  },
  ["SUPPORT_L2"] = {
      { name="T2SMG_SUPPORT_L2_BasePad", size={0.26, 0.08, 0.26}, cf={1.55652, -0.256296, 0, 0.951057, -0.309011, 0, 0.309015, 0.951058, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L2" },
      { name="T2SMG_SUPPORT_L2_FingerRidge", size={0.08, 0.1, 0.24}, cf={1.60267, -0.009981, 0, 0.951058, -0.309019, 0, 0.309011, 0.951056, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L2" },
      { name="T2SMG_SUPPORT_L2_RearRidge", size={0.06, 0.12, 0.24}, cf={1.36205, -0.046103, 0, 0.951056, -0.309016, 0, 0.309019, 0.951057, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L2" },
      { name="T2SMG_SUPPORT_L2_Stop", size={0.14, 0.2, 0.24}, cf={1.45, 0.29, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L2" },
      { name="T2SMG_SUPPORT_L2_StubGrip", size={0.2, 0.5, 0.22}, cf={1.47, 0.01, 0, 0.951057, -0.309018, 0, 0.309016, 0.951056, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L2" },
  },
  ["SUPPORT_L3"] = {
      { name="T2SMG_SUPPORT_L3_Axle", size={0.1, 0.1, 0.34}, cf={1.45, 0.19, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L3" },
      { name="T2SMG_SUPPORT_L3_FootL", size={0.12, 0.06, 0.12}, cf={1.45, -0.432177, -0.275153, 1, 0, 0, 0, 0.970297, -0.241926, 0, 0.241916, 0.970295}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L3" },
      { name="T2SMG_SUPPORT_L3_FootR", size={0.12, 0.06, 0.12}, cf={1.45, -0.432177, 0.275153, 1, 0, 0, 0, 0.970297, 0.241926, 0, -0.241916, 0.970295}, color={0.0300, 0.0320, 0.0380}, mat="T2SMG_NearBlack", mod="T2SMG_SUPPORT_L3" },
      { name="T2SMG_SUPPORT_L3_LegL", size={0.07, 0.62, 0.07}, cf={1.45, -0.121683, -0.197738, 1, 0, 0, 0, 0.970296, -0.241927, 0, 0.241923, 0.970294}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L3" },
      { name="T2SMG_SUPPORT_L3_LegR", size={0.07, 0.62, 0.07}, cf={1.45, -0.121683, 0.197738, 1, 0, 0, 0, 0.970296, 0.241927, 0, -0.241923, 0.970294}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L3" },
      { name="T2SMG_SUPPORT_L3_MountBlock", size={0.22, 0.16, 0.26}, cf={1.45, 0.31, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1}, color={0.0950, 0.1000, 0.1100}, mat="T2SMG_DarkMetal", mod="T2SMG_SUPPORT_L3" },
  },
}
local FIRE_BY_MUZZLE = {
  ["L1"] = {2.545, 0.72, -0},
  ["L2"] = {2.76, 0.72, -0},
  ["L3"] = {3.21, 0.72, -0},
}
local EJECT_POS = {0.35, 0.84, 0.27}

local function mkPart(d)
    local p = Instance.new("Part")
    p.Name = d.name
    p.Size = Vector3.new(d.size[1], d.size[2], d.size[3])
    p.CFrame = CFrame.new(table.unpack(d.cf))
    p.Color = Color3.new(d.color[1], d.color[2], d.color[3])
    p.Material = Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Anchored = false
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.Massless = true
    p:SetAttribute("Module", d.mod)
    p:SetAttribute("MaterialRole", d.mat)
    return p
end

local function mkMarker(name, pos)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = Vector3.new(0.05, 0.05, 0.05)
    p.CFrame = CFrame.new(pos[1], pos[2], pos[3])
    p.Transparency = 1
    p.Material = Enum.Material.SmoothPlastic
    p.Anchored = false
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.Massless = true
    return p
end

local function buildWith(sel)
    local model = Instance.new("Model")
    model.Name = "T2SMG"
    local handle
    local made = {}
    local function emit(d)
        local p = mkPart(d)
        p.Parent = model
        table.insert(made, p)
        if d.name == "Handle" then handle = p end
    end
    for _, d in ipairs(BASE) do emit(d) end
    for _, fam in ipairs({ "OPTIC", "MAGAZINE", "MUZZLE", "SUPPORT" }) do
        local key = fam .. "_" .. sel[fam]
        local set = VARIANTS[key]
        assert(set, "unknown variant " .. key)
        for _, d in ipairs(set) do emit(d) end
    end
    assert(handle, "Handle missing")
    model.PrimaryPart = handle
    local fire = mkMarker("Fire", FIRE_BY_MUZZLE[sel.MUZZLE])
    fire:SetAttribute("Module", "BASE")
    fire:SetAttribute("MaterialRole", "MARKER")
    fire.Parent = model
    table.insert(made, fire)
    local eject = mkMarker("Eject", EJECT_POS)
    eject:SetAttribute("Module", "BASE")
    eject:SetAttribute("MaterialRole", "MARKER")
    eject.Parent = model
    table.insert(made, eject)
    for _, p in ipairs(made) do
        if p ~= handle then
            local w = Instance.new("WeldConstraint")
            w.Part0 = handle
            w.Part1 = p
            w.Parent = handle
        end
    end
    return model
end

return {
    AssetName = "T2SMG",
    BuildDefault = function()
        return buildWith({ OPTIC = "L1", MAGAZINE = "L2", MUZZLE = "L1", SUPPORT = "L2" })
    end,
    BuildVariant = function(name)
        local n = name:gsub("^T2SMG_", "")
        local fam, lvl = n:match("^(%u+)_(L%d)$")
        if not fam or not VARIANTS[fam .. "_" .. lvl] then return nil end
        local sel = { OPTIC = "L1", MAGAZINE = "L2", MUZZLE = "L1", SUPPORT = "L2" }
        sel[fam] = lvl
        return buildWith(sel)
    end,
    Manifest = {
        BaseParts = 35, DefaultParts = 55, TotalVisible = 93, Triangles = 1116,
        Dimensions = Vector3.new(4.485, 2.5228, 0.61),
        MaxMountPosErr = 0.0, MaxMountAngErrDeg = 0.0,
        GripC0 = "CFrame.new(0.42,-1.0,0.06)*CFrame.Angles(0,math.rad(-90),0)*CFrame.Angles(0,0,math.rad(-12))",
    },
}
