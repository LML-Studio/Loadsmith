# How a slot changes hands

This page follows the **3.0.0 release**. For the proposed priority picker, Stack All, confirmation scheduling and hot-state animation, see [Forge preview engineering](Forge-engineering.md).

A request has two different lifetimes. A player can ask for three spaces in a fraction of a second. Each individual item move has to wait for evidence that the last one reached the intended slot. The [fixture](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/tests/README.md) makes both timelines observable.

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

1. [Scan and classify](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L99). Read the backpack and equipped bags. A bag family affects the legal destinations. A full measured inventory says nothing about equipped armor or the player's active effects.
2. [Reserve compatible slots](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L161). Give a stack of quantity *n* at most *n* − 1 assignments. Put food and drink first. For specialized slots, try to relocate an earlier reservation to another compatible stack when necessary. Ordinary openings can use remaining supply. Execute only one pair before scanning again.
3. [Identify a return](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L215). Match the child's GUID and its parent's GUID, original bag identities, physical slots, binding state and item ID. Check current eligibility, equal links and parent capacity. Prefer a general opening. Never substitute an unrelated single of the same item.
4. [Submit](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L297). Re-read both endpoints. Check combat, cursor state and locks. Check that the picked-up item matches the source, including cursor location when exposed. Drop on the original call stack. A rejected action can interrupt the order.
5. [Settle](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L241). Compare the new scan with the pre-move snapshot. Require the expected parent delta and a new child or vacated slot. Check other item identities and counts. Only an accepted transition can create a split record or confirm a return.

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

[Waiting and progress](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L335) distinguish an in-flight move from the requests behind it. An outstanding call can still land after Stop, a world transition or timeout. An interruption can keep a short-lived check on the affected endpoints. Locks can extend that wait. A new request must pass the checks again. The queue is never serialized for automatic recovery.

### How the four regressions are guarded

- **Status and tracking.** The [forecast](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L357) and [status query](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L452) both call the tracking scan in preview mode. The visible count can drop during a partial read. A later action still validates the recorded slots, bags and item identities. [#1](https://github.com/LML-Studio/LoadSmith/issues/1)
- **Split confirmation.** [Settlement](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.lua#L241) verifies the parent delta, the single’s identity, quantity, item ID and binding, and the remaining inventory. If the link is missing or empty, the pending operation remembers the new GUID. Only the same single with a matching link can become a saved record. A different GUID or nonempty conflicting link cancels the order. The original four-second clock keeps running. [#2](https://github.com/LML-Studio/LoadSmith/issues/2)
- **Refusal and expiry.** A waiting forecast carries the original deadline. The [visible forge](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/Forge.lua#L323) schedules a read-only refresh through its existing update handler. When the deadline passes, a remaining lock relies on normal events. A fresh mouse-down can also recheck the wait. Holding down a disabled button cannot arm a later action. [#3](https://github.com/LML-Studio/LoadSmith/issues/3)
- **Shortcut labels.** The [formatter](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/Forge.lua#L153) translates common numpad operators before applying its length limit. The bound input stays unchanged. Unassigned keys get no hint. [#4](https://github.com/LML-Studio/LoadSmith/issues/4)

## Runtime footprint and recovery

[Forge.lua](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/Forge.lua) owns the counter, labels, action targets, hover, motion and visibility. Bag events request a refresh. Brief animation and repaint work can run after a transfer ends. Hiding the forge does not cancel a submitted move. The independent transfer loop detaches on halt. Its 80 ms threshold is a scheduling gate, never a guarantee of delivery time.

The [manifest](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/LoadSmith.toc) loads the engine and forge and declares `LoadSmithDB` per character. The [bindings](https://github.com/LML-Studio/Loadsmith/blob/v3.0.0/LoadSmith/Bindings.xml) use `LOADSMITH_FILL` and `LOADSMITH_FREE`. The two command prefixes, `/loadsmith` and `/lsm`, share one handler. The manifest loads no tests. Version 3 has a new folder, save name and binding IDs. [Upgrade instructions](guide/Installation.md#upgrading-to-loadsmith-3)

For a stopped or ambiguous transfer, wait for the bags to settle. Inspect the cursor, original stack and single before doing anything else. A missing mark may require a manual merge. Avoid a second Fill as a recovery shortcut. See [player troubleshooting](https://github.com/LML-Studio/LoadSmith/wiki/Troubleshooting).
