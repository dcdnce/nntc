local ADDON_NAME, ns = ...

EventUtil.ContinueOnAddOnLoaded(ADDON_NAME, function()
	ns.LoadDB()

	local category = Settings.RegisterVerticalLayoutCategory("NativeNameplateThreatColor")

	local function RegisterColor(key, label, tooltip, default)
		local setting = Settings.RegisterAddOnSetting(
			category,
			"NNTC_" .. key,
			key,
			NNTCDB,
			Settings.VarType.String,
			label,
			default
		)
		setting:SetValueChangedCallback(function()
			ns.Apply()
		end)
		Settings.CreateColorSwatch(category, setting, { tooltip = tooltip })
	end

	RegisterColor(
		"safe",
		"Safe color",
		"Tank: you have aggro. DPS/Heal: the mob is not on you. Requires Nameplates > Aggro Display > Health Bar Color.",
		ns.DEFAULTS.safe
	)
	RegisterColor(
		"danger",
		"Danger color",
		"Tank: you do not have aggro. DPS/Heal: the mob is on you.",
		ns.DEFAULTS.danger
	)

	Settings.RegisterAddOnCategory(category)
end)
