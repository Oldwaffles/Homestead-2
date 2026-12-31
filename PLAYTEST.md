# Playtest notes

What Matt finds while trying each stage. Only written down here: nothing is worked on until Matt says so.

## Stage 1 (Antistasi Altis, hosted from the game, full mod list, started 31 Dec 2026)

1. **Can't chop a tree.** Open, cause not looked into.
   - Matt: "For some reason I can't chop this tree."
   - Seen at the time: the snapshot showed the Commander Menu's map, not the tree. Player near HQ, east of the fuel station.
   - Not known yet: whether an axe was carried, whether "Chop tree" was missing or did nothing, and what kind of tree it was.
   - From the game's log: 3 trees were felled and 1 piece was placed that session (00:47 to 00:59), with no Homestead script errors. So chopping works on some trees, and this may be about certain trees or where the player stands.
2. **Not actually looking at the tree.** Open.
   - Matt: "I'm not actually looking at the tree."
   - Taken to mean that the tree being chopped isn't the one under the crosshair. To confirm.
   - How it works now: the mod picks the nearest tree within 3 m of a spot just in front of the player, wherever they look.
3. **Wanted: a real axe in the hands, swung with left click.** Replaces the scroll-menu "Chop tree" and the canned animation.
4. **Wanted: logs as things you haul.** They fall on the ground, or go straight into the backpack as an item, with a limit on how many you can carry, so bringing a car and loading it up is worth doing. Not super heavy.
   - How it works now: logs already go into the inventory as items (weight 60 each) and what doesn't fit drops on the ground. No other limit.
   - To check when this is worked on: loading and unloading a car, and whether the workbench should count logs in a car parked nearby (now it only counts carried items and storage crates).
5. **Wanted: the axe goes in the handgun slot,** like a physical weapon. Belongs with 3.
6. **Wanted: better models than plain blocks,** for example the code lock and the workbench.

Matt said to start on 1 to 6 on 31 Dec 2026.

7. **Loading a truck stays plain Arma:** no special load or unload action; logs go from the backpack into the truck through the normal inventory (Matt, 31 Dec 2026).

## Done on 31 Dec 2026 (waiting for Matt to try)

- 1 and 2: fixed. Many trees stand metres away from the point the map gives for them, so the old check missed them. The axe now hits the trunk you look at. All kinds of tree on Altis passed; tall bushes give 1 log; reeds and thistles are left out.
- 3 and 5: the axe is in the pistol slot, swung with the fire button. Tests trigger the swing by script; a real mouse click still has to be tried.
- 4 and 7: logs are heavier (80). Assault pack holds 2, Kitbag 3, Carryall 4, Bergen 6, an empty offroad 31. The rest falls on the ground. Crafting also uses unlocked vehicles within 25 m.
- 6: new models for the workbench, crate, code lock, axe, log, planks, kits, nails, scrap, parts and fuel can. Walls, floors, doors and gates are unchanged.

## Second playtest (Antistasi Tanoa, 31 Dec 2026, 01:39 to 02:04), done the same night, waiting for Matt to try

8. **Spamming left click hit twice without a swing.** Fixed: a hit only counts while the swing is playing. The swing is shorter (0.76 s, was 0.95).
9. **Could not place things while holding the axe.** Fixed: while you carry a piece, the click places it.
10. **Emptied wrecks stayed.** Fixed: after 3 salvages the wreck goes. The map's own wrecks never kept count before. Saved with the base.
11. **Some felled trees stayed.** Fixed: every felled tree goes 6 seconds after it is cut.
12. **No code lock to see, no way to lock.** Fixed: a keypad on doors (both sides), gates and crates, red LOCKED or green OPEN. Entries: Lock, Unlock for everyone, Change code, Take off code lock.
13. Found while testing: the axe could not be made under tall spruces. Fixed.

(The two kinds of tree on Green Sea that were left open here: see 20 and 21.)

Main test map: Green Sea (Matt, 31 Dec 2026). It needs CUP Terrains Core and Maps.

## Textures and own playtest (31 Dec 2026, Matt away), waiting for Matt to look

- New surfaces for walls, floors, doors, gates, beams, iron, bark and roofing, painted by Material Maker from recipes of our own (`model\recipes.py`). Every plank gets its own board, with worn edges, knots, cracks and nails.
- Played a new Antistasi campaign on Green Sea by script, from bare hands to a locked hut.
14. Found: with a full pack, new planks and scrap drop on the ground, and the crafting menu did not count them, so they seemed lost. Fixed: piles on the ground close by count too.
15. Found: a crate unlocked for everyone could be opened by everyone, but its materials did not count for their crafting. Fixed; not tried with two players.
16. Found: looking straight across a floor, a wall could snap to the wrong side, and a roof could lie on the ground beside the hut. Fixed: the spot in your line of sight wins, walls prefer something under them, roofs only go on top of walls.
17. Found: the hs_x_ca.paa warnings were ours after all: the axe's picture in the inventory. Fixed.
18. Found: double-clicking something you could not afford ran the whole bar and then failed. Fixed.
19. The axe's reach is a little wider, for thin trunks.

## Polishing stage 1 (31 Dec 2026, Matt away), waiting for Matt to look

20. Found: in thick woods the axe could take a tree behind the one in front of you. Fixed: the nearest one counts.
21. Not a fault: Green Sea has places with two identical trees on the very same spot. You cut one and its twin is still standing, so it looks as if the tree did not fall. Cut again. Both are gone after a restart.
22. Big base: 60 locked huts, 600 pieces. Finding where a piece snaps was the slowest thing; it now runs 20 times a second instead of every frame, and looks things up once.
23. Scripts are now checked by HEMTT (`tools/check.ps1`).
24. Found: with the menu opened on Place, the Craft tab could stay lit too. Fixed.

All test suites passed on this build (214 checks). The build from before polishing is in `build\@Homestead_before_polish`.

Only a person can check:
- a real left click: swinging the axe, placing a piece
- the axe's picture in the pistol slot of the inventory
- two real players: a crate unlocked for everyone, a friend entering the code
- the full mod list

Cosmetic, left as it is: the generator, floodlight, lantern, table and chair kits show the game's own photos, with a beige background.
