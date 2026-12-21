# How a slot changes hands

A request has two different lifetimes. A player can ask for three spaces in a fraction of a second. Each individual item move has to wait for evidence that the last one reached the intended slot. The [fixture](../tests/README.md) makes both timelines observable.

![Three release inputs ahead of three observed one-unit changes](images/transfer.png)

## What each number means

| Quantity | Source | Can change when… |
|---|---|---|
| Empty slots | Enumerated physical slots checked against reported free space | Loot arrives or a move becomes visible |
| General | Empty ordinary slots | A specialized slot can open without increasing this count |
| Tracked singles | Matching identity and location records | A confirmed split adds one, a successful return removes one, or a later scan invalidates one |
| Mergeable | Currently eligible pairs, limited by shared parent capacity | A parent fills up, an item locks or a link becomes unavailable |
| Queue | Outstanding return plus requests still waiting | A click adds work before bag counts can change |

**Example.** A parent holds 19 of 20 and has two tracked singles. The player can get one opening from that parent. Even if both singles qualify individually, the preview must not promise two openings.

## Review the decision points

1. [Scan and classify](../FullBags/FullBags.lua#L91). Read the backpack and equipped bags. A bag family affects the legal destinations. A full measured inventory says nothing about equipped armor or the player's active effects.
2. [Reserve compatible slots](../FullBags/FullBags.lua#L160). Give a stack of quantity *n* at most *n* − 1 assignments. Put food and drink first. For specialized slots, try to relocate an earlier reservation to another compatible stack when necessary. Ordinary openings can use remaining supply. Execute only one pair before scanning again.
3. [Identify a return](../FullBags/FullBags.lua#L214). Match the child's GUID and its parent's GUID, original bag identities, physical slots, binding state and item ID. Check current eligibility, equal links and parent capacity. Prefer a general opening. Never substitute an unrelated single of the same item.
4. [Submit](../FullBags/FullBags.lua#L288). Re-read both endpoints. Check combat, cursor state and locks. Check that the picked-up item matches the source, including cursor location when exposed. Drop on the original call stack. A rejected action can interrupt the order.
5. [Settle](../FullBags/FullBags.lua#L240). Compare the new scan with the pre-move snapshot. Require the expected parent delta and a new child or vacated slot. Check other item identities and counts. Only an accepted transition can create a split record or confirm a return.

## Failure boundaries

```mermaid
flowchart TD
    A[One submitted move] --> B{Before deadline?}
    B -->|No| C[Halt and discard future work]
    B -->|Yes| D{Still waiting on endpoints?}
    D -->|Yes| B
    D -->|No| E[Scan inventory]
    E -->|Incomplete scan| B
    E -->|Observed conflict| C
    E -->|Confirmed| F[Update records and signal the forge]
    F --> G{More work requested?}
    G -->|Yes| H[Plan a new pair]
    G -->|No| I[Detach transfer updates]
```

[Waiting and progress](../FullBags/FullBags.lua#L321) distinguish an in-flight move from the requests behind it. An outstanding call can still land after Stop, a world transition or timeout. An interruption can keep a short-lived check on the affected endpoints. Locks can extend that wait. A new request must pass the checks again. The queue is never serialized for automatic recovery.

### Two paths that look similar in the UI

- The [forge forecast](../FullBags/FullBags.lua#L346) uses a preview that avoids pruning. The [status command](../FullBags/FullBags.lua#L441) can currently prune when a bag momentarily appears absent. See [#1](https://github.com/LML-Studio/Loadsmith/issues/1).
- A missing GUID can defer settlement. A missing child hyperlink can be mistaken for a mismatch. See [#2](https://github.com/LML-Studio/Loadsmith/issues/2). Any correction must continue to reject a **different** link and must retain the deadline.
- An interrupted request can be eligible again before a stationary tooltip updates. See [#3](https://github.com/LML-Studio/Loadsmith/issues/3). The display should refresh without submitting a move.
- Keybinding availability and rendered hints are independent. The current length filter can hide a valid string supplied by the host. See [#4](https://github.com/LML-Studio/Loadsmith/issues/4).

## Runtime footprint and recovery

[Forge.lua](../FullBags/Forge.lua) owns the counter, labels, action targets, hover, motion and visibility. Bag events request a refresh. Brief animation and repaint work can run after a transfer ends. Hiding the forge does not cancel a submitted move. The independent transfer loop detaches on halt. Its 80 ms threshold is a scheduling gate, never a guarantee of delivery time.

The [manifest](../FullBags/FullBags.toc) loads the engine and forge and declares per-character `FullBagsDB`. The binding names and folder stay compatible with existing installations. No test file loads through the manifest. Reverting the test and documentation changes leaves the playable folder and character data untouched.

For a stopped or ambiguous transfer, wait for the bags to settle. Inspect the cursor, original stack and single before doing anything else. A missing mark may require a manual merge. Avoid a second Fill as a recovery shortcut. See [player troubleshooting](https://github.com/LML-Studio/Loadsmith/wiki/Troubleshooting).
