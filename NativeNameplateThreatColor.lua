local ADDON_NAME, ns = ...

local reportedError = false

-- core function
local function ThreatColorForUnit(unit)
	local enemy = UnitCanAttack("player", unit)
	if ns.IsSecret(enemy) or not enemy then
		return
	end

	local isPlayer = UnitIsPlayer(unit)
	if ns.IsSecret(isPlayer) or isPlayer then
		return
	end

	local status = UnitThreatSituation("player", unit)
	if ns.IsSecret(status) or status == nil then
		return
	end

	local isTank = PlayerUtil.IsPlayerEffectivelyTank()
	if ns.IsSecret(isTank) then
		return
	end

	-- core logic
	local onMe = status == 2 or status == 3
	if isTank then
		return onMe and ns.colors.safe or ns.colors.danger
	end
	return onMe and ns.colors.danger or ns.colors.safe
end

-- recompute
function ns.Recompute()
	local previous = ns.threatColors
	ns.threatColors = {}

	-- assign colors to units
	for i = 1, 40 do -- 40 is max!
		local unit = "nameplate" .. i -- "nameplate<i>"
		if UnitExists(unit) then
			local color = ThreatColorForUnit(unit)
			if color then
				ns.threatColors[unit] = { color[1], color[2], color[3] }
			end
		end
	end

	-- retrieve associated Frame UI and paint
	for unit in pairs(ns.threatColors) do
		local frame = ns.GetUnitFrame(unit)
		if frame then
			ns.PaintThreat(frame)
		end
	end

	-- remove previous 
	for unit in pairs(previous) do
		if not ns.threatColors[unit] then
			local frame = ns.GetUnitFrame(unit)
			if frame then
				ns.RestoreBlizzardColor(frame)
			end
		end
	end
end

function ns.Apply()
	ns.LoadColorsFromDB()
	ns.Recompute()
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("PLAYER_ROLES_ASSIGNED")
events:RegisterEvent("NAME_PLATE_UNIT_ADDED")
events:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
events:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
events:RegisterEvent("UNIT_THREAT_LIST_UPDATE")

events:SetScript("OnEvent", function(_, event, unit)
	-- load only :)
	if event == "ADDON_LOADED" then
		if unit == ADDON_NAME then
			ns.LoadDB()
			events:UnregisterEvent("ADDON_LOADED")
		end
		return
	end

	-- all other events, base logic
	local ok, err = pcall(function()
		ns.HookPlates(event, unit)
		ns.Recompute()
	end)
	if not ok and not reportedError then
		reportedError = true
		print("|cffff8800NativeNameplateThreatColor:|r " .. tostring(err))
	end
end)
