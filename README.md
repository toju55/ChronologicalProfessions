# ChronologicalProfessions

A lightweight World of Warcraft Retail addon that helps you level your professions in chronological expansion order, from Classic to the latest expansion you have learned.

## Motivation

By default, World of Warcraft prioritizes the newest learned profession expansion. ChronologicalProfessions is designed for players who prefer to complete older profession expansions before moving on to newer ones.

## Features

### Profession Book

- Displays the oldest learned expansion that has not yet reached its maximum skill level.
- Updates the expansion name, skill level and progress bar in the existing Blizzard Profession Book (`K`).
- Moves on to the next learned expansion once the current one is maxed out.
- Falls back to the newest learned expansion when all learned expansions are maxed out.

### Crafting Window

- Automatically selects the oldest learned, non-maxed expansion when opening a profession window, subject to the limitation below.
- Preserves manual expansion selection while the window remains open.
- Reuses the default Blizzard interface without adding custom windows.

### Supported Professions

Designed for primary professions, including gathering professions, as well as Cooking and Fishing. Archaeology is left unchanged.

## Installation

1. Download or clone this repository.
2. Place the `ChronologicalProfessions` folder in your WoW Retail addon directory:

   ```text
   World of Warcraft/_retail_/Interface/AddOns/ChronologicalProfessions/
   ```

3. Make sure the `.toc` and `.lua` files are directly inside that folder.
4. Enable ChronologicalProfessions in the in-game AddOns menu.
5. Log in or reload the UI using `/reload`.

## Configuration

Click the minimap hourglass to open the settings window directly, or choose **Options → AddOns → ChronologicalProfessions → Open settings**. Changes are saved account-wide. Close the window with **Esc** or **X**.

Drag the hourglass around the minimap to reposition it. Its position is saved account-wide unless a minimap button manager controls it.

### Skip completed expansions

| Value | Behavior |
| --- | --- |
| Enabled (default) | Select the oldest unfinished expansion, or the newest learned expansion if all are complete. |
| Disabled | Select the oldest learned expansion, even if it is already maxed out. |

Reopen the profession window to apply the change.

### Cooking hotkey

Select **Enable Cooking hotkey** to open Cooking without an action bar slot. This option is off by default. Click the key button and press a keyboard shortcut (default `ALT-C`), or press **Esc** to cancel. If the key is already bound on this character, the previous selection is kept.

The shortcut is saved account-wide. The addon applies a temporary binding only on characters with Cooking and a free key. Disabling the option removes the binding and keeps your saved shortcut. Binding changes during combat take effect after combat ends.

## Known Limitations

- **Profession data initialization:** After a fresh character login, the Profession Book may initially display Blizzard's default profession information. Opening a profession window initializes the data needed by the addon.
- **First crafting window:** The first crafting window opened after login or a UI reload may display the newest expansion because Blizzard initializes its default filters. Closing and reopening the window resolves this. Subsequent profession windows should select the intended expansion automatically.

The addon deliberately avoids more invasive UI modifications to work around these limitations, reducing the risk of UI taint and blocked actions.

## Compatibility

- World of Warcraft Retail
- Initial development and testing: interface version `120107`
- No third-party addon dependencies

This is an early development version. Compatibility with all professions, client versions and other addons has not been exhaustively tested.

## Feedback and Bug Reports

Please use GitHub Issues to report bugs or suggest improvements. When reporting an issue, include the WoW client version, affected profession, steps to reproduce the issue and any relevant Lua errors or taint log entries.

## License

MIT License.
