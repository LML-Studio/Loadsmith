# Compatibility and validation

**Target** · WoW Forever · **Release** · 3.0.0 · **Interface** · 16001 · **Game type** · `camelot`

The three [manifests](https://github.com/LML-Studio/LoadSmith/tree/v3.0.0/LoadSmith) load `LoadSmith.lua` before `Forge.lua` and declare per-character `LoadSmithDB`. The engine needs readable container data, stable item identities and permission from the game to perform each transfer.

## Evidence by environment

| Environment | Evidence | Limits |
| --- | --- | --- |
| Published 3.0.0 ZIP | Offline checks on the extracted package | Native loading, keybindings and persistence still need scenario-specific verification. |
| [Forge preview](https://github.com/LML-Studio/Loadsmith/commit/317387f560a79e411aacf97fc994a359dfe1b5b8) on Forever 1.60.1.71542 | A player reported that the local build appeared to work in game. | A general smoke report only. Individual gestures, transfer timing, combat restrictions and persistence remain to be verified. |
| Earlier version 1.0 | A player reported that basic use worked in Forever | This report only covers that version. |
| English and French client simulations | English first paint, explicit French preference, command aliases, binding names and saved language were exercised | Native fonts, binding panel caching and a real character reload still need checks. |
| Other game products or builds | No compatibility claim | Confirm the manifest, API availability and inventory rules for the exact client first. |

## Offline release checks

| Check | Recorded result | Representative scenarios |
| --- | ---: | --- |
| Inventory simulation | 50 passed | Multiple queued releases, changes of bag size or identity, specialized slots, locks, stale tracking, cursor changes, timeouts and quantity conservation |
| Forge simulation | 51 passed | Compact controls, drag and hide, stop gestures, hover forecasts, language changes, confirmation effects and idle updates |
| Language | English and French | English on first launch, opt-in French and subsequent character preference checks. |
| Additional inventory checks | 18 passed | Temporary bag absence, substituted identities, delayed and conflicting links, timeouts and conserved quantities. |
| Additional forge checks | 16 passed | Stationary hover, button hold, lock, combat, cursor, hide, Stop and idle state, in both languages. |
| Key hint fit | 336 measured samples | Both tools and sizes, both languages, multiple modifier combinations. Approximate font metrics. |
| Archive | 27 files matched | One `LoadSmith/` root, expected files and matching bytes. See the [ZIP digest](Installation.md). |

The animated demonstration is a replay of simulated Lua events. The simulator approximates font metrics, input and timing. Passing these cases cannot establish every inventory edge case or native performance. See [current issue reports](https://github.com/LML-Studio/LoadSmith/issues).

The [public test suite](https://github.com/LML-Studio/LoadSmith/tree/v3.0.0/tests) passed all 20 cases. It includes the four corrected behaviors, genuine bag and item substitutions, a missing-link timeout, persistent locks and a press held through expiry. See [fixes and recovery](Field-notes.md).

## Forge preview checks

The [public preview suite](https://github.com/LML-Studio/Loadsmith/tree/da9fbe4c1996a6a1a84b702d3360d87ab3a9aa6f/tests) passed 32 simulated cases, including 20 retained from the release and 12 new cases. The larger sets below come from separate offline checks. [View the timing comparison](https://github.com/LML-Studio/Loadsmith/blob/main/docs/Forge-engineering.md#why-fill-can-finish-sooner).

The [preview under review](https://github.com/LML-Studio/Loadsmith/pull/6) contains 28 addon files. The release download and its checksum still describe 27 files. The local preview passed the baseline inventory and interface simulations. The replay now checks the earlier confirmations against the simulated clock while keeping the same three releases and refill sequence.

| Additional simulation | Coverage |
| --- | --- |
| 60 Stack All cases | Mixed inventories, partial transfers, manual stacks, interruption and quantity conservation |
| 28 combined input cases | Priority, fallback, Shift with a keyboard binding, a held click and overlapping requests |
| 20 picker layouts | Two languages, normal and compact size, paging, selection and reset. Additional checks cover an empty list and a stale choice. |
| 4 animation configurations | Both languages and sizes, 32 fire frames, hover and retraction, hidden or unknown state and reduced motion |

Earlier checks reduced waiting in matched simulations. The game controls real responses. Neither the tests nor the general player report establishes a guaranteed speedup or closes the four release issues.

## A small in-game test

Record the exact client build, addon version and language. Use ordinary low-value items, stay out of combat and leave the cursor empty. Avoid sorting while moves settle.

1. **Baseline.** Check that only one copy is enabled. Open the forge with `/loadsmith`, then use `/lsm help` and confirm both keybinding labels under LoadSmith. Allow bag data to load. Compare `/lsm status` with the game’s own bag sizes. Leave three general slots open, a stack of four food items and a separate manual single. Record all quantities.
2. **Fill.** With no other openings, press Fill once. Expect three new singles, a one-piece original stack and **0 FULL**. Verify the total count including the manual single.
3. **Burst.** Press Free 1 three times in quick succession. Wait for confirmations. Expect three free slots, the original stack of four and the manual single untouched. Wait again to check that no refill starts.
4. **Interrupt.** Start another Fill and use Stop before it finishes. Allow a submitted move to settle. Verify no further work follows. Repeat with Free 1 during Fill and check the resulting counts.
5. **Specialized space.** If available, leave only a specialized slot open with no compatible supply. Compare the large count and **GENERAL**. Confirm an incompatible stack stays put.
6. **Display and persistence.** Move the forge, fold it and switch language. Once idle, use `/reload`. Check position, size, language, bindings and any unchanged tracked splits. Test clicks through gaps in the artwork on light and dark terrain.
7. **Retry and hints.** Check a numpad operator shortcut in both languages and sizes. If a move is refused during normal play, keep the pointer still. Confirm the tool refreshes when eligible and that no action starts without a new press. Do not force a restricted action.

## Extra steps for the preview

1. **Priority.** Keep food and another eligible stack in your bags. Shift-click the center and select the second item. Check that nothing moves until you press **Fill**. Verify the first split, the fallback when that supply runs out and the preference after a reload while idle. Select **Auto** to clear it.
2. **Stack All.** Only proceed if all your compatible partial stacks can safely be combined. Record counts first. Check ordinary Free 1 and its keyboard binding leave manual splits alone. With the queue idle, Shift-click the right tool. Compare item totals and open slots. A partial transfer can leave both slots occupied.
3. **Display.** At zero openings watch the armor burn. Cross from the center to each tool, open one slot and wait for the flame to disappear. Move away and verify the tools retract. Repeat in compact mode and with reduced motion. Check that artwork gaps still pass clicks to the game.

If a result differs, stop the run, inspect the actual inventory and use the [reporting guide](Troubleshooting.md). Keep observations from different builds separate.

[Home](Home.md) · [Install](Installation.md) · [Inventory and queue](Inventory.md)
