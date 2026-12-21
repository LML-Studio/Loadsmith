# Compatibility and validation

**Target** · WoW Forever · **Release** · 2.0.1 · **Interface** · 16001 · **Game type** · `camelot`

The three [manifests](https://github.com/LML-Studio/Loadsmith/tree/main/FullBags) load `FullBags.lua` before `Forge.lua` and declare per-character `FullBagsDB`. The engine needs readable container data, stable item identities and permission from the game to perform each transfer.

## Evidence by environment

| Environment | Evidence | Limits |
| --- | --- | --- |
| Forever 1.60.1.71542 | 2.0.1 files installed and read back against the package | File verification only. Native 2.0.1 play remains to be confirmed. |
| Earlier FullBags 1.0 | A player reported that the basic version worked in Forever | That report covers the earlier implementation. |
| English and French client simulations | English first paint, explicit French preference, command aliases, binding names and saved language were exercised | Native fonts, binding panel caching and a real character reload still need checks. |
| Other game products or builds | No compatibility claim | Confirm the manifest, API availability and inventory rules for the exact client first. |

## Offline release checks

| Check | Recorded result | Representative scenarios |
| --- | ---: | --- |
| Inventory simulation | 50 passed | Multiple queued releases, changes of bag size or identity, specialized slots, locks, stale tracking, cursor changes, timeouts and quantity conservation |
| Forge simulation | 51 passed | Compact controls, drag and hide, stop gestures, hover forecasts, language changes, confirmation effects and idle updates |
| English replay | 510 simulated frames compared | A fresh French client configuration reproduced the English demo’s layout and draw sequence. The language check covered 87 distinct chat lines. |
| Archive | 27 files matched | One `FullBags/` root, expected files and matching bytes. See the [ZIP digest](Installation.md). |

The animated demonstration is a replay of simulated Lua events. The simulator approximates font metrics, input and timing. Passing these cases cannot establish every inventory edge case or native performance. See [current issue reports](https://github.com/LML-Studio/Loadsmith/issues).

The [engineering review](https://github.com/LML-Studio/Loadsmith/pull/5) adds 14 separate cases. Ten controls passed and four known problems were reproduced in two simulated hosts. See the [workarounds](Field-notes.md) before testing.

## A small in-game test

Record the exact client build, addon version and language. Use ordinary low-value items, stay out of combat and leave the cursor empty. Avoid sorting while moves settle.

1. **Baseline.** Allow bag data to load. Compare `/fb status` with the game’s own bag sizes. Leave three general slots open, a stack of four food items and a separate manual single. Record all quantities.
2. **Fill.** With no other openings, press Fill once. Expect three new singles, a one-piece original stack and **0 FULL**. Verify the total count including the manual single.
3. **Burst.** Press Free 1 three times in quick succession. Wait for confirmations. Expect three free slots, the original stack of four and the manual single untouched. Wait again to check that no refill starts.
4. **Interrupt.** Start another Fill and use Stop before it finishes. Allow a submitted move to settle. Verify no further work follows. Repeat with Free 1 during Fill and check the resulting counts.
5. **Specialized space.** If available, leave only a specialized slot open with no compatible supply. Compare the large count and **GENERAL**. Confirm an incompatible stack stays put.
6. **Display and persistence.** Move the forge, fold it and switch language. Once idle, use `/reload`. Check position, size, language, bindings and any unchanged tracked splits. Test clicks through gaps in the artwork on light and dark terrain.

If a result differs, stop the run, inspect the actual inventory and use the [reporting guide](Troubleshooting.md). Keep observations from different builds separate.

[Home](Home.md) · [Install](Installation.md) · [Inventory and queue](Inventory.md)
