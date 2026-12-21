# Fixes and recovery

**LoadSmith 3.0.0** · [Regression tests](https://github.com/LML-Studio/LoadSmith/tree/v3.0.0/tests) · [Report history](https://github.com/LML-Studio/LoadSmith/issues)

## What changed

The four problems below were reproduced in simulation before the fixes. The corrected ZIP passed the regression tests. Real-client timing and input still require [in-game verification](Validation.md).

| Situation | Expected in 3.0.0 | If the problem persists |
|---|---|---|
| [#1 · Status during a bag refresh](https://github.com/LML-Studio/LoadSmith/issues/1) | The count can temporarily drop, but checking status keeps the recorded singles. | Let the bag return. A moved single or a genuinely replaced bag still prevents a merge. |
| [#2 · A split appears before its link](https://github.com/LML-Studio/LoadSmith/issues/2) | LoadSmith waits for a matching link on the same single, within the original four seconds. | A timeout or a different item stops the run. Check both stacks before deciding whether to combine them manually. |
| [#3 · Locked tool after a refusal](https://github.com/LML-Studio/LoadSmith/issues/3) | The visible tool rechecks the wait without requiring the pointer to move. It never retries by itself. | Check for a real item lock, combat or an occupied cursor. Once the tool is available, use a fresh click. |
| [#4 · Long numpad shortcut](https://github.com/LML-Studio/LoadSmith/issues/4) | Operator keys get short hints in both languages. | Check the assigned chord in Key Bindings. Very long, uncommon names can still exceed the available space. |

## If a transfer looks wrong

1. Use `/lsm stop`. A move already submitted can still finish.
2. Let the bags settle. Check the cursor, the original stack and the single before taking another action.
3. Only combine a single manually if you know where it belongs. A code update cannot reconstruct a record that was already lost.
4. If the issue recurs, follow the [reporting guide](Troubleshooting.md).

## How to read the priority

Value ranges from 1 for polish to 5 for item integrity. Effort ranges from 1 for a small local change to 5 for a redesign, including verification. Double the value and subtract effort. **P1** starts at 8, **P2** covers 4–7 and **P3** covers 3 or less. These are estimates for planning. They say nothing about how often a problem happens.

## In review · Forge preview

The [draft pull request](https://github.com/LML-Studio/Loadsmith/pull/6) adds a community-requested choice of which item to split first. The same preview introduces **Stack All**, an animated full-inventory signal, tools that extend on hover and earlier checks for confirmed transfers. These changes are separate from the four release fixes above. [See the gestures and their limits](Forge-preview.md).

**Protect deliberate splits.** Plain **Free 1** still returns only tracked singles. Shift-clicking the right tool can also merge stacks you separated yourself. Choosing a preferred item for **Fill** does not exclude other items from **Stack All**.

## Ideas under discussion

These are proposals for a future version. There are no commands for them in 3.0.0.

1. **Make room for three** would count ordinary openings and request only the missing number. If two are already free, a single merge is enough.
2. **Protected supplies** would let you exclude favorite stacks from Fill while still using the rest.
3. **Undo last Fill** would offer to return only the last run’s confirmed singles after rechecking each identity, position and stack limit.

[Home](Home.md) · [Troubleshooting and reporting](Troubleshooting.md) · [Run a player check](Validation.md)
