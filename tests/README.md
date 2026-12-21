# Replaying LoadSmith 3.0.0

These 20 cases exercise the [engine](../LoadSmith/LoadSmith.lua) and [forge](../LoadSmith/Forge.lua). The fixture supplies a synthetic clock, inventory, cursor and UI. No game installation or character data is needed.

## Run a reviewed checkout

Read the [test host](fixture.lua), [frame doubles](ui.lua), [cases](probes.lua) and [runner](run-probes.lua) before running them. These are executable Lua files. Each case gets fresh game globals through `setfenv`, which provides isolation between tests and **no security boundary**. Keep the entire checkout outside AddOns. Only the `LoadSmith/` folder belongs there.

From the repository root with **Lua 5.1** available, run

```sh
lua5.1 tests/run-probes.lua
```

If Python already has a Lupa build with `lupa.lua51`, the equivalent command is `python tests/replay.py`. Both entry points run the same cases. No downloads, game actions or log uploads are part of the runner.

A clean run ends with **20/20 passed**. Every test must meet its expected outcome. A failure prints `FAIL` with the case name and causes a nonzero exit. Each of the four cases that originally reproduced a defect now requires the corrected behavior.

The controls below cover the core flow. The next table adds nine regression cases, including five checks for substitutions, timeout, persistent locks and a held press.

## Control map

| Case | What to check |
|---|---|
| `command_identity` | Only `/loadsmith` and `/lsm` register. Test the English and French labels, saved language, help, display, Fill and three rapid returns. |
| `transfer_diagram` | Three rapid clicks. Independent observations at 400, 800 and 1,200 ms match the dial, parent, marks and untouched stack in the [timeline](../docs/images/transfer.png). |
| `three_releases_off_slow_fill` | During the third split, three clicks 40 ms apart reverse direction once the split settles. Exactly three merges follow. |
| `late_release_never_replays_queue` | A 5.2 s delivery exceeds the four-second deadline. The lock blocks an early retry. One late result arrives and the rest stay cancelled. |
| `foreign_cursor_cancels_remaining_releases` | A spell cursor during the first return survives and prevents another pickup. |
| `locked_general_falls_back_to_special` | A locked ordinary single leaves only the specialty candidate eligible. Unlocking does not restart work. |
| `hud_retains_on_zero_size` | A display forecast during a transient zero-size read preserves the original mark. |
| `different_nonempty_link_stops` | A positive link mismatch stops the order and never authorizes a merge. |
| `transient_missing_guid_recovers` | Missing identity delays confirmation. Restoring it allows both splits to settle. |
| `expired_barrier_reenter` | Moving the pointer away and back after expiry leaves the tool ready for one fresh click. |
| `shortcut_paging` | A long Page Down chord fits after abbreviation. |

## Regression cases

| Report | Test | Required behavior |
|---|---|---|
| [#1 · Status](https://github.com/LML-Studio/LoadSmith/issues/1) | `status_retains_on_zero_size` | A status query preserves the mark when a bag reports zero slots. The original bag returns and exactly one merge succeeds. |
| #1 | `replaced_bag_after_status` | A different bag at the same position cannot authorize a return. |
| [#2 · Link timing](https://github.com/LML-Studio/LoadSmith/issues/2) | `transient_missing_child_link` | A matching delayed link allows both requested splits to finish. Both children return without a duplicate pickup. |
| #2 | `link_wait_guid_swap` | A different single presenting the right link cancels the queue. |
| #2 | `link_wait_timeout` | An absent link times out. A later event cannot claim the item or restart work. |
| [#3 · Retry](https://github.com/LML-Studio/LoadSmith/issues/3) | `expired_barrier_hover` | With no further events the hint recovers, updates go idle and one new click succeeds. |
| #3 | `persistent_lock_after_barrier` | A real item lock still blocks the move. Unlocking never submits an action. |
| #3 | `disabled_press_spans_expiry` | An earlier press on a locked button cannot turn into a move when the player releases it. |
| [#4 · Keys](https://github.com/LML-Studio/LoadSmith/issues/4) | `numpad_operator_hints` | English and French display seven operator aliases with all three modifiers. An unassigned action has no hint. Stored keys never change. |

## Scope of the evidence

The fixture compares quantities by item ID at ticks and confirmations and rejects unexpected IDs. It also checks for invalid transfers and foreign cursor clearing. A total of 27 items alone cannot prove that the correct physical stack moved. The timeline case additionally checks the original stack, an unrelated stack, live free slots and the stored single count.

Time advances in steps of up to 25 ms. The display stub estimates text width and observes strings and event handling. Native text layout, combat restrictions, event order, actual key support, server latency and save persistence need [Forever checks](https://github.com/LML-Studio/LoadSmith/wiki/Validation). The broader release checks have separate coverage. This runner implements only the cases listed here.

[Read the transfer design](../docs/Engineering.md) · [Return to the player guide](../README.md)
