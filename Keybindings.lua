local addonName, addon = ...

local owner = CreateFrame("Frame")
local boundKey, boundSpell
local updating = false

local function getCookingSpell()
    local index = select(5, GetProfessions())
    if not index then
        return
    end

    local _, _, _, _, count, offset = GetProfessionInfo(index)
    if not count or not offset then
        return
    end

    -- Match the profession book's crafting spell, not Cooking Fire.
    local bank = Enum.SpellBookSpellBank.Player
    for slot = offset + 1, offset + count do
        local info = C_SpellBook.GetSpellBookItemInfo(slot, bank)
        if info and info.spellID and C_TradeSkillUI.CanTradeSkillShowCraftingUI(info.spellID) then
            return C_SpellBook.GetSpellBookItemName(slot, bank)
        end
    end
end

local function isOwnBinding(key, action)
    return boundKey == key and boundSpell and action == "SPELL " .. boundSpell
end

local function isBound(key)
    local normal = GetBindingAction(key)
    local active = GetBindingAction(key, true)
    if normal and normal ~= "" then
        return true
    end
    return active and active ~= "" and not isOwnBinding(key, active)
end

local function updateBinding()
    if InCombatLockdown() or updating then
        return
    end
    local key = addon.db.cookingHotkey
    local spell = addon.db.cookingHotkeyEnabled and getCookingSpell()
    if boundSpell == spell and isOwnBinding(key, GetBindingAction(key, true)) and not isBound(key) then
        return
    end

    -- UPDATE_BINDINGS can fire synchronously while changing overrides.
    updating = true
    if boundKey then
        ClearOverrideBindings(owner)
        boundKey, boundSpell = nil, nil
    end
    if spell and not isBound(key) then
        SetOverrideBindingSpell(owner, false, key, spell)
        boundKey, boundSpell = key, spell
    end
    updating = false
end

function addon.SetupHotkeyInput(window, enabled, button, hint)
    -- Only the visible listener consumes keyboard input.
    local listener = CreateFrame("Frame", nil, window)
    listener:Hide()
    listener:EnableKeyboard(true)

    local function refresh(message)
        listener:Hide()
        local key = addon.db.cookingHotkey
        enabled:SetChecked(addon.db.cookingHotkeyEnabled)
        button:SetEnabled(addon.db.cookingHotkeyEnabled and not InCombatLockdown())
        button:SetText(GetBindingText(key))
        if message then
            hint:SetText(message)
        elseif InCombatLockdown() then
            hint:SetText("Hotkey changes take effect after combat.")
        elseif not addon.db.cookingHotkeyEnabled then
            hint:SetText("Enable the hotkey to edit the saved key.")
        elseif isBound(key) then
            hint:SetText("This key is already bound. Choose a different key.")
        elseif isOwnBinding(key, GetBindingAction(key, true)) then
            hint:SetText("Press " .. GetBindingText(key) .. " to open Cooking.")
        elseif boundKey == key then
            hint:SetText("The saved hotkey could not be activated.")
        else
            hint:SetText("Cooking is unavailable on this character.")
        end
    end

    enabled:SetScript("OnClick", function(self)
        addon.db.cookingHotkeyEnabled = self:GetChecked() == true
        updateBinding()
        refresh()
    end)
    button:SetScript("OnClick", function()
        if listener:IsShown() or InCombatLockdown() then
            refresh()
            return
        end
        button:SetText("Press a key")
        hint:SetText("Use Alt, Ctrl or Shift if desired. Press Esc to cancel.")
        listener:Show()
    end)
    listener:SetScript("OnKeyDown", function(_, key)
        if key == "ESCAPE" or InCombatLockdown() then
            refresh()
        elseif not IsKeyPressIgnoredForBinding(key) then
            local chord = CreateKeyChordStringUsingMetaKeyState(key)
            if isBound(chord) then
                refresh(GetBindingText(chord) .. " is already bound. Saved key unchanged.")
            else
                addon.db.cookingHotkey = chord
                updateBinding()
                refresh()
            end
        end
    end)

    owner:RegisterEvent("PLAYER_LOGIN")
    owner:RegisterEvent("SPELLS_CHANGED")
    owner:RegisterEvent("SKILL_LINES_CHANGED")
    owner:RegisterEvent("UPDATE_BINDINGS")
    owner:RegisterEvent("PLAYER_REGEN_DISABLED")
    owner:RegisterEvent("PLAYER_REGEN_ENABLED")
    owner:SetScript("OnEvent", function(_, event)
        if updating then
            return
        end
        if event ~= "PLAYER_REGEN_DISABLED" then
            updateBinding()
        end
        if window:IsShown() and (not listener:IsShown() or event == "PLAYER_REGEN_DISABLED") then
            refresh()
        end
    end)
    window:HookScript("OnShow", function() refresh() end)
    window:HookScript("OnHide", function() listener:Hide() end)
end
