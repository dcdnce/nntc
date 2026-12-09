local _, ns = ...

-- safe: Plater default ({.5, .5, 1}); danger: Blizzard RED_THREAT ({1, 0, 0})
ns.DEFAULTS = {
	safe = "ff8080ff",
	danger = "ffff0000",
}

ns.colors = {
	safe = { 0.5, 0.5, 1 },
	danger = { 1, 0, 0 },
}

ns.threatColors = {} -- ["nameplateN"] = { r, g, b }
ns.blizzardColors = setmetatable({}, { __mode = "k" }) -- mode k = weak tables
ns.painting = false

function ns.LoadColorsFromDB()
	local r, g, b = ns.RGBFromHex(NNTCDB.safe)
	ns.colors.safe[1], ns.colors.safe[2], ns.colors.safe[3] = r, g, b
	r, g, b = ns.RGBFromHex(NNTCDB.danger)
	ns.colors.danger[1], ns.colors.danger[2], ns.colors.danger[3] = r, g, b
end

function ns.LoadDB()
	if type(NNTCDB) ~= "table" then
		NNTCDB = {}
	end
	for key, value in pairs(ns.DEFAULTS) do
		if not ns.IsHexColor(NNTCDB[key]) then
			NNTCDB[key] = value
		end
	end
	ns.LoadColorsFromDB()
end
