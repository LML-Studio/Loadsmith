# Forge preview · Choose what to split

**[Review the changes](https://github.com/LML-Studio/Loadsmith/pull/6) · [Tested source](https://github.com/LML-Studio/Loadsmith/commit/317387f560a79e411aacf97fc994a359dfe1b5b8) · [Published 3.0.0 ZIP](https://github.com/LML-Studio/Loadsmith/releases/download/v3.0.0/LoadSmith-3.0.0.zip)**

The features on this page are in review. The published 3.0.0 ZIP still uses the [original controls](Controls.md). [Check which build you have](Installation.md).

![Simulated LoadSmith forge. Hovering extends both chains. Free 1 opens one slot and the flames go out. Fill brings them back.](../images/forge/preview.gif)

*Simulated with the preview’s Lua and artwork. [Watch in compact mode](../images/forge/compact.gif) · [Français](../images/forge/fr.gif) · [Français compact](../images/forge/compact-fr.gif).*

## Before you loot

Open the forge with `/lsm`. Hover over the armor to bring the tools out. For a single opening, click **Free 1** on the right. Press it three times in quick succession for up to three openings. Each return needs a tracked single and room in its original stack. The openings stay free until you use them or request **Fill** again.

| At rest | On hover |
| --- | --- |
| ![Simulated full forge with the tools tucked into the armor](../images/forge/full.png) | ![Simulated forge with chains extended and both buttons at normal size](../images/forge/open.png) |

The flames follow **zero measured openings**. LoadSmith does not inspect Warplate of Burden or confirm the Strength bonus. If space opens, check **GENERAL** before looting. Some free slots can accept only specific items.

## Pick a favorite for Fill

1. Leave combat, clear your cursor and wait for any current operation to finish.
2. **Shift + left-click the center number**. Choose an item from your bags. The arrows let you page through longer lists.
3. Click **Fill**. Your choice takes priority whenever a compatible opening and eligible stack are available.

![Simulated picker with Cloth selected and 15 units available to split](../images/forge/picker.png)

*Simulated picker with substitute item icons. The game supplies the actual icons.*

In this example, the cloth stacks contain 12 and 5 pieces. They show **+15**. One piece stays in each original stack. Actual splits also depend on available slots.

LoadSmith remembers the item type for this character. When it cannot use that item, it tries food and drink, then other eligible items. Select **Auto** to clear the preference. Selecting a row never starts a transfer by itself.

## Clean up after a run

> **Stack All can combine items you split by hand.** If those separate stacks matter, use ordinary **Free 1** instead.

![Simulated right tool showing Stack All and the manual-stack warning](../images/forge/stack.png)

Hold Shift over the right tool until it reads **STACK ALL**. Left-click once with Shift still held. This works even when there are no tracked singles. It combines eligible partial stacks in your backpack and equipped bags without sorting unrelated items or touching the bank.

For items that stack to 20, two piles of 16 and 15 become 20 and 11. The merge succeeds and both slots remain occupied. Three piles of 12 become 20 and 16, freeing one slot.

**Stop** or `/lsm stop` cancels the remaining work. A submitted move can still finish. Check the bags before trying again. [How the queue works](Inventory.md) · [Troubleshooting](Troubleshooting.md) · [Test coverage](Validation.md)


[Engineering notes and timing diagrams](https://github.com/LML-Studio/Loadsmith/blob/main/docs/Forge-engineering.md) · [32 reproducible regression cases](https://github.com/LML-Studio/Loadsmith/tree/da9fbe4c1996a6a1a84b702d3360d87ab3a9aa6f/tests)
