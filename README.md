# ConsumablesTimers

A compact timer and click-to-use window for **World of Warcraft: Forever**. Keep an eye on Well Fed, weapon enhancements, and any extra buffs you choose to track.

[Download](https://github.com/harsherwords/ConsumablesTimers/releases/latest) · [Install](#install) · [Track buffs](#track-buffs) · [On-Click Settings](#on-click-settings) · [Customize](#customize) · [Commands](#commands)

<p align="center">
  <img src="images/default-wellfed-oilmissing.png" alt="Timer window with Consumables and Personal sections, food and weapon counters, and a personal buff marked Missing" width="262">
</p>

## Install

1. Open the latest [GitHub Release](https://github.com/harsherwords/ConsumablesTimers/releases/latest) and download **`ConsumablesTimers.zip`** under **Assets**.
2. Extract the ZIP directly into your WoW Forever `Interface\AddOns` folder. The archive creates the `ConsumablesTimers` folder at this path.

   ```text
   World of Warcraft\_forever_\Interface\AddOns\ConsumablesTimers\ConsumablesTimers.toc
   ```

3. Launch Forever or type `/reload` if it is already open. Enter `/ct` to open settings.

Settings and tracked buffs are saved per character. If you’re upgrading from v1.5.10 or earlier, run `/ct importlegacy` on the character that should use the old account-wide profile. It replaces that character’s current settings and tracked buffs. Your existing per-spec **On-Click Settings** are kept.

## Track buffs

**Well Fed** and **Weapon Oil** are tracked by default under **Consumables**. Weapon Oil covers temporary enhancements such as oils, sharpening stones, and weightstones.

**Weapon Imbue** has its own timer for Warlock Firestones and Spellstones, Rogue poisons, and Shaman imbues. The row also appears for other classes when the game reports an imbue. Each weapon timer shows the longest remaining effect of its type across equipped weapons.

1. Open `/ct tracking` or choose **Tracking** in `/ct`.
2. Under **Active buffs to add**, choose a category and click the green checkmark next to a faded row. To add a buff by ID, enter its **aura spell ID** in **Add tracked buff**, choose a category, and click **Track** or press Enter. For example, Well-Rested is `429959`.
3. Use a tracked row’s dropdown to move it between **Consumables**, **Party & Raid**, and **Personal**. Each populated category gets its own section in the tracking list and timer window. Click **X** and confirm to remove a tracked buff. If it is still active, it returns to the faded list.

Each row shows the buff icon, spell name, and spell ID. **Config** returns to your previous settings tab.

**Seen Buffs** remembers beneficial auras observed on your character, even while the Tracking window is closed. Use the category dropdown and green checkmark to add a remembered buff after it expires. The list is saved per character and is available to both specialization profiles. Buffs already active or tracked in the selected profile appear in their respective sections.

### Specialization profiles

By default, both specs share the character’s tracking list. Enable **Track separately by specialization** in **Tracking profiles** to create independent Primary and Secondary profiles from the current shared list. Use the **Editing** dropdown to adjust either purchased spec. The main timer and warnings follow your active spec, including each profile’s tracked spells, categories, location filters, and default buff warning and instance settings.

Uncheck the option to use the shared list again. Re-enable it to resume your previously saved specialization profiles. **Reset spec profiles** replaces both spec profiles with fresh copies of the shared list after confirmation. Tracking slash commands use the active profile.

Use **Warn Missing** to choose which tracked buffs appear in the large warning. The controls for **Well Fed**, **Weapon Oil**, and **Weapon Imbue** (when available) are above the spell list. Each checkbox starts checked and takes effect when **Show large missing-buff warnings outside combat** is enabled in `/ct` → **General**.

Use each tracked spell’s **Show In** menu to choose **Everywhere**, **Any Instance**, or any combination of **Open World**, **Dungeons**, **Raid 10**, **Raid 20**, **Raid 40**, and **Other Instances**. Raid filters use the instance’s player cap. For example, show Minor Cleric’s Elixir (`1250922`) in **Dungeons** and Greater Mageblood Elixir (`1250948`) in all three raid sizes. The timer and missing-buff warning only appear in the selected locations. Clearing the last specific location returns that spell to **Everywhere**. **Well Fed** and **Weapon Oil** have their own **In Instance Only** checkboxes above the spell list.

Existing **Raids** selections carry over to all three raid sizes. Saved Battlegrounds, Arenas, and Scenarios selections carry over to **Other Instances**.

<img src="images/ct-tracking.png" alt="Tracked Spells window with the Show In menu open for Greater Mageblood Elixir. Raid 10, Raid 20, and Raid 40 are selected." width="840">

## On-Click Settings

In `/ct` → **On-Click Settings**, set **Food**, **Flask**, and **Weapon** for your Primary spec. The Secondary spec pickers appear after you purchase that spec. Choices are saved per character and switch with your active spec.

**Auto** picks the item in your bags with the highest **Required Level** you meet. Choose elixirs manually in **Flask / Elixir**, where **Auto** selects from flasks. Select **None** to disable a shortcut. The Weapon picker includes oils such as Lesser Mana Oil and Wizard Oil, sharpening stones, weightstones, and other temporary enhancements.

<img src="images/on-click-tab.png" alt="On-Click Settings with Auto food selection for the Primary spec and manually selected Spotted Yellowtail for the active Secondary spec. Both specs use Auto for Lesser Mana Oil." width="600">

Lock the timer window to use its icons outside combat.

| Icon | Click action | Bag count |
| --- | --- | --- |
| **Well Fed** | Use your chosen food. | Total items on the icon. |
| **Weapon Oil** | Left-click to apply to the main hand. Right-click to apply to the off hand. | Total remaining uses on the icon. Two oils with five charges each show **10**. |
| **Flask** | Use your chosen flask or elixir. Add its aura ID in **Tracking** for a buff countdown. | Total items in the row. |
| **Tracked buff** | Cast a known, non-passive helpful spell on yourself or use a matching bag item. Click **Magical Awareness** (`1297774`) to use the **Arcane Censer**, or **Well-Rested** (`429959`) to unroll your **Cozy Sleeping Bag**. | |

Bag items usually match by their on-use spell ID. The Cozy Sleeping Bag has a separate match because placing it casts **Unroll Bag**. Rest inside the bag to gain Well-Rested and start the timer.

Food and weapon counts are **green** at 21 or more, **yellow** at 2–20, and **red** at 0–1.

## Customize

Open `/ct` → **General** to adjust the timer window. Settings are grouped into Timer window, Visibility, Warnings, Window and buff labels, Timer and warning messages, and Text appearance.

- **Visibility** can be limited to out-of-combat play. You can also hide the default Well Fed, Weapon Oil, and Weapon Imbue rows or mute the addon independently in the world, dungeons, and raids.
- **Missing-buff warnings** can display a large message outside combat for buffs checked in **Tracking**. The timer rows still show **Missing** for all missing tracked buffs. Pick a swatch, use the color picker, or enter a hex code to change the timer text color.
- **Display text** lets you edit the title, labels, status and warning wording, and text appearance. Click **Apply text settings** to save.
- **Positioning** uses the padlock in the upper-right corner of the timer window. Unlock it to drag the timer or warning and lock it again to enable icon clicks.

<img src="images/main-ct-menu.png" alt="General settings with the On-Click Settings and Tracking tabs, visibility and position controls, and missing-text color swatches" width="600">

### During combat

Timers stay visible by default. When WoW restricts access to a timer, the row reads **In Combat**. Outside combat, restricted timer data reads **Unavailable**. If you try `/ct` or `/ct tracking` in combat, the addon shows an on-screen and chat warning asking you to leave combat.

<img src="images/consumables-in-combat.png" alt="Timer window showing In Combat on two restricted buff rows while the weapon enhancement countdown remains visible" width="297">

## Commands

| Command | Action |
| --- | --- |
| `/ct` or `/ct options` | Open settings. |
| `/ct tracking` | Open the tracked spells window. |
| `/ct add <spellID>` | Track a buff by its aura spell ID. |
| `/ct remove <spellID>` | Remove an added buff from the active tracking profile after confirmation. |
| `/ct label <spellID> <text>` | Rename an added buff. Use `wellfed` or `weapon` for the built-in labels. Omit the text to reset the label. |
| `/ct list` | List tracked buffs. |
| `/ct importlegacy` | Replace this character’s settings and tracked buffs with the old account-wide profile. |
| `/ct lock` or `/ct unlock` | Lock or unlock the timer and warning positions. |
| `/ct resetposition` | Restore the timer and warning positions. |
| `/ct help` | List commands in chat. |

See the [changelog](CHANGELOG.md) for version history.
