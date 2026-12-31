# Changelog

## 1.7.0-beta.2

- Add a persistent per-character **Seen Buffs** list for remembering beneficial auras after they expire and adding them to tracking profiles.

## 1.7.0-beta.1

- Add optional per-specialization tracking profiles copied from the shared list on first use. Switching back to shared tracking retains both spec profiles.
- Add confirmation dialogs for profile resets, removing tracked spells, and importing old settings.
- Organize the Tracking, General, and On-Click Settings windows into sections, with category-grouped tracker rows and a profile selector.

## 1.6.2

- Split the Tracking menu’s raid filter into **Raid 10**, **Raid 20**, and **Raid 40**. Existing raid selections carry over to all three sizes.
- Group Battlegrounds, Arenas, and Scenarios under **Other Instances**.

## 1.6.1

- Choose where each tracked spell appears from its **Show In** menu in Tracking. Select several locations for the same spell to control its timer and warning.
- Use Primary and Secondary spec selections for Food, Flask / Elixir, and Weapon shortcuts across locations.

## 1.6.0

- Add optional per-spec consumable choices for dungeons, raids, PvP instances, and scenarios. Each shortcut can use its default choice or an instance-specific one.
- Make elixirs available as manual choices in the Flask / Elixir picker.

## 1.5.11

- Save settings and tracked buffs per character. Use `/ct importlegacy` on a character to restore the old account-wide profile there.

## 1.5.10

- Add separate **In Instance Only** options for the default **Well Fed** and **Weapon Oil** trackers.

## 1.5.9

- Add **In Instance Only** to tracked spells. Selected spells show timers and missing-buff warnings inside instances.

## 1.5.8

- Click the tracked **Well-Rested** icon to unroll your **Cozy Sleeping Bag**. The countdown starts when resting in the bag grants the buff.

## 1.5.7

- Let tracked buff icons use bag items with a matching on-use spell ID, including Arcane Censer for Magical Awareness.

## 1.5.6

- Add a **Warn Missing** checkbox in **Tracking** for each tracked spell and built-in buff. The large out-of-combat warning includes the buffs you select.

## 1.5.5

- Track weapon imbues independently of oils and other temporary weapon enhancements. The new row appears by default for Warlocks, Rogues, and Shamans and is also enabled when the game reports an imbue on another class.
- Show the active Firestone or Spellstone name when buff names are enabled.

## 1.5.4

- Add a **Tracking** tab in `/ct` and a **Config** button in the tracking window for switching between them.

## 1.5.3

- Show total remaining weapon enhancement uses across bag items in the timer window and Weapon picker.

## 1.5.2

- Show a color-coded bag count on the Weapon Oil icon for the selected weapon enhancement.

## 1.5.1

- Detect Lesser Mana Oil and other weapon enhancements that Forever classifies as trade goods or generic consumables.
- Default the Weapon shortcut to **Auto** for specs with no saved choice.

## 1.5.0

- Add per-spec weapon enhancements to **On-Click Settings**, with main-hand and off-hand clicks on the weapon timer icon.
- Default food and flask shortcuts to the highest usable Required Level in the bags and update the selection as inventory changes.

## 1.4.0

- Group timers into Consumables, Party & Raid, and Personal, with a category dropdown in `/ct tracking`.
- Add an option to hide the default Well Fed and Weapon Oil trackers.
- Add a per-character, per-spec **On-Click Settings** tab for food and flasks. Show food counts on the icon and allow direct clicks on supported items and helpful spells outside combat.

## 1.3.0

- Show currently active buffs as faded rows in `/ct tracking` and add them with a green checkmark.

## 1.2.3

- Show **In Combat** on timers whose data is restricted during combat, with customizable wording under **Display text**.

## 1.2.2

- Show the spell name between its icon and ID in `/ct tracking`.
- Show an on-screen and chat warning when `/ct` or `/ct tracking` is used in combat.

## 1.2.1

- Show buff icons beside spell IDs in the `/ct tracking` window.

## 1.2.0

- Add `/ct tracking` to list, add, and remove extra tracked spell IDs in one window.

## 1.1.0

- Show missing timer text in red by default, with preset color swatches, a color picker, and a hex field.
- Add a padlock to the timer window to lock or unlock the timer and warning positions outside combat.

## 1.0.0

- Add countdowns for Well Fed and temporary weapon effects, plus custom buff tracking by spell ID.
- Add optional missing-buff warnings and controls for combat, world, dungeon, and raid visibility.
- Add customizable display text and draggable timer and warning positions.
