# Troubleshooting

**If an item is on your cursor or a transfer looks wrong**, use `/lsm stop`. Let the last request settle. Check the cursor and the actual bags before pressing either action again. Use the game’s bag controls to put down a held item safely. Avoid sorting, replacing bags or reloading during a transfer.

## Read the symptom

| What you see | What to do |
| --- | --- |
| No forge | Type `/loadsmith`, then `/lsm reset` to restore its position and size. If the game does not recognize either command, check the [folder layout and AddOns list](Installation.md). |
| **? WAIT** or **Bags unavailable** | Wait for inventory and item data to load. Move the pointer off the control and back to refresh. Check the game’s own bags first. |
| **Action paused** or **Cursor occupied** | Be alive and out of combat. Finish targeting any spell and put down held items. |
| **No compatible stacks** | Look for a stack with at least two items and a compatible empty slot. A lock, uncertain item details or a specialty restriction can rule out an apparent match. |
| **No safe merges** despite many singles | Only recorded splits can return to their original stack. Check for a full parent, moved items, a new bag or temporary locks. Hand-made singles are outside tracking. |
| **Inventory changed** | Stop looting or sorting and wait for bag updates. Compare the original stack and destination before starting again. |
| **Move refused**, **Timed out** or **Awaiting confirmation** | Check the cursor and both slots. After a refusal, the forge rechecks at the four-second deadline even if you keep the pointer still. If the item remains locked, wait for it to unlock. A fresh click starts a new attempt. |
| Free slots but ordinary loot will not fit | Check **GENERAL**. A specialized opening may be unusable for that item. Hover over Free 1 to see the next type of opening. |
| Fewer openings than presses | Check confirmed merges and remaining capacity. A parent can fill up or a transfer can be interrupted. Extra presses do not create a standing order. |
| Unexpected language | Enter `/loadsmith lang en` or `/loadsmith lang fr`. Reopen the Key Bindings panel if its labels are stale. The AddOns list stays in English. |

## When a count changes during a refresh

`/lsm status` only reports what it can see. If a bag briefly disappears, a lower count can recover once the original bag returns. Reading status leaves tracking intact.

If a new single appears before its item link loads, wait for the current transfer to finish. After four seconds, an unresolved transfer stops. Inspect the items before using manual bag controls. See [fixes and recovery](Field-notes.md).

## Report a reproducible issue

Search [existing issues](https://github.com/LML-Studio/LoadSmith/issues) for your symptom. Add new observations to the matching report or [open a new issue](https://github.com/LML-Studio/LoadSmith/issues/new) for a distinct problem.

Copy the outline below. Use generic item descriptions and approximate timing. A small example with quantities helps more than a full log.

```text
Addon version and Forever build
Client language and LoadSmith language
Input used (button, key or command)
Bag types, free general/specialized slots and stack sizes before
Steps, number of presses and approximate spacing
Any loot, sorting, bag change, combat or cursor activity
Expected free slots and item counts
Observed free slots, counts and exact LoadSmith message
Does it repeat? Any other inventory addons involved?
```

Keep reports public-safe. Omit character and account names, item identifiers tied to a character, local paths, SavedVariables, WTF files, logs and tokens. Crop screenshots to the forge and remove chat or identifying details.

[Home](Home.md) · [Controls](Controls.md) · [Inventory and queue](Inventory.md)
