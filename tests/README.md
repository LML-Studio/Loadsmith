# Replaying the LoadSmith forge preview

These 32 cases exercise the [engine](../LoadSmith/LoadSmith.lua) and [forge](../LoadSmith/Forge.lua) in this checkout. The 20 checks from version 3.0.0 are joined by 12 preview cases. The fixture supplies a synthetic clock, inventory, cursor and UI. No game installation or character data is needed.

## Run a reviewed checkout

Read the [test host](fixture.lua), [frame doubles](ui.lua), [cases](probes.lua) and [runner](run-probes.lua) before running them. These are executable Lua files. Each case gets fresh game globals through `setfenv`, which provides isolation between tests and **no security boundary**. Keep the entire checkout outside AddOns. Only the `LoadSmith/` folder belongs there.

From the repository root with **Lua 5.1** available, run

```sh
lua5.1 tests/run-probes.lua
```

If Python already has a Lupa build with `lupa.lua51`, the equivalent command is `python tests/replay.py`. Both entry points run the same cases. No downloads, game actions or log uploads are part of the runner.

A clean run ends with **32/32 passed**. Every test must meet its expected outcome. A failure prints `FAIL` with the case name and causes a nonzero exit. Each of the four cases that originally reproduced a defect still requires the corrected behavior.

## Preview cases

The fixture allows general merges only when the test explicitly opts in and the engine is in Stack All mode. For ordinary returns, it still requires a single whose original parent matches the recipient. An overlapping pickup fails the test even if the engine catches the error.

| Case | Required behavior |
|---|---|
| `priority_picker_and_auto` | Choose cloth on the dial. Use its two available units before food, then return to Auto and confirm food comes first. |
| `priority_rechecks_stale_row` | Lock the item between opening the picker and choosing the row. Reject the stale choice and leave the stack alone. |
| `tracked_return_then_manual_cleanup` | A plain click and a shifted binding each return one tracked single. Only Shift-click on the right tool can then merge the manually separated single. |
| `partial_then_whole_stack` | Start with three stacks of 12 capped at 20. The first transfer moves eight units and opens no slot. The next moves four, leaving stacks of 20 and 16. |
| `stack_ignores_conflicts` | Identical IDs with differing binding, link or lock state do not authorize a transfer. |
| `stack_stop_and_no_overlap` | Extra requests during Stack All cannot change the order. Stop lets only the submitted transfer finish. |
| `modifier_flip_cancels_press` | Releasing and restoring Shift during a held click cancels the original gesture. A fresh Shift-click succeeds. |
| `fast_updates_still_require_confirmation` | A burst of premature notifications does nothing. After the first transfer arrives at 50 ms on the synthetic clock, the next can start immediately. |
| `no_events_uses_fallback` | Suppress both inventory hints. The first result waits for the fallback check and all requested moves still finish. |
| `hover_grace_and_retraction` | The tools expand on hover, stay open across a 250 ms gap and fold after exit. No item moves. |
| `fire_stops_on_confirmed_opening` | Texture coordinates advance while full without scanning bags. The timer stops when a slot actually opens. |
| `reduce_motion_and_hide` | Reduced motion leaves a static full indicator. Hiding cancels the timer and showing the full forge restores it. |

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

Time advances in steps of up to 25 ms. The display stub estimates text width and records button sizes, visibility, timer callbacks and texture coordinates. It does not rasterize the art or model precise hit boundaries. Timing cases check sequencing under synthetic delays. Native layout, combat restrictions, event order, key support, server latency and save persistence need [Forever checks](https://github.com/LML-Studio/LoadSmith/wiki/Validation).

[Read the transfer design](../docs/Engineering.md) · [Return to the player guide](../README.md)
