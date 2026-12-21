# Controls and display

Open the forge with **`/loadsmith`** or **`/lsm`**. Both prefixes accept English and French commands in either display language. Update any saved macros to use one of these two prefixes.

## Read the forge

| Indicator | Meaning |
| --- | --- |
| Ivory number | Total empty slots across the backpack and equipped bags. Hover for total capacity and the general count. |
| Turquoise **FREE** | At least one measured slot is empty. The counterweight drops one link for each of the first three openings. Use the number above three. |
| Smaller **GENERAL** count | Appears when some openings are specialized. This is the count of ordinary empty slots. |
| Amber **0 FULL** and flame | All measured slots are occupied. An existing stack may still accept more items. |
| Twelve marks around the dial | Approximate fraction of capacity occupied. Each mark represents one twelfth. |
| **? WAIT** | A reliable reading is unavailable. Check the bags before trying another move. |
| Lock on a tool | Hover to inspect the current blocker or forecast. |

Hover over **Fill** for its estimated reach and **Free 1** for the next slot type and current merge capacity. Forecasts can change after each transfer. In compact mode **+1** is the same release action.

## Move, fold and bind

- **Drag the center number** to move the forge. Left-click the number to fold or expand it. Right-click the number to hide it.
- **Choose two unused keys** in the game’s Key Bindings under **LoadSmith**. Look for **Fill bags** and **Free one slot** or **Remplir les sacs** and **Libérer une place**. Neither action sets a default key.
- Numpad operator hints use short names. For example, `C-S-ALT-NUM*` means Ctrl + Shift + Alt + numpad multiply. This only changes the label. For an unusually long key name, check Key Bindings directly. Reopen that panel if it still shows the previous language.

## Commands

| English | Français | Effect |
| --- | --- | --- |
| `/lsm fill` | `/lsm remplir` | Start filling compatible slots. |
| `/lsm free` | `/lsm libérer` | Request one merge. Repeat to queue more. |
| `/lsm stop` | `/lsm stop` | Cancel further moves after the current one. |
| `/lsm status` | `/lsm état` | Read bag sizes, current free space and visible tracked singles, or queue progress. The query keeps saved tracking intact. |
| `/lsm compact` | `/lsm compact` | Toggle size and show the forge. |
| `/lsm hide` | `/lsm cacher` | Hide the forge. |
| `/lsm show` | `/lsm afficher` | Reopen at the saved position and size. |
| `/lsm reset` | `/lsm recentrer` | Restore the default position and full size. Keeps tracking and language. |
| `/lsm motion` | `/lsm mouvement` | Toggle reduced effects. The game’s reduced-motion preference can also suppress confirmation effects. |
| `/lsm lang` | `/lsm langue` | Report the current language. Add `en` or `fr` to select it for this character. |
| `/lsm help` | `/lsm aide` | Print a short command summary. |

`liberer` and `etat` work without accents. The AddOns list description stays in English.

## While work is in progress

The **left tool becomes Stop** during a run. The Fill key and `/lsm fill` stay Fill commands and will report that work is underway. To interrupt Fill for loot, press **Free 1**. The current split may finish before the first merge.

During a release run, **QUEUE 3** includes the release already underway. The hover text can therefore show **1 in progress · 2 waiting**. The center number changes as moves are confirmed.

**Hiding leaves the queue running.** Use Stop to cancel pending work. When idle, the transfer engine sleeps. The visible forge refreshes on events and interaction. Hiding it turns off its display updates. There is no minimap button.

[Home](Home.md) · [Inventory and queue](Inventory.md) · [Troubleshooting](Troubleshooting.md)
