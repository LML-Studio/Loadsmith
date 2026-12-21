# Compatibility and validation

**Target** · WoW Forever · **Release** · 3.0.0 · **Interface** · 16001 · **Game type** · `camelot`

The three [manifests](https://github.com/LML-Studio/LoadSmith/tree/main/LoadSmith) load `LoadSmith.lua` before `Forge.lua` and declare per-character `LoadSmithDB`. The engine needs readable container data, stable item identities and permission from the game to perform each transfer.

## Evidence by environment

| Environment | Evidence | Limits |
| --- | --- | --- |
| Forever 1.60.1.71542 | Reference build for the previous installation | The new 3.0.0 package was checked offline. Native loading, keybindings and persistence still need verification. |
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

The [public test suite](https://github.com/LML-Studio/LoadSmith/tree/main/tests) passed all 20 cases. It includes the four corrected behaviors, genuine bag and item substitutions, a missing-link timeout, persistent locks and a press held through expiry. See [fixes and recovery](Field-notes.md).

## A small in-game test

Record the exact client build, addon version and language. Use ordinary low-value items, stay out of combat and leave the cursor empty. Avoid sorting while moves settle.

1. **Baseline.** Check that only one copy is enabled. Open the forge with `/loadsmith`, then use `/lsm help` and confirm both keybinding labels under LoadSmith. Allow bag data to load. Compare `/lsm status` with the game’s own bag sizes. Leave three general slots open, a stack of four food items and a separate manual single. Record all quantities.
2. **Fill.** With no other openings, press Fill once. Expect three new singles, a one-piece original stack and **0 FULL**. Verify the total count including the manual single.
3. **Burst.** Press Free 1 three times in quick succession. Wait for confirmations. Expect three free slots, the original stack of four and the manual single untouched. Wait again to check that no refill starts.
4. **Interrupt.** Start another Fill and use Stop before it finishes. Allow a submitted move to settle. Verify no further work follows. Repeat with Free 1 during Fill and check the resulting counts.
5. **Specialized space.** If available, leave only a specialized slot open with no compatible supply. Compare the large count and **GENERAL**. Confirm an incompatible stack stays put.
6. **Display and persistence.** Move the forge, fold it and switch language. Once idle, use `/reload`. Check position, size, language, bindings and any unchanged tracked splits. Test clicks through gaps in the artwork on light and dark terrain.
7. **Retry and hints.** Check a numpad operator shortcut in both languages and sizes. If a move is refused during normal play, keep the pointer still. Confirm the tool refreshes when eligible and that no action starts without a new press. Do not force a restricted action.

If a result differs, stop the run, inspect the actual inventory and use the [reporting guide](Troubleshooting.md). Keep observations from different builds separate.

[Home](Home.md) · [Install](Installation.md) · [Inventory and queue](Inventory.md)
