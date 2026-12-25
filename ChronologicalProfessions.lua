local skipMaxed = true
local debugEnabled = false

local function debugPrint(...)
    if debugEnabled then
        print("|cffffd100ChronologicalProfessions|r:", ...)
    end
end

-- Secondary profession skill lines missing from
-- GetAllProfessionTradeSkillLines().
-- Ordered from newest to oldest expansion.
local secondarySkillLines = {
    [185] = { -- Cooking
        2908, 2873, 2824, 2752,
        2541, 2542, 2543, 2544,
        2545, 2546, 2547, 2548
    },
    [356] = { -- Fishing
        2911, 2876, 2826, 2754,
        2585, 2586, 2587, 2588,
        2589, 2590, 2591, 2592
    }
}

local function getLearnedExpansions(professionID)
    local expansions = {}

    local skillLines = secondarySkillLines[professionID]
        or C_TradeSkillUI.GetAllProfessionTradeSkillLines()

    debugPrint("Profession", professionID, "Skill lines:", #skillLines)

    for _, skillLineID in ipairs(skillLines) do
        local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLineID)

        if info and info.parentProfessionID == professionID then
            debugPrint(
                skillLineID,
                info.professionName,
                info.skillLevel,
                info.maxSkillLevel
            )
        end

        if info
            and info.parentProfessionID == professionID
            and info.maxSkillLevel > 0 then

            table.insert(expansions, info)
        end
    end

    return expansions
end

local function selectTargetExpansion(expansions)
    -- Find the oldest eligible expansion.
    for i = #expansions, 1, -1 do
        local info = expansions[i]

        if not skipMaxed
            or info.skillLevel < info.maxSkillLevel then
            return info
        end
    end

    -- Fall back to the newest learned expansion.
    return expansions[1]
end

local target = selectTargetExpansion(getLearnedExpansions(186))

if target then
    debugPrint("CP Target:", target.professionName,
        target.skillLevel, target.maxSkillLevel)
end

hooksecurefunc(ProfessionsBookFrame, "FormatProfession", function(self, frame, index)
    if not index then
        return
    end

    local professionID = select(7, GetProfessionInfo(index))

    if not professionID then
        return
    end

    local expansions = getLearnedExpansions(professionID)

    -- debugPrint("CP:", professionID, frame.skillName, #expansions)
    debugPrint("Profession", professionID, "Expansions found:", #expansions)

    for _, info in ipairs(expansions) do
        debugPrint("  ", info.professionName,
            info.skillLevel, info.maxSkillLevel)
    end

    local target = selectTargetExpansion(expansions)

    if not target then
        return
    end

    frame.Rank:SetText(target.professionName)

    self:UpdateStatusBar(
        frame,
        target.skillLevel,
        target.maxSkillLevel,
        target.skillModifier or 0
    )
end)

local eventFrame = CreateFrame("Frame")
local selectionPending = false

eventFrame:RegisterEvent("TRADE_SKILL_SHOW")
eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
eventFrame:RegisterEvent("TRADE_SKILL_CLOSE")

eventFrame:SetScript("OnEvent", function(self, event)
    if event == "TRADE_SKILL_SHOW" then
        local expansions = C_TradeSkillUI.GetChildProfessionInfos()
        local target = selectTargetExpansion(expansions)

        C_TradeSkillUI.SetProfessionChildSkillLineID(
            target.professionID
        )
    end
end)

hooksecurefunc(Professions, "ApplyfilterSet", function(filterSet)
    print("CP: ApplyfilterSet")

    if filterSet then
        DevTools_Dump(filterSet)
    else
        print("CP: No filter set")
    end
end)

print("|cffffd100ChronologicalProfessions|r loaded.")
