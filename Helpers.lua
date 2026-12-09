local _, ns = ...

function ns.IsSecret(value)
	return issecretvalue and issecretvalue(value)
end

function ns.RGBFromHex(hex)
	local r, g, b = hex:match("^%x%x(%x%x)(%x%x)(%x%x)$")
	if not r then
		return 0, 1, 0
	end
	return tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
end

function ns.IsHexColor(value)
	return type(value) == "string" and #value == 8 and value:match("^%x+$")
end

-- transform Unit token into UI Frame 
function ns.GetUnitFrame(unit)
	local plate = C_NamePlate.GetNamePlateForUnit(unit)
	local frame = plate and plate.UnitFrame
	if frame and not frame:IsForbidden() then
		return frame
	end
end

function ns.SetBarColor(bar, r, g, b)
	ns.painting = true
	bar:SetStatusBarColor(r, g, b)
	ns.painting = false
end

-- paint on Frame
function ns.PaintThreat(frame)
	local unit = frame.displayedUnit or frame.unit
	if type(unit) ~= "string" then
		return
	end
	local color = ns.threatColors[unit]
	if not color then
		return
	end
	ns.SetBarColor(frame.healthBar, color[1], color[2], color[3])
end

function ns.RestoreBlizzardColor(frame)
	local bar = frame.healthBar
	local color = bar and ns.blizzardColors[bar]
	if color then
		ns.SetBarColor(bar, color[1], color[2], color[3])
	end
end
