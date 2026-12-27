local addonName, addon = ...

local defaults = {
    skipMaxed = true,
    cookingHotkeyEnabled = false,
    cookingHotkey = "ALT-C",
    minimapAngle = math.rad(225),
}

local function createSettingsWindow()
    local window = CreateFrame("Frame", addonName .. "SettingsFrame", UIParent, "BasicFrameTemplate")
    window:Hide()
    window:SetSize(390, 150)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window.TitleText:SetText(addonName)
    table.insert(UISpecialFrames, window:GetName())

    local checkbox = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
    checkbox:SetPoint("TOPLEFT", 16, -34)
    checkbox:SetHitRectInsets(0, -180, 0, 0)
    local label = checkbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", checkbox, "RIGHT", 2, 0)
    label:SetText("Skip completed expansions")

    local description = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    description:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -10)
    description:SetWidth(315)
    description:SetJustifyH("LEFT")
    description:SetText("Select the oldest unfinished expansion, or the newest if all are complete. Disable to always select the oldest learned expansion.")

    window:SetScript("OnShow", function()
        checkbox:SetChecked(addon.db.skipMaxed)
    end)
    checkbox:SetScript("OnClick", function(self)
        addon.db.skipMaxed = self:GetChecked() == true
    end)
    return window
end

local function registerSettings(window)
    local panel = CreateFrame("Frame")
    panel:Hide()
    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetSize(180, 26)
    button:SetPoint("TOPLEFT", 16, -16)
    button:SetText("Open settings")
    button:SetScript("OnClick", function()
        -- Skip the transition back to the game menu, but respect pending changes.
        SettingsPanel:Close(true)
        if not SettingsPanel:IsShown() then
            window:Show()
        end
    end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, addonName)
    Settings.RegisterAddOnCategory(category)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    self:UnregisterEvent(event)

    if type(ChronologicalProfessionsDB) ~= "table" then
        ChronologicalProfessionsDB = {}
    end

    addon.db = ChronologicalProfessionsDB
    for key, value in pairs(defaults) do
        if addon.db[key] == nil then
            addon.db[key] = value
        end
    end

    local window = createSettingsWindow()
    registerSettings(window)
    addon.CreateMinimapButton(window)
    print("|cffffd100ChronologicalProfessions|r loaded.")
end)
