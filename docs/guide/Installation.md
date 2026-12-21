# Install, update or remove

**[Download LoadSmith-3.0.0.zip](https://github.com/LML-Studio/LoadSmith/releases/download/v3.0.0/LoadSmith-3.0.0.zip)** · [Release page](https://github.com/LML-Studio/LoadSmith/releases/tag/v3.0.0) · [Compatibility](Validation.md)

Use the packaged release asset. GitHub’s automatic **Source code** archives include the repository and an extra outer directory.

## First install

1. Exit WoW Forever. Open your World of Warcraft installation and locate `_forever_/Interface/AddOns/`.
2. Extract the ZIP there. Keep the folder named **LoadSmith** so the game can find the manifests, textures and fonts.
3. Check that the path ends in `_forever_/Interface/AddOns/LoadSmith/LoadSmith.toc`. An extra `LoadSmith-3.0.0/` or second `LoadSmith/` in that path will break discovery.
4. Start Forever and enable **LoadSmith** in the AddOns list. No companion addon is required.
5. Log in and type `/loadsmith`. Hover over the number. Once the game has loaded all bags, compare `/lsm status` with your backpack and equipped bags. Try the [three-slot walkthrough](Home.md) before relying on it for loot.

### Check the download

The packaged 3.0.0 ZIP is **1,204,077 bytes**. Its SHA-256 is

```text
f53785fda22ffe6b454b35b84523facba3d66bb7ea8ae24f1f4768cd74be651d
```

In PowerShell, open the folder containing the download and run

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\LoadSmith-3.0.0.zip'
```

Compare all 64 characters, ignoring letter case. If they differ, stop and check the asset name and version before downloading again. A match confirms the same bytes as this release reference. It cannot establish the trustworthiness of the reference itself.

The ZIP contains **27 files** in one folder. Expect three manifests, two Lua files, `Bindings.xml` and a `Media/` folder with 17 textures, two fonts and their two license files.

[See the source review checklist and reusable AI prompt](https://github.com/LML-Studio/LoadSmith/blob/main/docs/Review.md)

## Identify the Forge preview

The [preview under review](https://github.com/LML-Studio/Loadsmith/pull/6) shares the 3.0.0 version number. Its AddOns notes begin with **LOCAL TEST**. The preview folder contains **28 files**, including `Media/Embers.tga`. The published release contains 27. The checksum above applies only to the published ZIP.

If you are reviewing the [preview code](https://github.com/LML-Studio/Loadsmith/commit/317387f560a79e411aacf97fc994a359dfe1b5b8), finish pending transfers and close the game before switching builds. Keep a backup of your current addon and per-character settings. Replace the complete `LoadSmith` folder with the single reviewed folder of that name. The game only needs the addon folder. Keep the project’s documentation and tests outside `AddOns`.

**To return to the release**, close the game, move the preview folder outside `AddOns` and extract a fresh copy of the published ZIP. The builds share the same per-character save. Leave it in place and check your inventory before using **Fill**. Replacing the addon cannot undo a merge or recreate a manually separated stack. [What to check in the preview](Forge-preview.md)

## Upgrading to LoadSmith 3

**Moving from version 1 or 2?** The addon folder, saved variable and keybinding IDs have changed. The new addon does not import older preferences, bindings or tracked singles automatically.

1. Before switching, finish any pending move. Use **Free 1** in the previous version for each tracked single you want to return. Check your bags and note your keys, display preferences and language.
2. Close Forever. Back up the previous addon and your settings. Move the entire previous addon folder outside `AddOns`. Leave private saves intact. Installing both copies can cause command conflicts.
3. Extract only `LoadSmith/` from the new ZIP. Confirm the folder and manifest match the first-install instructions above.
4. Enable **LoadSmith**, assign two free keys if desired and update your macros to use `/loadsmith` or `/lsm`. English is the default. Select French with `/lsm lang fr`. Check your bags before starting a new Fill.

**Already using version 3?** With the game closed, back up and replace the complete `LoadSmith` folder. Leave your character saves and bindings in place. Check your settings when you return.

**Rollback.** Close Forever and restore the previous addon from your backup. Keep only one version in `AddOns`. Recheck its settings and inventory before issuing a command. Changing versions cannot rewind bag movements.

## Hide, disable or remove

- **Hide the artwork** with `/lsm hide`. Commands and keybindings still work. Use `/loadsmith` to reopen.
- **Disable** LoadSmith in the game’s AddOns list if you want to keep the files for later.
- **Remove** it by exiting the game and moving only `LoadSmith` out of `AddOns`. The game may retain character settings. Removing addon files leaves the actual item stacks where they are.

To consolidate tracked singles before removing the addon, use **Free 1** once per opening and check the results. Any remaining stacks can be handled with the game’s own bag controls.

[Home](Home.md) · [Controls](Controls.md) · [Troubleshooting](Troubleshooting.md)
