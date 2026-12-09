local ADDON_NAME, ns = ...

-- Canvas panel (like GearedForever / CheapUpgrades): normal FontStrings,
-- not Vertical Layout section headers (those use a huge title font).

EventUtil.ContinueOnAddOnLoaded(ADDON_NAME, function()
	ns.LoadDB()

	local panel = CreateFrame("Frame")

	local note = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	note:SetPoint("TOPLEFT", 16, -16)
	note:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
	note:SetJustifyH("LEFT")
	note:SetJustifyV("TOP")
	note:SetSpacing(2)
	note:SetText(table.concat({
		"Requires : Nameplates > Aggro Display > Health Bar Color.",
		"",
		"Tank : ",
		"    · Safe = aggro ",
		"    · Danger = no aggro",
		"Not tank : ",
		"    · Safe = no aggro ",
		"    · Danger = aggro",
	}, "\n"))

	local function AddColorRow(anchor, key, labelText)
		local label = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -18)
		label:SetText(labelText)

		local swatch = CreateFrame("Button", nil, panel)
		swatch:SetSize(18, 18)
		swatch:SetPoint("LEFT", label, "RIGHT", 10, 0)
		local tex = swatch:CreateTexture(nil, "ARTWORK")
		tex:SetAllPoints()

		local function Paint()
			local r, g, b = ns.RGBFromHex(NNTCDB[key])
			tex:SetColorTexture(r, g, b)
		end
		Paint()

		swatch:SetScript("OnClick", function()
			local r, g, b = ns.RGBFromHex(NNTCDB[key])
			ColorPickerFrame:SetupColorPickerAndShow({
				r = r,
				g = g,
				b = b,
				swatchFunc = function()
					local nr, ng, nb = ColorPickerFrame:GetColorRGB()
					NNTCDB[key] = CreateColor(nr, ng, nb):GenerateHexColor()
					Paint()
					ns.Apply()
				end,
				cancelFunc = function()
					local pr, pg, pb = ColorPickerFrame:GetPreviousValues()
					NNTCDB[key] = CreateColor(pr, pg, pb):GenerateHexColor()
					Paint()
					ns.Apply()
				end,
			})
		end)

		return label
	end

	local safe = AddColorRow(note, "safe", "Safe color")
	AddColorRow(safe, "danger", "Danger color")

	local category = Settings.RegisterCanvasLayoutCategory(panel, "NativeNameplateThreatColor")
	Settings.RegisterAddOnCategory(category)
end)
