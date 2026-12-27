local addonName, addon = ...

local defaults = {
    skipMaxed = true,
    cookingHotkeyEnabled = false,
    cookingHotkey = "ALT-C",
}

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

    print("|cffffd100ChronologicalProfessions|r loaded.")
end)
