# Troubleshooting

**If an item is on your cursor or a transfer looks wrong**, use `/fb stop`. Let the last request settle. Check the cursor and the actual bags before pressing either action again. Use the game’s bag controls to put down a held item safely. Avoid sorting, replacing bags or reloading during a transfer.

## Read the symptom

| What you see | What to do |
| --- | --- |
| No forge | Type `/loadsmith`, then `/fb reset` to restore its position and size. If the game does not recognize either command, check the [folder layout and AddOns list](Installation.md). |
| **? WAIT** or **Bags unavailable** | Wait for inventory and item data to load. Move the pointer off the control and back to refresh. Check the game’s own bags first. |
| **Action paused** or **Cursor occupied** | Be alive and out of combat. Finish targeting any spell and put down held items. |
| **No compatible stacks** | Look for a stack with at least two items and a compatible empty slot. A lock, uncertain item details or a specialty restriction can rule out an apparent match. |
| **No safe merges** despite many singles | Only recorded splits can return to their original stack. Check for a full parent, moved items, a new bag or temporary locks. Hand-made singles are outside tracking. |
| **Inventory changed** | Stop looting or sorting and wait for bag updates. Compare the original stack and destination before starting again. |
| **Move refused**, **Timed out** or **Awaiting confirmation** | Check your cursor and bags first. Allow at least four seconds from the attempted move. Once locks clear, move the pointer off the button and back to refresh the tooltip. If the game still refuses, use manual bag controls. |
| Free slots but ordinary loot will not fit | Check **GENERAL**. A specialized opening may be unusable for that item. Hover over Free 1 to see the next type of opening. |
| Fewer openings than presses | Check confirmed merges and remaining capacity. A parent can fill up or a transfer can be interrupted. Extra presses do not create a standing order. |
| Unexpected language | Enter `/loadsmith lang en` or `/loadsmith lang fr`. Reopen the Key Bindings panel if its labels are stale. The AddOns list stays in English. |

## Before using status

Wait for your bags to stabilize. **`/fb status` can discard a tracking record** when a temporarily unavailable bag reports zero slots. Hovering the forge previews the current reading without pruning records. A late split or a missing item link during confirmation can also leave a real single without a usable record. If that happens, merge it manually after you verify the items.

These timing cases come from offline simulations. Their frequency in Forever is unknown. Check [open reports](https://github.com/LML-Studio/Loadsmith/issues) for current findings.

## Report a reproducible issue

Search [existing issues](https://github.com/LML-Studio/Loadsmith/issues) for your symptom. Add new observations to the matching report or [open a new issue](https://github.com/LML-Studio/Loadsmith/issues/new) for a distinct problem.

Copy the outline below. Use generic item descriptions and approximate timing. A small example with quantities helps more than a full log.

```text
Addon version and Forever build
Client language and Loadsmith language
Input used (button, key or command)
Bag types, free general/specialized slots and stack sizes before
Steps, number of presses and approximate spacing
Any loot, sorting, bag change, combat or cursor activity
Expected free slots and item counts
Observed free slots, counts and exact Loadsmith message
Does it repeat? Any other inventory addons involved?
```

Keep reports public-safe. Omit character and account names, item identifiers tied to a character, local paths, SavedVariables, WTF files, logs and tokens. Crop screenshots to the forge and remove chat or identifying details.

[Home](Home.md) · [Controls](Controls.md) · [Inventory and queue](Inventory.md)
