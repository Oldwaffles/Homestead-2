# Homestead

Base building and survival crafting for Arma 3, made for Antistasi Ultimate but usable in any mission. Needs CBA_A3 only.

## Stage 1 (what is in)

Shift+H opens the menu (Options > Controls > Configure Addons > Homestead).

1. Stand by a tree, open the menu and make an axe. Hold it (it is in the pistol slot), look at a trunk and click: 4 swings give 3 logs. Tall bushes give 1.
2. Make a Workbench Kit from 3 logs, go to the Place tab and put it down.
3. At the workbench: logs to planks, scrap to nails, then kits for the pieces.
4. Place tab: Q/E turn, R/F height, T snapping, left mouse places, Backspace stops.

Scrap and electrical parts come from wrecks. Materials in storage crates, unlocked vehicles and piles on the ground within 25 m count as yours.

## Folders

- `addons/main` - the mod: `config.cpp` (objects, items, recipes, shop), `ui.hpp` (menus), `functions`
- `model` - scripts that make every texture, model, icon and sound. `heroes.py` makes the detailed, painted things; `models.py` the building pieces; `anims.py` the axe swing, starting from the game's own pistol stance (each part of the body has its own track of times and values in `TRACKS`). No outside assets are used.
- `model/paint.ps1` - paints walls, floors, iron, bark and roofing with Material Maker from our own recipes in `recipes.py`, into `model/painted` (about 10 s, no window). Run `build.ps1 -Models` after it
- `build.ps1` - builds and signs `build/@Homestead`. Add `-Models` after changing anything in `model` (about 2 minutes), or `-Models -Only hs_axe` for one detailed model
- `test/run-test.ps1` - private automatic tests: `world` (server alone), `player` (joined to a server), `single` (single player), `antistasi` (campaigns and map changes), `ai` (can soldiers get in), `trees` (can every kind of tree on the map be chopped), `campaign` (plays a new Antistasi campaign from bare hands to a locked hut; `-TimeoutSeconds 480`), `big` (600 pieces: loading, saving, frame rate, what each script costs); `-Quick` with `player` tests the axe and shows the models; `-Script friends` (with `player` or `single`) repeats what went wrong in the first session with friends; `-Script swings` with `single` films the axe in slow motion into `%TEMP%\hs_test\film`. The game runs on a hidden desktop; two parts at a time at most
- `tools/check.ps1` - checks every script and `config.cpp` for mistakes with HEMTT (GPL-2.0, in `tools/hemtt`; not part of the mod)
- `keys` - `Homestead.biprivatekey` is private: never ship or share it

The other mods live in their own folders: `E:\WRX-Wagon`, `E:\Funbox-Powers`, `E:\Strange Encounters`.

## How it fits together

- Pieces inherit `HS_Piece`. `hs_kind` (floor, wall, door, fence, deco) decides how they snap, in `fn_snap.sqf`.
- Walls are 4 m wide and 3 m high, floors 0.2 m thick. A floor's origin is the middle of its top, a wall's the middle of its bottom edge.
- The server places, removes, locks, powers and saves everything. Players' machines only ask.
- Bases are saved in the server's profile as `HS_base_<map>_<Antistasi campaign id>`, or the mission's name outside Antistasi.
- Recipes are in `CfgHomestead`. A new piece needs a model, a `PIECE`, a `KIT` and a `MAKE` line.

## Learned the hard way

- Soldiers find no way into huts or yards, even through open doors and gates. One placed inside a hut walks out through its walls. That is how the game's AI finds its way.
- The game draws no light from a frozen lamp or anything attached to one, so `fn_light.sqf` puts a free light beside it.
- Many trees stand metres away from the point the map gives for them, so the axe follows the line of sight (`fn_treeAt.sqf`) and never measures to the tree's position.
- The main test map is Green Sea; `-Map Altis` picks another. It needs CUP Terrains Core and Maps, or the game stops at a missing object.
- Things that belong to the map (trees, wrecks) can't keep variables, and a fallen tree has moved. Give `nearestTerrainObjects` its last `true`, or tall trees count as far away.
- After changing a building piece's model use `-Models`, not `-Only`: that keeps every other model as it was.
- Other mods may wipe a player's scroll entries (Antistasi does after a revive), so `fn_actions.sqf` checks every second that ours are there. Never mark them as 'added once'.
- `setObjectScale` only holds on simple objects (the lantern's glow is one). The test map starts the player in the sea, where nothing can be held: move to land first.
- A container with its simulation off takes things in but never gives them out. Crates stay simulated.
- A gesture that moves the `weapon` bone drags the rifle on the back along. Two gestures: `HS_Swing` (whole body, standing still) and `HS_SwingWalk` (above the hips, or the feet would slide). A gesture counts as playing about 0.15 s longer than it lasts: tests wait for `HS_nextSwing`, not for a fixed time.
- The axe is a pistol that never fires. An action on the fire button swings it. Paint has to be about half as bright as it looks in Blender.
- The wood sheet holds ten boards, 4 m by 0.2 m each. `models.py` fits every plank to one of them, so its worn edges and nails land on the plank's own edges.
- Some maps have two identical trees on the very same spot (Green Sea does). Compare by place, not by object, when testing.
- `model/preview.py` plays a swing on a soldier in Blender in 20 seconds (side, front, own eyes): use it before filming in the game. It needs the A3OB add-on 2.5.1 (from MrClock8163 on GitHub, no longer on Blender's own site; for Blender 5 change it as in `tools/a3ob_blender5.patch`) and Arma 3 Samples (Steam, 4.3 GB). Bohemia's soldier is only for looking at: never put it in the mod.
- To compare the menu with a drawing, photograph both on the same board (`-Parts single -Script menu`): the board's light changes colors, so never judge them against the drawing itself. Text looks too wide there, because the board is square.
- Arma's own preview pictures have a light background. `test/cutout.sqf` and `tools/cutout.ps1` cut things out: one picture before black, one before gray.
- A gesture that starts while a pistol-slot tool is still being drawn, or held low, leaves it low. Wait until `slowwpst` is gone from the animation name: on the way up or down it holds both `slowwpst` and `sraswpst`, and a `CBA_fnc_waitUntilAndExecute` that starts itself again in the same frame freezes the game.
- Pictures of the hidden game's window come out black. To see a menu, draw it on a `UserTexture10m_F` board with `uiEx` and use `screenshot`.
- `hiddenSelections` needs default textures, or the piece is invisible.
- In `config.cpp`, `##` inside another macro's brackets stays in the text. The build stops if that happens.

No code or files from Epoch, Exile or other mods are used.
