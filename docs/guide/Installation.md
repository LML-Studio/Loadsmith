# Install, update or remove

**[Download Loadsmith 2.0.1.zip](https://github.com/LML-Studio/Loadsmith/releases/download/v2.0.1/Loadsmith-2.0.1.zip)** · [Release page](https://github.com/LML-Studio/Loadsmith/releases/tag/v2.0.1) · [Compatibility](Validation.md)

Use the packaged release asset. GitHub’s automatic **Source code** archives include the repository and an extra outer directory.

## First install

1. Exit WoW Forever. Open your World of Warcraft installation and locate `_forever_/Interface/AddOns/`.
2. Extract the ZIP there. Keep the folder named **FullBags**. Loadsmith uses that name to locate its textures and fonts and to load existing character data.
3. Check that the path ends in `_forever_/Interface/AddOns/FullBags/FullBags.toc`. An extra `Loadsmith-2.0.1/` or second `FullBags/` in that path will break discovery.
4. Start Forever and enable **Warplate of Burden — Loadsmith** in the AddOns list. No companion addon is required.
5. Log in and type `/loadsmith`. Hover over the number. Once the game has loaded all bags, compare `/fb status` with your backpack and equipped bags. Try the [three-slot walkthrough](Home.md) before relying on it for loot.

### Check the download

The packaged 2.0.1 ZIP is **1,203,671 bytes**. Its SHA-256 is

```text
ab638969b22030fe4a6bd5fb4ce0411cd39bed80de30f640fea4bc30e1c8573f
```

In PowerShell, open the folder containing the download and run

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\Loadsmith-2.0.1.zip'
```

Compare all 64 characters, ignoring letter case. If they differ, stop and check the asset name and version before downloading again. A match confirms the same bytes as this release reference. It cannot establish the trustworthiness of the reference itself.

The ZIP contains **27 files** in one folder. Expect three manifests, two Lua files, `Bindings.xml` and a `Media/` folder with 17 textures, two fonts and their two license files.

[See the source review checklist and reusable AI prompt](https://github.com/LML-Studio/Loadsmith/blob/main/docs/Review.md)

## Updating FullBags or Loadsmith

1. Let the queue finish. If necessary use `/fb stop`, wait for the last move and check your cursor and bags. Exit the game.
2. Back up the existing `FullBags` directory outside `AddOns`. Keep any personal edits there. Install the new folder as a complete replacement. Only one copy should remain in `AddOns`.
3. Leave the game’s saved data and keybinding files in place. Loadsmith retains the `FullBagsDB` per-character data name and both original binding IDs.
4. Reopen Forever. Check `/fb status`, the two bindings and your [language](Controls.md). Version 2.0.1 starts in English unless that character explicitly selected French. A French client alone no longer selects French.

Returning to an earlier build requires a clean copy of its folder. Close the game before swapping folders. Recheck your settings and inventory afterward. A code rollback cannot rewind bag movements.

## Hide, disable or remove

- **Hide the artwork** with `/fb hide`. Commands and keybindings still work. Use `/loadsmith` to reopen.
- **Disable** Loadsmith in the game’s AddOns list if you want to keep the files for later.
- **Remove** it by exiting the game and moving only `FullBags` out of `AddOns`. The game may retain character settings. Removing addon files leaves the actual item stacks where they are.

To consolidate tracked singles before removing the addon, use **Free 1** once per opening and check the results. Any remaining stacks can be handled with the game’s own bag controls.

[Home](Home.md) · [Controls](Controls.md) · [Troubleshooting](Troubleshooting.md)
