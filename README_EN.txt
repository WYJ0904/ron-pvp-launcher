RoN PVP Launcher v1.0.0
Standalone Edition (requires RE-UE4SS)

Adds a PVP button below Mission Editor in the Ready or Not main menu. It opens the official Mission Editor friends-only lobby and runs the game's original coffee machine easter egg on first use. The game saves the unlock and provides the maps, match settings, and multiplayer.

Tested on Windows with Ready or Not v1.6.1 The Fifth Gate (Steam Build 27084019) and RE-UE4SS v4.0.0-29 (235d248e).

Install
1. Close the game. In your Steam Library, right-click Ready or Not and choose Manage > Browse local files. The folder should contain ReadyOrNot.exe and a ReadyOrNot subfolder.
   Install the linked RE-UE4SS user build in ReadyOrNot\Binaries\Win64 if needed. The launcher activates automatically.
2. Extract this ZIP into that folder and merge the ReadyOrNot folders. Start the game through Steam.

Play
1. Wait for the game to sign in online, then select PVP in the main menu.
2. Select a map and choose or create a mission version. Under Advanced > Mission, enable Play the Mission in PvP Mode and set your match options.
3. Invite friends from the in-game lobby and start the mission using the Mission Editor controls.

Uninstall
Close the game and delete ReadyOrNot\Binaries\Win64\ue4ss\Mods\RoNPVPLauncher. The game's coffee machine unlock is stored in your save.

FAQ
Do friends need the launcher? They are expected to be able to join through the game's existing friends-only lobby. Joining from a second client has yet to be tested. The game's online, map, and DLC requirements apply.

Does it need Simple Blueprint Loader? It only needs RE-UE4SS. The tested user build is linked below.

What if the lobby does not open or the PvP setting is missing? Return to the main menu, wait for the game's online sign-in to finish, and select PVP again. Check that Mission Editor multiplayer is available. Other game builds and controller navigation have yet to be tested separately.

Known issue
An expanded submenu can overlap PVP or Options. If this happens, close the submenu to restore spacing. This was observed on the English main menu.

Release notes
v1.0.0 — Initial release.

Credits
Thanks to the RE-UE4SS maintainers and contributors and to VOID Interactive for the game and its original PvP easter egg.
RE-UE4SS project: https://github.com/UE4SS-RE/RE-UE4SS
Tested RE-UE4SS user build: https://github.com/UE4SS-RE/RE-UE4SS/releases/download/experimental2/UE4SS_v4.0.0-29-g235d248e.zip
