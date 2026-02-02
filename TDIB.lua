-- TheDumbestItemButton

TDB = {}
TDB["item_btn"] = {}
TDB["item_tex"] = {}

TDB["map_item"] = {} -- {FileId, Buff Name, ItemId, Item Name}
TDB["map_item"][1] = {3566863, "Ethereal Augmentation", 243191, "Ethereal Augment Rune"} -- 1234969

function TDB:setupFrame()
	local frame = CreateFrame("Frame", "TDBFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:RegisterEvent("ADDON_LOADED")
	frame:RegisterEvent("PLAYER_ENTERING_WORLD")
	frame:RegisterEvent('PLAYER_SPECIALIZATION_CHANGED')
	frame:RegisterEvent("PLAYER_ALIVE")
	frame:RegisterEvent("PLAYER_LOGIN")
	frame:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
	frame:RegisterEvent("PLAYER_REGEN_DISABLED")
	frame:RegisterEvent("PLAYER_REGEN_ENABLED")
	frame:RegisterEvent("PLAYER_UNGHOST")
	frame:RegisterEvent("READY_CHECK")
	frame:RegisterEvent("START_PLAYER_COUNTDOWN")
	frame:RegisterEvent("UNIT_AURA")
	frame:RegisterEvent("UNIT_CONNECTION")
	frame:RegisterEvent("UNIT_PET")
	frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	return frame
end

function TDB:createButton(btnName, secure, xoff, yoff)
	local btn = CreateFrame("Button", btnName, UIParent, secure and "SecureActionButtonTemplate" or nil)
	btn:SetFrameStrata("BACKGROUND")
	btn:SetSize(64, 64)
	btn:SetPoint("CENTER", 300 + (xoff or 0), 0 - (yoff or 0))
	btn:SetMovable(true)
	btn:RegisterForDrag("RightButton")
	btn:SetScript("OnDragStart", btn.StartMoving)
	btn:SetScript("OnDragStop", btn.StopMovingOrSizing)
	if secure == "item" then
		btn:SetAttribute("type", "item")
		btn:RegisterForClicks("LeftButtonDown")
	else
		btn:SetScript("OnClick", function() btn:Hide() end)
	end
	btn:Hide()
	return btn
end

function TDB:createIcon(btn, fid)
	local tex = btn:CreateTexture(nil, "BACKGROUND")
	tex:SetTexture(fid or 136235)
	tex:SetAllPoints(btn)

	btn.texture = tex
	btn:Hide()
	return tex
end

local function showWithItem(btn, t)
	local c1 = GetItemCount(t[3])
	if c1 < 1 then
		if btn then btn:Hide() end
		return false
	end
	local buff2 = AuraUtil.FindAuraByName(t[2], "player")
	if not buff2 then
		if btn then btn:Show() end
		return true
	else
		if btn then btn:Hide() end
		return false
	end
	
end

function TDB:render()
	for i in pairs(TDB["item_btn"]) do
		--ChatFrame1:AddMessage(tostring(i))
		showWithItem(TDB["item_btn"][i], TDB["map_item"][i])
	end
end

local function handler(self, event, ...)
	if InCombatLockdown() then return end
	if event == 'PLAYER_REGEN_DISABLED' then
		for _, val in ipairs(TDB["item_btn"]) do
			if val then val:Hide() end
		end
		return
	end
	if event == 'ADDON_LOADED' then
		C_Timer.After(1, function()
			TDB:setupItemButtons()
		end)
		self:UnregisterEvent('ADDON_LOADED')
		self.ADDON_LOADED = nil
	end
	TDB:render()
end

function TDB:setupItemButtons()
	for i, val in ipairs(TDB["map_item"]) do
		local c1 = GetItemCount(val[4])
		if c1 < 1 then
			TDB["item_btn"][i] = nil
			TDB["item_tex"][i] = nil
			ChatFrame1:AddMessage(" No " .. val[2] .. " - " .. val[3] .. " " .. tostring(c1))
			return
		end
		TDB["item_btn"][i] = TDB:createButton("TDB_item_" .. tostring(i), "item", i*65)
		TDB["item_btn"][i]:SetAttribute("item", val[4])
		TDB["item_tex"][i] = TDB:createIcon(TDB["item_btn"][i], val[1])
	end
end

local frame = TDB:setupFrame()
frame:SetScript("OnEvent", handler)