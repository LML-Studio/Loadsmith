<img src="docs/images/lockup.png" alt="LoadSmith" width="820">

Fill your bags for [Warplate of Burden’s +10 Strength condition](https://foreverchanges.pro/item/278452/warplate-of-burden). **Free one slot per press** when loot drops.

<a href="https://github.com/LML-Studio/LoadSmith/releases/download/v3.0.0/LoadSmith-3.0.0.zip"><img alt="Download the installable LoadSmith 3.0.0 ZIP for WoW Forever" src="docs/images/download-v3.0.0.png" width="340" align="middle"></a>   <a href="https://github.com/LML-Studio/LoadSmith/releases/download/v3.0.0/LoadSmith-3.0.0.zip"><b>WoW Forever · 1.15 MiB</b></a>  ·  <a href="https://github.com/LML-Studio/LoadSmith/releases/tag/v3.0.0">Release notes</a>

1. **Install** with WoW closed. Extract the ZIP into `_forever_/Interface/AddOns/`. Check for **`LoadSmith/LoadSmith.toc`**. [Upgrading from an earlier version?](docs/guide/Installation.md#upgrading-to-loadsmith-3)
2. **Open** Forever, enable **LoadSmith** and type **`/loadsmith`** or **`/lsm`**. Leave combat and empty your cursor.
3. **Fill** with `/lsm fill` to split eligible stacks. **Free 1** with `/lsm free` to return a tracked single to its original stack. Press three times for up to three slots. Each opening stays free until you use it or request Fill again.

<a href="https://github.com/LML-Studio/LoadSmith/wiki/Validation"><img src="docs/images/build.png" alt="Forever 1.60.1.71542 · build checks and limits" width="210"></a> <a href="https://github.com/LML-Studio/LoadSmith/wiki"><img src="docs/images/guide.png" alt="Player wiki" width="132"></a> <a href="https://github.com/LML-Studio/LoadSmith/issues"><img src="docs/images/issues.png" alt="Known issues" width="150"></a>

**Developer** · Mini II - Forever - PvE  •  **Standalone** · English and French  •  **Interface** · 16001

<details>
<summary><b>Before installing</b> · Check the ZIP, update safely or review the code with AI</summary>

Choose the named **LoadSmith-3.0.0.zip** asset on the [release page](https://github.com/LML-Studio/LoadSmith/releases/tag/v3.0.0). GitHub’s generated source archives add a wrapper folder. The installable ZIP contains 27 files under `LoadSmith/`. No executable installer is required.

In PowerShell, in the folder containing the download, run

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\LoadSmith-3.0.0.zip
```

Expected SHA-256

```text
f53785fda22ffe6b454b35b84523facba3d66bb7ea8ae24f1f4768cd74be651d
```

A match checks the bytes against this release. Trust in the publisher and review of the code are separate decisions. If it differs, stop and check the version and source. For an AI review, share only the public addon source. Keep saves, logs and credentials private. Ask for a read-only inspection without running code. AI cannot certify safety. [Review prompt and warning signs](docs/Review.md)

Before switching from an earlier major version, finish any merges you need and note your keybindings. The folder, settings and binding IDs have changed. [Upgrade steps and rollback](docs/guide/Installation.md#upgrading-to-loadsmith-3)

</details>

## Forge preview

**[Explore the pull request](https://github.com/LML-Studio/Loadsmith/pull/6) · [Player guide](https://github.com/LML-Studio/Loadsmith/wiki/Forge-preview) · [How it works](docs/Forge-engineering.md)**

The tools tuck against the armor until you move the pointer over it. At zero measured openings, fire rolls across the shoulders. Free a slot and the dial cools to turquoise. These changes are available on the review branch. The **3.0.0 download above** keeps the original controls and artwork.

<a href="docs/images/forge/preview.gif"><img src="docs/images/forge/preview.gif" alt="Animated simulation. The full forge lights up, both tools unfold on hover, a release opens one slot and Fill returns the count to zero." width="520"></a>

*Eight-second simulation with the addon's Lua and art.* [Compact](docs/images/forge/compact.gif) · [Français](docs/images/forge/fr.gif) · [Français compact](docs/images/forge/compact-fr.gif) · [Still image](docs/images/forge/open.png)

| Want to… | In the preview |
| --- | --- |
| Use cloth before food | **Shift-click the dial** and choose Cloth. Press Fill when ready. Auto restores food and drink first. |
| Pick up one drop | **Click Free 1** as usual. Only a tracked single can move. Three presses can request three openings. |
| Consolidate partial stacks | **Shift-click Free 1** to use Stack All. This includes items you split by hand. A partial transfer can fill a stack without opening a slot. |

<details>
<summary><b>See the two Shift gestures</b> · item selection and Stack All</summary>

<img src="docs/images/forge/picker.png" width="410" alt="Split First, with Cloth selected and fifteen spare units"> <img src="docs/images/forge/stack.png" width="410" alt="Stack All with the warning that manually separated items are included">

*Simulated screens. The picker uses placeholder icons.* The two cloth stacks hold 12 and 5. Keeping one in each leaves **15** units available to split. The picker remembers the choice for this character. Select **Auto** to clear it.

</details>

<details>
<summary><b>Watch the released 3.0.0 controls</b> · three quick presses, then Fill</summary>

![Simulated English forge. Three presses queue three merges. The dial advances from full to three free slots, then Fill returns it to zero.](docs/images/LoadSmith.gif)

*English simulation of the addon's Lua and artwork. Three quick presses, three confirmed openings, then a new Fill request.* [Open GIF](docs/images/LoadSmith.gif) · [View a still](docs/images/anatomy.png)

</details>

## Make room before you loot

When you play with **Warplate of Burden**, splitting a pile of food into singles can fill the last few empty spaces. LoadSmith handles the repetition. It remembers which singles it made, so you can reclaim space without sweeping up stacks you separated yourself.

The dial counts **empty slots**. A flame at **0 FULL** means every measured slot in your backpack and equipped bags is occupied. LoadSmith does not inspect your chest piece or verify a Strength bonus. A partly filled stack might still accept loot even when no empty slot remains.

![English LoadSmith simulation with Fill and Free 1. Three slots are free but only one is general. The compact forge below is full.](docs/images/anatomy.png)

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

The four pieces stay in your bags. The manual single stays separate. If you pick up loot or sort bags mid-transfer, the outcome can change. [How tracking works](https://github.com/LML-Studio/LoadSmith/wiki/Inventory)

## Controls in the 3.0.0 download

Bind **Fill bags** and **Free one slot** in the game’s keybinding menu under **LoadSmith**. Neither action claims a default key. Click the dial to fold, drag it to move, or right-click to hide. Use `/loadsmith` to reopen. There is no minimap button.

| Action | English | Français |
|---|---|---|
| Fill compatible slots | `/lsm fill` | `/lsm remplir` |
| Free one tracked slot | `/lsm free` | `/lsm libérer` |
| Inspect capacity or queue | `/lsm status` | `/lsm état` |
| Cancel the queue | `/lsm stop` | `/lsm stop` |
| Switch language for this character | `/loadsmith lang en` | `/loadsmith lang fr` |

<details>
<summary><b>Display, motion and command aliases</b></summary>

- `/lsm compact` toggles scale. `/lsm hide` and `/lsm show` also accept `cacher` and `afficher`.
- `/lsm reset` or `/lsm recentrer` restores the initial position and size. It retains tracked items.
- `/lsm motion` or `/lsm mouvement` toggles reduced motion. The number and queue remain visible.
- `/lsm help` or `/lsm aide` lists commands. Both `/loadsmith` and `/lsm` accept every command. The forms `liberer` and `etat` work too.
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

Free 1 needs a tracked single, an unchanged original stack and room for the item. Sorting and bag swaps can invalidate tracking. A status check leaves records intact. After a refused move, the forge checks again at the four-second deadline without retrying. If a lock persists, inspect your cursor and bags. [Troubleshooting](docs/guide/Troubleshooting.md)

</details>

<details>
<summary><b>What runs while I play?</b></summary>

Inventory events refresh the display. The transfer loop runs only for an explicit request. In the preview, the full-bag fire runs a separate visual timer while shown. Short effects and deferred repaints release their update handler when settled. Hiding removes the forge's mouse targets and visual updates. Use Stop to cancel outstanding work. Per-character preferences and confirmed marks survive reloads. Queued moves do not resume after a reload.

</details>

[Browse the guide in this repository](docs/guide/Home.md) · [Safe review checklist](docs/Review.md)

## Inside the forge

[**Preview engineering notes**](docs/Forge-engineering.md) explain the two merge rules, faster confirmation checks and the folding controls. The player reported a positive first run on Forever. Timings, screenshots and detailed regression results come from simulations. [What still needs a live check](https://github.com/LML-Studio/Loadsmith/wiki/Validation)

[**How a slot changes hands**](docs/Engineering.md) traces three presses through the queue. [Run the 20 regression tests](tests/README.md) · [Original engineering review](https://github.com/LML-Studio/LoadSmith/pull/5) · [Field notes](docs/guide/Field-notes.md)

### Four fixes in 3.0.0

| When… | What you can expect |
|---|---|
| [A bag briefly reports zero slots](https://github.com/LML-Studio/LoadSmith/issues/1) | `/lsm status` preserves tracking. Free 1 checks the original bag and both items before moving anything. |
| [A new single’s item link arrives late](https://github.com/LML-Studio/LoadSmith/issues/2) | LoadSmith waits within the original four seconds for the same item. A conflict still stops the queue. |
| [A drop is refused](https://github.com/LML-Studio/LoadSmith/issues/3) | The forge refreshes under a stationary pointer. Once the action is available, one fresh click suffices. |
| [A numpad operator has three modifiers](https://github.com/LML-Studio/LoadSmith/issues/4) | The hint uses a short label such as `C-S-ALT-NUM*`. The assigned key stays unchanged. |

[3.0.0 engine](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua) · [3.0.0 forge](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/Forge.lua) · [Keybindings](LoadSmith/Bindings.xml) · [Compatibility and validation](https://github.com/LML-Studio/LoadSmith/wiki/Validation)

**LoadSmith 3.0.0** targets WoW Forever, Interface 16001. All 20 regression tests, 50 inventory scenarios and 51 forge checks passed on the extracted ZIP in simulation. The preview was tried on Forever **1.60.1.71542**. The original release checks were offline. The later preview smoke test did not establish individual results for input, timing, display or saved settings.

The bundled fonts retain their SIL Open Font Licenses. [Barlow Condensed](LoadSmith/Media/BarlowCondensed-OFL.txt) · [Cinzel Decorative](LoadSmith/Media/CinzelDecorative-OFL.txt)

[Download the installable ZIP](https://github.com/LML-Studio/LoadSmith/releases/download/v3.0.0/LoadSmith-3.0.0.zip) · [Player guide](https://github.com/LML-Studio/LoadSmith/wiki) · [Report a problem](https://github.com/LML-Studio/LoadSmith/issues/new)
