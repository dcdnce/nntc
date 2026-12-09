-- hooks related method, to insure we have our threat color
-- ! hooks are cache only

local _, ns = ...

local hookedPlates = setmetatable({}, { __mode = "k" })

local function OnBlizzardBarColor(frame, bar, r, g, b)
	-- return if WE just painted
	if ns.painting then
		return
	end

	-- keep blizzard color for later
	local color = ns.blizzardColors[bar]
	if color then
		color[1], color[2], color[3] = r, g, b
	else
		ns.blizzardColors[bar] = { r, g, b }
	end

	-- rewrite color from the cache
	ns.PaintThreat(frame)
end

local function HookPlate(frame)
	if not frame or hookedPlates[frame] then
		return
	end
	hookedPlates[frame] = true

	local bar = frame.healthBar
	if not bar then
		return
	end

	-- bind the hook to event "SetStatusBarColor" 
	hooksecurefunc(bar, "SetStatusBarColor", function(_, r, g, b)
		OnBlizzardBarColor(frame, bar, r, g, b)
	end)
end

-- one whole hook for each plate
function ns.HookPlates(event, unit)
	if event == "NAME_PLATE_UNIT_ADDED" then
		HookPlate(ns.GetUnitFrame(unit))
	elseif event == "PLAYER_ENTERING_WORLD" then
		for i = 1, 40 do
			HookPlate(ns.GetUnitFrame("nameplate" .. i))
		end
	end
end
