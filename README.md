<img src="docs/images/lockup.png" alt="Warplate of Burden — Loadsmith" width="820">

Fill your bags for [Warplate of Burden’s +10 Strength condition](https://foreverchanges.pro/item/278452/warplate-of-burden). **Free one slot per press** when loot drops.

<a href="https://github.com/LML-Studio/Loadsmith/releases/download/v2.0.1/Loadsmith-2.0.1.zip"><img alt="Download the installable Loadsmith 2.0.1 ZIP for WoW Forever" src="docs/images/download.png" width="340" align="middle"></a>   <a href="https://github.com/LML-Studio/Loadsmith/releases/download/v2.0.1/Loadsmith-2.0.1.zip"><b>WoW Forever · 1.15 MiB</b></a>  ·  <a href="https://github.com/LML-Studio/Loadsmith/releases/tag/v2.0.1">Release notes</a>

1. **Install** with WoW closed. Extract the ZIP into `_forever_/Interface/AddOns/`. Check that **`_forever_/Interface/AddOns/FullBags/FullBags.toc`** exists.
2. **Open** Forever, enable **Warplate of Burden — Loadsmith** and type **`/loadsmith`**. Leave combat and empty your cursor.
3. **Fill** with `/fb fill` to split eligible stacks. **Free 1** with `/fb free` to return a tracked single to its original stack. Press three times for up to three slots. Each opening stays free until you use it or request Fill again.

<a href="https://github.com/LML-Studio/Loadsmith/wiki/Validation"><img src="docs/images/build.png" alt="Forever 1.60.1.71542 · build checks and limits" width="210"></a> <a href="https://github.com/LML-Studio/Loadsmith/wiki"><img src="docs/images/guide.png" alt="Player wiki" width="132"></a> <a href="https://github.com/LML-Studio/Loadsmith/issues"><img src="docs/images/issues.png" alt="Known issues" width="150"></a>

**Developer** · Mini II - Forever - PvE  •  **Standalone** · English and French  •  **Interface** · 16001

<details>
<summary><b>Before installing</b> · Check the ZIP, update safely or review the code with AI</summary>

Choose the named **Loadsmith-2.0.1.zip** asset on the [release page](https://github.com/LML-Studio/Loadsmith/releases/tag/v2.0.1). GitHub’s generated source archives add a wrapper folder. The installable ZIP contains 27 files under `FullBags/`. No executable installer is required.

In PowerShell, in the folder containing the download, run

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Loadsmith-2.0.1.zip
```

Expected SHA-256

```text
ab638969b22030fe4a6bd5fb4ce0411cd39bed80de30f640fea4bc30e1c8573f
```

A match checks the bytes against this release. Trust in the publisher and review of the code are separate decisions. If it differs, stop and check the version and source. For an AI review, share only the public addon source. Keep saves, logs and credentials private. Ask for a read-only inspection without running code. AI cannot certify safety. [Review prompt and warning signs](docs/Review.md)

Updating? Back up the old `FullBags` folder outside AddOns, then replace it with the clean folder from the ZIP. Preserve your character settings. [Installation, upgrades and removal](https://github.com/LML-Studio/Loadsmith/wiki/Installation)

</details>

![Simulated English forge. Three presses queue three merges. The dial advances from full to three free slots, then Fill returns it to zero.](docs/images/Loadsmith.gif)

*English simulation of the addon's Lua and artwork. Three quick presses, three confirmed openings, then a new Fill request.* [Open GIF](docs/images/Loadsmith.gif) · [View a still](docs/images/anatomy.png)

## Make room before you loot

When you play with **Warplate of Burden**, splitting a pile of food into singles can fill the last few empty spaces. Loadsmith handles the repetition. It remembers which singles it made, so you can reclaim space without sweeping up stacks you separated yourself.

The dial counts **empty slots**. A flame at **0 FULL** means every measured slot in your backpack and equipped bags is occupied. Loadsmith does not inspect your chest piece or verify a Strength bonus. A partly filled stack might still accept loot even when no empty slot remains.

![English Loadsmith simulation with Fill and Free 1. Three slots are free but only one is general. The compact forge below is full.](docs/images/anatomy.png)

| What you see | What to do |
|---|---|
| **3 FREE · 1 GENERAL** | One slot takes ordinary loot. Two need compatible items. Hover over Free 1 for the next slot type. |
| **QUEUE 3** | One merge can be in flight while the others wait. Wait for the dial to change. |
| **STOP** | Cancel the remaining work. A move already sent can still finish. |
| **? / WAIT** or a lock | Let the bags settle, check the cursor and hover over the control for an explanation. |
| **0 FULL** | Use Free 1 as needed. The addon leaves openings alone until you request Fill again. |

### A first run with four pieces of food

Start with three empty general slots, no empty special slots and one eligible stack of four. Leave a manually separated item elsewhere as a check.

| Your action | Original stack | Tracked singles | Free slots |
|---|---:|---:|---:|
| Start | 4 | 0 | 3 |
| Fill once and wait | 1 | 3 | 0 |
| Free 1 once and wait | 2 | 2 | 1 |
| Free 1 twice and wait | 4 | 0 | 3 |

The four pieces stay in your bags. The manual single stays separate. If you pick up loot or sort bags mid-transfer, the outcome can change. [How tracking works](https://github.com/LML-Studio/Loadsmith/wiki/Inventory)

## Controls

Bind **Fill bags** and **Free one slot** in the game’s keybinding menu under **Warplate of Burden — Loadsmith**. Neither action claims a default key. Click the dial to fold, drag it to move, or right-click to hide. Use `/loadsmith` to reopen. There is no minimap button.

| Action | English | Français |
|---|---|---|
| Fill compatible slots | `/fb fill` | `/fb remplir` |
| Free one tracked slot | `/fb free` | `/fb libérer` |
| Inspect capacity or queue | `/fb status` | `/fb état` |
| Cancel the queue | `/fb stop` | `/fb stop` |
| Switch language for this character | `/loadsmith lang en` | `/loadsmith lang fr` |

<details>
<summary><b>Display, motion and command aliases</b></summary>

- `/fb compact` toggles scale. `/fb hide` and `/fb show` also accept `cacher` and `afficher`.
- `/fb reset` or `/fb recentrer` restores the initial position and size. It retains tracked items.
- `/fb motion` or `/fb mouvement` toggles reduced motion. The number and queue remain visible.
- `/fb help` or `/fb aide` lists commands. Use `/fb`, `/fullbags` or `/loadsmith` interchangeably. The forms `liberer` and `etat` work too.
- English is the default even on a French client. `/loadsmith lang` shows your current choice. Both sets of commands work in either language.

</details>

## When a move stops

**Check your cursor and actual bags before trying again.** A lock, a combat transition, a timeout, unavailable item information or an unexpected inventory change can stop a sequence. The bank is out of scope. A newly visible slot may be specialized. A moved, consumed or unconfirmed single can require manual restacking.

<details>
<summary><b>Fill left open slots</b></summary>

Hover over Fill for the current estimate. The planner prefers food and drink, can use other eligible items, preserves at least one item per source and matches specialty bags to compatible stacks. If there is no safe pair, it stops.

</details>

<details>
<summary><b>Free 1 is unavailable or the display looks stale</b></summary>

Free 1 needs a tracked single, an unchanged original stack and room for the item. Sorting and bag swaps can invalidate tracking. Let bag data settle before using status. After a refused move, wait at least four seconds, check the cursor and move the pointer away and back to refresh the tooltip. [Troubleshooting](https://github.com/LML-Studio/Loadsmith/wiki/Troubleshooting) · [Open reports](https://github.com/LML-Studio/Loadsmith/issues)

</details>

<details>
<summary><b>What runs while I play?</b></summary>

Inventory events refresh the display. The transfer loop runs only for an explicit request. Short effects and deferred repaints release their update handler when settled. Hiding removes the forge's mouse targets and visual updates. Use Stop to cancel outstanding work. Per-character preferences and confirmed marks survive reloads. Queued moves do not resume after a reload.

</details>

[Browse the guide in this repository](docs/guide/Home.md) · [Safe review checklist](docs/Review.md)

## Inside the forge

[**Engineering review #5**](https://github.com/LML-Studio/Loadsmith/pull/5) follows three presses through the queue with a measured timeline, source diagrams and repeatable Lua tests. The new cases passed ten controls and reproduced four defects in simulation. [Workarounds and proposed features](https://github.com/LML-Studio/Loadsmith/wiki/Field-notes)

| Tracking | Controls |
|---|---|
| [#1 · Status can forget a split while a bag reloads](https://github.com/LML-Studio/Loadsmith/issues/1) | [#3 · A refused drop can leave Fill looking locked](https://github.com/LML-Studio/Loadsmith/issues/3) |
| [#2 · A delayed link can leave a single untracked](https://github.com/LML-Studio/Loadsmith/issues/2) | [#4 · Long shortcuts can lose their hint](https://github.com/LML-Studio/Loadsmith/issues/4) |

[Inventory engine](FullBags/FullBags.lua) · [HUD and input](FullBags/Forge.lua) · [Keybindings](FullBags/Bindings.xml) · [Compatibility and validation](https://github.com/LML-Studio/Loadsmith/wiki/Validation)

**2.0.1** targets WoW Forever. The package was checked against build **1.60.1.71542**. The release checks passed 50 inventory scenarios and 51 interface checks in simulation. An earlier player report covers the basic 1.0 version only. Native 2.0.1 timing, restrictions, appearance and persistence still need playtesting.

The bundled fonts retain their SIL Open Font Licenses. [Barlow Condensed](FullBags/Media/BarlowCondensed-OFL.txt) · [Cinzel Decorative](FullBags/Media/CinzelDecorative-OFL.txt)

[Download the installable ZIP](https://github.com/LML-Studio/Loadsmith/releases/download/v2.0.1/Loadsmith-2.0.1.zip) · [Player guide](https://github.com/LML-Studio/Loadsmith/wiki) · [Report a problem](https://github.com/LML-Studio/Loadsmith/issues/new)
