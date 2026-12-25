# ChronologicalProfessions — Agent Instructions

## Project goal
A lightweight World of Warcraft Retail addon for players who level professions chronologically across expansions. The project originated from a large alt roster, so behavior should be consistent across characters.

## Development principles
- Keep it simple; avoid unnecessary abstractions, dependencies and global variables.
- Use English identifiers, comments and documentation.
- Discuss the approach before substantial changes; make small, independently testable changes and show the diff.
- Inspect the actual repository before editing. This document describes intended behavior and historical findings, not a guarantee of the current implementation.
- Verify WoW API signatures against the relevant Retail client and Blizzard UI source. The last discussed TOC interface was 120107; check the actual TOC and client before assuming it is current.
- Prefer documented APIs and secure post-hooks. Do not replace Blizzard functions or manipulate internal UI state without explicit discussion.
- Do not claim in-game testing or absence of taint unless the user has actually tested it.
- Do not commit or push changes without user approval.

## Required behavior
### Profession Book (K)
Show the oldest learned expansion that is not fully leveled, including its name, skill progress and applicable modifier. When an expansion reaches maximum skill, select the next eligible expansion. If all learned expansions are complete, fall back to the newest learned expansion. If skipMaxed is false, always select the oldest learned expansion. Leave unsupported professions unchanged.

### Crafting windows and gathering journals
Automatically select the same target expansion when opening a profession window. Preserve manual selection until the window is closed and reopened. Share the target-selection logic with the Profession Book. Handle Cooking and Fishing as well as primary professions; do not assume the general skill-line API includes secondary professions. Verify expansion ordering and IDs rather than assuming they are guaranteed.

## Important historical findings
- The Profession Book uses a secure post-hook on ProfessionsBookFrame.FormatProfession and updates the displayed rank and status bar. Preserve the working implementation unless a change is necessary.
- Earlier crafting-window implementations triggered the internal Professions.SelectSkillLine event or called ProfessionsFrame:SetProfessionInfo directly. Both caused intermittent taint that blocked UseContainerItem (including Hearthstone and food). Avoid reintroducing these paths.
- An A-B-A test strongly implicated the old automatic selection code: disabling it stopped observed failures, and re-enabling it immediately reproduced the failure.
- The better-tested approach uses C_TradeSkillUI.SetProfessionChildSkillLineID(target.professionID) directly during TRADE_SKILL_SHOW, without a timer or internal event. No taint was observed in subsequent tests, but this is not proof of universal taint safety.
- Known limitation: after a fresh character login, profession skill values may be unavailable (0/0) until a profession window has been opened. The Profession Book can initially show Blizzard's default expansion.
- Known limitation: the first crafting window in a UI session may show the newest expansion because Blizzard's SetDefaultFilters/ApplyfilterSet initialization overwrites the early selection. Subsequent openings, including other professions, worked in testing.
- Do not solve these limitations by silently opening hidden profession windows, intercepting user input, replacing Blizzard functions or manipulating internal filter tables. Automatic preloading is explicitly out of scope for now.

## Next milestone: settings and Cooking hotkey
Inspect the repository to determine which steps are already implemented. Proposed next steps:
1. Split the existing Lua code into Settings.lua, Professions.lua and eventually Keybindings.lua. Keep the refactor small and preserve behavior. Use the shared private addon namespace (`local addonName, addon = ...`) and explicit TOC load order.
2. Add account-wide SavedVariables (`ChronologicalProfessionsDB`) initialized on the addon's ADDON_LOADED event. Preserve stored false values and avoid reading the database before initialization.
3. Add native Blizzard AddOn Settings UI with only the following options:
   - Skip completed expansions (default true; existing skipMaxed logic).
   - Enable Cooking hotkey (default false).
   - Cooking hotkey (suggested default ALT-C, configurable by the player).
4. Implement the optional Cooking binding without requiring an action bar slot. The user verified that SetBindingSpell("ALT-C", "Cooking") works manually. Prefer investigating SetOverrideBindingSpell with a dedicated owner frame so permanent player bindings are not modified. Verify current API and localization behavior before implementation.
5. Check existing normal and override bindings, do not silently override another action, clear only bindings owned by this addon, handle key changes and disabling, and respect combat lockdown (defer changes until safe if necessary). Handle characters without Cooking gracefully.
6. Update README with actual behavior and known limitations. Keep manual Git installation instructions until distribution changes.

Proposed defaults (not necessarily implemented yet):
```lua
local defaults = {
    skipMaxed = true,
    cookingHotkeyEnabled = false,
    cookingHotkey = "ALT-C"
}
```
No preload setting or hidden-frame initialization in this milestone.

## Manual regression testing
The user tests changes in the Retail client. Use /reload between isolated experiments as appropriate.
- Test fresh login and reload separately, first and subsequent profession windows, switching professions, and manual expansion selection.
- Test primary professions, Cooking, Fishing and unsupported professions.
- Test incomplete oldest expansion, completed oldest expansion, all expansions complete, and skipMaxed=false.
- Verify settings persist across reload and character changes, including false values.
- Test hotkey enable/disable, reassignment, existing bindings, combat lockdown and characters without Cooking.
- Bread regression test: after opening and closing Cooking, Mining and Jewelcrafting windows, use bread or another usable bag item. Check that UseContainerItem is not blocked. Repeat because the historical failure was intermittent. Hearthstone is another test but has a cooldown.
- If taint occurs, capture Logs/taint.log before reload and verify /dump GetCVar("taintLog") returns "2" when detailed logging is intended. Logs may be delayed or reset; other addons may alter the CVar. Attribution alone does not identify the original taint source.

## References
- Blizzard UI source: https://github.com/Gethe/wow-ui-source (select a matching client revision where possible).
- Warcraft Wiki API documentation: https://warcraft.wiki.gg/
- Related historical initialization issue: https://github.com/Stanzilla/WoWUIBugs/issues/424 (verify details before relying on any workaround).
