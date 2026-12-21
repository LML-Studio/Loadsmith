# Known issues and workarounds

**Loadsmith 2.0.1** · [Read the engineering review](https://github.com/LML-Studio/Loadsmith/pull/5) · [See current issue status](https://github.com/LML-Studio/Loadsmith/issues)

These cases were reproduced with simulated inventory and UI events. Their frequency on Forever is unknown. No item loss was observed. The two tracking cases can leave a real single in your bags that Free 1 no longer recognizes.

## If a transfer looks wrong

1. Use `/fb stop`. A move already submitted can still finish.
2. Let the bags finish updating. Check your cursor. Inspect the original stack and the new single before moving anything else.
3. If a tracked single cannot return, only combine it manually when you are sure it belongs to that stack. Avoid sorting or starting another Fill while checking.

| Symptom | What the tests found | What helps in 2.0.1 |
|---|---|---|
| [#1 · A tracked single disappears from status](https://github.com/LML-Studio/Loadsmith/issues/1) | During one refresh an equipped bag can appear to have zero slots. Reading status at that instant can remove the record. | Wait for all bags and sizes to appear before using `/fb status`. The automatic display forecast preserves the record in this case. |
| [#2 · A new single never becomes eligible](https://github.com/LML-Studio/Loadsmith/issues/2) | A split completes while its new item link is temporarily unavailable. The engine cancels before it can record the single. | Check the bag after the warning. If the item is clearly identifiable, return it manually. |
| [#3 · Fill still looks locked after a refusal](https://github.com/LML-Studio/Loadsmith/issues/3) | Without another event the tooltip can show a wait after the internal check has expired. | Wait at least four seconds and check for locks. Move the pointer off the button and back. Retry only if the inventory and cursor are clear. |
| [#4 · A shortcut is missing from the tooltip](https://github.com/LML-Studio/Loadsmith/issues/4) | The displayed name of a long numpad chord can exceed the hint limit. | Check the binding in the game's keybinding menu. The missing hint alone does not mean the key was unassigned. |

## How to read the priority

Value ranges from 1 for polish to 5 for item integrity. Effort ranges from 1 for a small local change to 5 for a redesign, including verification. Double the value and subtract effort. **P1** starts at 8, **P2** covers 4–7 and **P3** covers 3 or less. These are estimates for planning. They say nothing about how often a problem happens.

## Ideas under discussion

These are proposals for a future version. There are no commands for them in 2.0.1.

1. **Make room for three** would count ordinary openings and request only the missing number. If two are already free, a single merge is enough.
2. **Protected supplies** would let you exclude favorite stacks from Fill while still using the rest.
3. **Undo last Fill** would offer to return only the last run’s confirmed singles after rechecking each identity, position and stack limit.

[Home](Home.md) · [Troubleshooting and reporting](Troubleshooting.md) · [Run a player check](Validation.md)
