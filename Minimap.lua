local addonName, addon = ...

function addon.CreateMinimapButton(settingsWindow)
    local button = CreateFrame("Button", addonName .. "MinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button:SetHighlightTexture(136477)

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture(136467)
    background:SetSize(24, 24)
    background:SetPoint("CENTER")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(525134)
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER")

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture(136430)
    border:SetSize(50, 50)
    border:SetPoint("TOPLEFT")

    local function updatePosition()
        local angle = addon.db.minimapAngle
        local radius = Minimap:GetWidth() / 2 + 5
        button:SetPoint("CENTER", Minimap, "CENTER",
            math.cos(angle) * radius, math.sin(angle) * radius)
    end

    local function drag()
        local x, y = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        local cx, cy = Minimap:GetCenter()
        addon.db.minimapAngle = math.atan2(y / scale - cy, x / scale - cx)
        updatePosition()
    end

    local function stopDragging()
        button:SetScript("OnUpdate", nil)
    end

    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", function()
        GameTooltip:Hide()
        button:SetScript("OnUpdate", drag)
    end)
    button:SetScript("OnDragStop", stopDragging)
    button:SetScript("OnHide", stopDragging)
    button:SetScript("OnClick", function()
        settingsWindow:Show()
    end)
    button:SetScript("OnEnter", function()
        GameTooltip:SetOwner(button, "ANCHOR_LEFT")
        GameTooltip:SetText(addonName)
        GameTooltip:AddLine("Left-click to open settings.", 1, 1, 1)
        if button:GetParent() == Minimap then
            GameTooltip:AddLine("Drag to move.", 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    Minimap:HookScript("OnSizeChanged", updatePosition)
    updatePosition()
end
