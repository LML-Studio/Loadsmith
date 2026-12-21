# Forge preview · One click, one confirmed transfer at a time

[Review the proposal](https://github.com/LML-Studio/Loadsmith/pull/6) · [Player instructions](guide/Forge-preview.md) · [Read the exact runtime](https://github.com/LML-Studio/Loadsmith/tree/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith) · [Replay 32 tests](https://github.com/LML-Studio/Loadsmith/tree/da9fbe4c1996a6a1a84b702d3360d87ab3a9aa6f/tests)

The [3.0.0 release](Engineering.md) lets you split eligible stacks and return tracked singles. In the preview you can choose a preferred item, group unrelated partial stacks of the same kind, and check the state of your bags without keeping the tools spread out.

## Two different promises

| Gesture on the right tool | Permitted source | Destination | Result |
| --- | --- | --- | --- |
| Free 1 or its assigned key | A verified single created by Fill | Its original stack, with room | One empty slot per successful return |
| Shift + left-click | Any eligible partial stack, including a manual split | A matching partial stack with the same capacity | As few partial stacks as compatible moves allow |

![Simulated Stack All tool showing the warning that manually separated stacks are included](images/forge/stack.png)

**The modifier belongs to the mouse gesture.** [The button](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/Forge.lua#L509) checks what was pressed, what was released and whether the operation changed. Changing Shift during the press cancels the gesture. Leaving the button clears its intent. The [keybinding](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/Bindings.xml) still calls ordinary Free 1, including when Shift is part of the shortcut. Stack All requires a separate, explicit gesture. Its availability does not depend on the tracking ledger.

## How the planner chooses

```mermaid
flowchart TD
    A["Player input"] --> B{"Action"}
    B -->|Fill| C{"Only ordinary openings?"}
    C -->|Yes| D["Choose the first eligible preferred source"]
    C -->|No| E["Reserve compatible specialized space"]
    B -->|Free 1| F["Check tracked identity and original stack"]
    B -->|Stack All| G["Match partial stacks and calculate quantity"]
    D --> H{"Eligible pair?"}
    E --> H
    F --> H
    G --> H
    H -->|No| I["Report and stop"]
    H -->|Yes| J["Recheck both slots, locks, cursor and combat"]
    J -->|Clear| K["Submit one move"]
    J -->|Blocked| I
    K --> L{"Verified inventory change?"}
    L -->|Yes| M["Update the ledger and counted openings"]
    M -->|More requested| B
    M -->|Finished| I
    L -->|Conflict or timeout| I
    L -->|Pending| N["Wait for a hint or the next timed check"]
    N --> L
```

### Split priority

The [picker](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/Forge.lua#L674) groups eligible stacks by item ID. A stack contributes its size minus one. Selecting a row rechecks eligibility and saves an item ID for the character. It saves no slot address or future action. If the selected item runs out or cannot go into the available bags, Fill falls back to food and drink, then other eligible items. **Auto** clears the preference.

[Ordinary openings](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/LoadSmith.lua#L218) take a short path. The engine can stop looking for an eligible stack as soon as it finds the highest-priority usable source. [Specialized openings](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/LoadSmith.lua#L243) still use compatibility reservations. The forecast needs the complete plan. Each actual transfer uses a fresh snapshot.

### Consolidation

[Stack All](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/LoadSmith.lua#L328) groups candidates by item ID, exact link, binding state and maximum stack size. It prefers the fullest partial target and the smallest donor, with general space favored for release on ties. The transfer quantity is the smaller of the donor count and the remaining room in the target. A whole donor uses pickup. A partial donor uses a split of that exact quantity.

| Starting stacks, maximum 20 | After one transfer | Final stacks | Openings gained |
| --- | --- | --- | ---: |
| 16, 15 | 20, 11 | 20, 11 | 0 |
| 12, 12, 12 | 20, 4, 12 | 20, 16 | 1 |
| 14, 6 | 20 | 20 | 1 |

The [confirmation step](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/LoadSmith.lua#L360) checks exact quantity changes. A surviving donor must keep its identity. An emptied donor must leave its slot empty. Other slot identities and counts must agree with the previous snapshot. Confirmed merges retire affected tracking records, including child references to a vanished parent. A partial transfer does not increase the free-slot count. The operation never sorts unrelated inventory or targets the bank.

## Why Fill can finish sooner

```mermaid
sequenceDiagram
    participant P as Player
    participant L as LoadSmith
    participant B as Equipped bags
    P->>L: Request Fill
    L->>B: Submit one split
    B-->>L: Lock or bag notification
    L->>B: Check both endpoints on a later update
    alt Endpoints still locked or incomplete
        L->>L: Continue waiting within the original deadline
    else Quantities and identities match
        L->>L: Record the new single and update the dial
        L->>B: Replan before the next move
    else Conflicting data or timeout
        L-->>P: Stop and ask for an inventory check
    end
```

A bag update or lock change tells the engine **when to look**. Only the observed state can confirm success. [The scheduler](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/LoadSmith.lua#L592) combines notifications into a flag and checks it on a later frame after at least 10 ms of accumulated time. If no notification arrives, the 80 ms fallback remains. The four-second deadline is per submitted move. No automatic retry follows a refusal.

| Simulated response per move | 3.0.0 | Preview |
| --- | ---: | ---: |
| 40 ms | 1.00 s | 0.60 s |
| 100 ms | 2.00 s | 1.30 s |
| 180 ms | 3.00 s | 2.20 s |
| 500 ms | 6.92 s | 6.18 s |

These are elapsed times on a **synthetic clock** for 12 single-unit splits at 60 simulated frames per second. The simulation uses deterministic response delays and frame rounding. It cannot predict network latency or client performance. In a separate 80-slot case with 68 occupied stacks and food first, calls to the quest eligibility query dropped from 840 to 36, including the final display refresh. That figure counts one API call type, not all inventory reads.

## Reading the armor

| Zero measured openings | One opening |
| --- | --- |
| ![Full with folded tools](images/forge/full.png) | ![Open tools and one free slot](images/forge/free.png) |

*Simulated with the actual Lua and textures.* The dial measures backpack and equipped bag capacity. It has no equipment or buff detection.

- **Fire.** A [visual timer](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/Forge.lua#L102) samples a 32-frame sheet at a nominal 24 updates per second. The center fire flickers independently. The timer does no inventory work. It stops when hidden, on an unavailable reading or when an opening is detected. Reduced motion uses a still frame.
- **Tools.** At rest the tools shrink to 42% of normal size. [The chains](https://github.com/LML-Studio/Loadsmith/blob/317387f560a79e411aacf97fc994a359dfe1b5b8/LoadSmith/Forge.lua#L337) extend over 0.20 seconds. A 0.32-second grace period gives the pointer time to cross the gap before the 0.24-second retraction. Active work keeps Stop accessible. The shoulder region listens for motion and leaves clicks to the game.
- **Recovery.** Stop clears pending requests. A submitted transfer can still finish. Check the cursor and bags before trying again. Changing addon builds cannot restore a previous stack layout.

## What has been checked

The player reported a positive first run with this [runtime revision](https://github.com/LML-Studio/Loadsmith/commit/317387f560a79e411aacf97fc994a359dfe1b5b8) on WoW Forever 1.60.1.71542. The screenshots, animation, timings and detailed automated results all come from simulations. No individual native scenario is certified by that report. See the [test matrix](guide/Validation.md) and [known issues](guide/Field-notes.md).
