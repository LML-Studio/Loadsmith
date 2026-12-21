# Inventory and queue

**Fill** and **Free 1** use the same transfer engine. The forge observes it, shows forecasts and forwards player actions. The engine chooses one pair of slots at a time. It discards the rest of the plan after each move. The [Forge preview](Forge-preview.md) adds an optional item preference and a separate cleanup action. Both are still under review.

## How a slot is chosen

1. **Measure capacity.** Read the backpack and equipped bags, up to bag ID 5. Count each bag’s contents and compare the empty count with its reported free slots. Bank tabs, other characters, equipped armor and virtual storage are outside the scan.
2. **Find supply.** A stack of four offers at most three units. The original stack must keep at least one. Food and drink come first, then other eligible stacks. The engine skips candidates with locks, quest or loot indicators, inconsistent stack limits or missing required details.
3. **Reserve specialized space.** An ordinary bag can take a general assignment. For a specialized destination, the engine checks same-bag compatibility, a matching item-family mask or the reagent flag for a zero-mask fifth bag. An unknown destination mask prevents a split into that bag.
4. **Choose one transfer.** When two specialized bags compete for the same material, the planner can move a reservation to an alternative compatible source. Only the selected pair is sent to the game.

**Example.** One ordinary slot and one herb slot are open. You have a two-piece stack of food and a two-piece stack of compatible herbs. The planner can reserve the herb slot for herbs and split food into the ordinary slot. If only food remains and only the herb slot is empty, Fill can finish with **1 FREE · 0 GENERAL**.

## What makes a single eligible to return

A confirmed split records the new single’s unique identity, its original stack’s identity, both physical slots, both bag identities, the item ID and binding state. On release, the engine also checks that the single still has quantity one, the links match, both items qualify and the parent has room.

**Tracked** in `/lsm status` counts matching records. **Mergeable** in the tool preview also accounts for locks, eligibility and remaining room in each original stack. Two tracked singles sharing one remaining spot in their parent can open only one slot.

General openings take precedence over specialized ones. Checking status or hovering over the forge leaves saved marks intact, even when a bag temporarily reports zero slots. An actual inventory operation checks every candidate again. Sorting bags, moving a stack or replacing a bag can invalidate a record. **Free 1** never substitutes an identical-looking manual single.

## One outstanding move

```mermaid
flowchart TD
    A[Player requests Fill or Free 1] --> B[Scan and choose one pair]
    B -->|No eligible pair| Z[Idle]
    B -->|Pair available| C[Recheck slots and cursor]
    C -->|Ready| D[Request one transfer]
    C -->|Blocked| Z
    D --> E[Wait for bag updates]
    E -->|Refusal, mismatch or timeout| H[Halt and inspect bags]
    E -->|Consistent result| F[Update tracking and display]
    F -->|More work requested| B
    F -->|Finished or stopped| Z
```

The engine rechecks combat, cursor and slot state before pickup. It compares cursor type, item ID and link, plus the source location when available. During a transfer the published 3.0.0 build polls the two endpoints at roughly 80 ms intervals, then scans the bags again. For Fill and Free 1, confirmation checks the expected one-unit change, the resulting single or emptied slot, bag identities and other item counts and identities.

If a split appears before its item link, LoadSmith remembers the single’s unique identity while it waits. Only the same single with the expected link can be recorded. A conflicting identity or link stops the queue.

The timeout is **four seconds per submitted move**, including time spent waiting for a link. The engine can abandon an uncertain result without recording it, even if the game applies that move later. It does not automatically resubmit it. Locks can delay a subsequent attempt beyond the timeout.

![Three Free 1 presses and three separate confirmations in the simulated inventory](../images/transfer.png)

## Queue rules

| Input or event | Result |
| --- | --- |
| Three rapid releases while idle | First request starts. Two more wait. Each requires its own confirmed merge. |
| Free 1 during Fill | Stops further splits and requests a merge after the outstanding move settles. |
| Stop during a transfer | Clears future work. The already requested move can still complete. |
| Enter combat or leave the world | Cancels the run. Check inventory before starting another. |
| Another bag change during confirmation | A detected mismatch halts the queue. Inspect both endpoints. |
| Reload or login | Only saved tracking and preferences can return. Pending work never resumes automatically. |

## Forge preview only

The [draft pull request](https://github.com/LML-Studio/Loadsmith/pull/6) adds three changes to this process.

**Choose the first item.** Shift-click the dial to set a per-character item ID. The picker groups eligible copies by item type and leaves one unit per original stack. The planner tries the preferred type first, then food and drink, then other items. A locked or missing preference can become useful again later. If every opening is ordinary, the engine can stop searching as soon as it finds the best available source. The specialty planner still checks compatibility when needed.

**Stack All.** Only Shift-clicking the right tool starts this action. It includes compatible manual stacks. Eligible stacks need the same item ID, full item link, binding state and stack limit. The engine fills the largest partial stack from the smallest compatible donor. A donor that still has units stays in its slot. Confirmation checks both quantities and the identities of all remaining stacks. Only an emptied donor frees a slot. The engine updates the affected tracking records after confirmation and chooses the next pair from a fresh scan.

The cleanup run is exclusive. LoadSmith declines other transfer requests during the run. Press the desired action again once cleanup finishes. Use **Stop** to cancel future moves. Neither the Fill preference nor the tracked-singles list limits the scope of Stack All.

**Earlier checks.** Inventory and lock events can prompt the next check once 10 ms have elapsed since the last one. Without a notification, the engine falls back to the 80 ms check. Actual times depend on frame timing and game responses. Events only trigger inspection. The next transfer still requires confirmation, and the four-second deadline remains in place.

[Inspect the preview revision](https://github.com/LML-Studio/Loadsmith/commit/317387f560a79e411aacf97fc994a359dfe1b5b8) · [See the test plan](Validation.md)

## Source map for the published 3.0.0 release

| Responsibility | Implementation |
| --- | --- |
| Bag measurement and supply planning | [Scan](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L99) · [Reservations](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L161) |
| Release tracking and confirmation | [Tracking](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L215) · [Settlement](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L241) |
| Cursor checks and queue | [Transfer](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L297) · [Progress](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L376) · [Requests](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L428) |
| Display, input and sleep | [Forge](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/Forge.lua#L260) · [Refresh](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/Forge.lua#L323) · [Bindings](https://github.com/LML-Studio/LoadSmith/blob/v3.0.0/LoadSmith/Bindings.xml) |

[Home](Home.md) · [Controls](Controls.md) · [Validation](Validation.md)
