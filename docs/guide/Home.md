# Warplate of Burden — Loadsmith

**[Download Loadsmith 2.0.1 for WoW Forever](https://github.com/LML-Studio/Loadsmith/releases/download/v2.0.1/Loadsmith-2.0.1.zip)** · [Install or update](Installation.md) · [Release notes](https://github.com/LML-Studio/Loadsmith/releases/tag/v2.0.1)

Extract the single `FullBags` folder into `_forever_/Interface/AddOns/` with the game closed. Start Forever and type **`/loadsmith`**.

| To do this | Use this | What happens |
| --- | --- | --- |
| Occupy empty slots | **Fill** · `/fb fill` | Splits one item at a time, with food and drink first. |
| Make room for loot | **Free 1** · `/fb free` | Returns one tracked single to its original stack. Press three times for up to three slots. |
| Cancel further moves | **Stop** · `/fb stop` | Clears the queue. A move already sent may still finish. |

![English simulation of the forge showing three free slots and the folded mode](../images/anatomy.png)

## Your first three slots

Try this out of combat, with an empty cursor. Start with exactly three empty general slots, no empty specialty slots and one eligible four-piece stack of food as your only splittable stack.

| Step | Food in those four slots | Free slots |
| --- | --- | ---: |
| Before Fill | `4` · empty · empty · empty | 3 |
| Fill finishes | `1` · `1` · `1` · `1` | 0 |
| First Free 1 confirmed | `2` · `1` · `1` · empty | 1 |
| Two more confirmed | `4` · empty · empty · empty | 3 |

This example shows quantities. The order of the returned singles can vary. Leave your bags alone while moves settle. **Free slots stay open** until you collect something, move items yourself or ask Loadsmith to fill again.

The fire at **0 FULL** means every measured slot is occupied. Loadsmith does not inspect your chest piece or verify a Strength bonus. If the forge reads **3 FREE** and **0 GENERAL**, all three openings are specialized. Hover over **Free 1** to see which type of slot it expects to open next.

## Field guide

| I want to… | Read |
| --- | --- |
| Choose keys, switch languages, shrink or hide the forge | [Controls and display](Controls.md) |
| Find out why a move stopped or a button is locked | [Troubleshooting](Troubleshooting.md) |
| Understand what can be split and merged | [Inventory and queue](Inventory.md) |
| Check build coverage or test the addon in game | [Compatibility and validation](Validation.md) |
| Check known issues, workarounds and proposed features | [Field notes](Field-notes.md) |

English is the default. Use `/loadsmith lang fr` for French or `/loadsmith lang en` for English.

**Developer** · Mini II - Forever - PvE · [Review an addon safely](https://github.com/LML-Studio/Loadsmith/blob/main/docs/Review.md) · [Source](https://github.com/LML-Studio/Loadsmith/tree/main/FullBags) · [Issues](https://github.com/LML-Studio/Loadsmith/issues)
