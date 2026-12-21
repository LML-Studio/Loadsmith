# Replaying Loadsmith 2.0.1

These 14 cases exercise the released [engine](../FullBags/FullBags.lua) and [forge](../FullBags/Forge.lua). The fixture supplies a synthetic clock, inventory, cursor and UI. No game installation or character data is needed.

## Run a reviewed checkout

Read the [test host](fixture.lua), [frame doubles](ui.lua), [cases](probes.lua) and [runner](run-probes.lua) before running them. These are executable Lua files. Each case gets fresh game globals through `setfenv`, which provides isolation between tests and **no security boundary**. Keep the entire checkout outside AddOns. Only the released `FullBags/` folder belongs there.

From the repository root with **Lua 5.1** available, run

```sh
lua5.1 tests/run-probes.lua
```

If Python already has a Lupa build with `lupa.lua51`, the equivalent command is `python tests/replay.py`. Both entry points run the same cases. No downloads, game actions or log uploads are part of the runner.

| Line prefix | Expected on v2.0.1 | Interpretation |
|---|---:|---|
| `PASS` | 10 | A control met its intended behavior. |
| `REPRODUCED` | 4 | A known defect appeared exactly as described below. |
| `UNEXPECTED` | 0 | A case changed behavior or the fixture failed. Inspect the named case. |

A successful process exit means the characterization matches the release. **Four defects are still open in this baseline.** After a fix, first verify that the corresponding reproduction changes. Move it to `controls` and assert the desired postcondition. Retain its negative control. A silent deletion of a reproduction would remove coverage.

## Control map

| Case | What to check |
|---|---|
| `transfer_diagram` | Three rapid clicks. Independent observations at 400, 800 and 1,200 ms match the dial, parent, marks and untouched stack in the [timeline](../docs/images/transfer.png). |
| `three_releases_off_slow_fill` | During the third split, three clicks 40 ms apart reverse direction once the split settles. Exactly three merges follow. |
| `late_release_never_replays_queue` | A 5.2 s delivery exceeds the four-second deadline. The lock blocks an early retry. One late result arrives and the rest stay cancelled. |
| `foreign_cursor_cancels_remaining_releases` | A spell cursor during the first return survives and prevents another pickup. |
| `locked_general_falls_back_to_special` | A locked ordinary single leaves only the specialty candidate eligible. Unlocking does not restart work. |
| `hud_retains_on_zero_size` | A display forecast during a transient zero-size read preserves the original mark. |
| `different_nonempty_link_stops` | A positive link mismatch stops the order and never authorizes a merge. |
| `transient_missing_guid_recovers` | Missing identity delays confirmation. Restoring it allows both splits to settle. |
| `expired_barrier_reenter` | Moving the mouse off and back refreshes availability after a refused drop. |
| `shortcut_paging` | A long Page Down chord fits after abbreviation. |

## What broke

| Report | Reproduction | Desired result |
|---|---|---|
| [#1 · status](https://github.com/LML-Studio/Loadsmith/issues/1) | `status_prunes_on_zero_size` | A diagnostic read leaves the mark intact. A changed bag still blocks release. |
| [#2 · link](https://github.com/LML-Studio/Loadsmith/issues/2) | `transient_missing_child_link` | Wait within the existing deadline for missing data. Reject a different nonempty link. |
| [#3 · stale hover](https://github.com/LML-Studio/Loadsmith/issues/3) | `expired_barrier_hover` | A stationary pointer sees the lock expire. No automatic retry occurs. |
| [#4 · shortcut](https://github.com/LML-Studio/Loadsmith/issues/4) | `long_key_hidden` | A compact, unambiguous hint survives a long operator chord. |

## Scope of the evidence

The fixture compares quantities by item ID at ticks and confirmations and rejects unexpected IDs. It also checks for invalid transfers and foreign cursor clearing. A total of 27 items alone cannot prove that the correct physical stack moved. The timeline case additionally checks the original stack, an unrelated stack, live free slots and the stored single count.

Time advances in steps of up to 25 ms. The display stub estimates text width and observes strings and event handling. Native text layout, combat restrictions, event order, actual key support, server latency and save persistence need [Forever checks](https://github.com/LML-Studio/Loadsmith/wiki/Validation). The broader release checks have separate coverage. This runner implements only the cases listed here.

[Read the transfer design](../docs/Engineering.md) · [Return to the player guide](../README.md)
