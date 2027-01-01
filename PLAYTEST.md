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

## First test with friends (Green Sea, Antistasi, hosted by a friend, 1 Jan 2027)

Only written down, nothing is worked on until Matt says so.

25. Seen on Matt's screen at 02:47: "1 (Sean) No ammo" in the chat, twice. More likely the friend's shotgun than the axe: spent shells lay on the ground and "Low ammo" came up too. Not confirmed.
26. Seen working between two real players (02:49): Matt saw the friend's swings, the axe in both hands, the tree falling and a log lying there.
27. Seen: while the friend swings, the shotgun on their back swings about, once lying flat across the top of the backpack. Looks like the swing animation moves the slung weapon too. Cause not looked into. **Matt (03:26) sees it too, also when friends just move with the axe, not only when they swing**, so check the axe's carrying pose as well as the swing. Still to check: does it happen with the axe put away?
28. **Matt (03:16): can't take things out of a storage crate after putting them in.** Our HS_Crate, next to the workbench in the castle, friend hosting, "No ammo" on screen again. Seen on screen: the crate opens and lists everything (69 planks, 15 scrap, 3 parts, 6 logs, 12 nails, axe, workbench kit), so nothing is lost. Likely cause: fn_placeRequest.sqf and fn_load.sqf switch simulation off for all furniture, the crate included, and a Bohemia forum post (topic 188966) reports the same fault for ammo boxes with simulation off. Not proven yet. Fix to try: leave simulation on for anything with hs_store, in both files. Our tests never took an item out through the inventory screen, so add that test, as host and as a joined player.
29. **Matt (03:23): the code lock disappeared after crafting it.** Likely: no room in the pack, so fn_give.sqf put it in the storage crate without saying so, and because of item 28 it can't be taken out. Fitting a lock only looks at what you carry. Not confirmed (Matt to look for a Code Lock in the crate). To fix: always say where a crafted item went (pack, crate or ground), and let Fit code lock use one from a crate close by, as crafting and placing already do.
30. **Matt (03:25): the gate can be placed but not opened; the lantern can be placed but not turned on.** Not explained yet. Suspect for both: after dying, the scroll-menu entries are gone. fn_actions.sqf marks the player with hs_actions and skips a marked one; the game may copy that mark to the new body but not the entries. Crafting and placing go through Shift+H and would still work. Separately, a lantern lights itself when placed but its light doesn't show in daylight (setLightDayLight false), so by day it looks dead. Ask: did Matt die, and does any Homestead entry still show in the scroll menu?
31. Matt again: the crafted code lock is not in the backpack and not in the Place tab. A lock is never listed under Place, it is fitted by looking at a door, gate or crate; that isn't clear to a player. See 29.
32. **Matt (about 03:28): the missing code locks (more than one) suddenly showed up after about 4 minutes.** So they were not lost, only late to appear. **They showed up in the shirt Matt was wearing**, so the crate explanation in 29 was wrong for these: fn_give.sqf did add them to the player, and the inventory showed them about 4 minutes late. Cause unknown. It may be connected to 28 (things taken from the crate not arriving): check whether those arrive late too before settling on the frozen crate as the cause. Test as a joined player on a hosted game: craft, then time when the item shows in the inventory screen and in `items player`.
33. **Matt (about 03:30): the floodlight doesn't work.** Not explained yet. It needs a running, fuelled generator in range, and like the lantern its light doesn't show in daylight. Ask: is there a generator, is it running, does the scroll menu show anything on either? If the scroll entries are gone (30), the generator can't be fuelled or started at all. Either way the game should say why a lamp is dark ("No power: needs a running generator").
34. **Matt (about 03:31): a friend got a code lock onto a door, but only that friend can scroll and use it; nobody else gets any entry.** By design the others should see Open and Enter code. Same fault as 30 (gate, lantern) and maybe 33: our scroll entries are missing for some players. Strong lead: a comment in Antistasi Ultimate's bazaar.pbo says removeAllActions runs on the player every time they are downed and picked up, and fn_actions.sqf never puts ours back because the hs_actions mark is still on the player. Fix to try: no mark; check every second or so that our entries still exist (actionIDs) and add them again if not. Tests to add: entries come back after removeAllActions, after death, and for a joined player. Ask: were the ones without entries knocked down or killed, and the one friend not?
35. **Matt, after the session (game closed 03:39): Sean, the host, could do everything** that failed for the others: fit a lock, enter a code, unlock, unlock for everyone, open the gate, and get the lantern's entries. So 30 and 34 hit the joined players only, or only those who had been knocked down. Test both: a joined player who was never down, and one who was.
36. **The lantern gave no light for Sean either** when switched on. By design it needs no generator (Matt wants it that way too) but its light doesn't show in daylight. Fix: make a lit lantern clearly visible by day as well, and check its light at night as host and as joined player.
37. Matt: everything felt decent, still some bugs, wants more polish. Asked how perfect stage 1 has to be before it counts as ready. Proposed, **not agreed yet**: ready = everything works for every player, nothing looks broken, one more session with friends without a serious fault. Small refinements go on a list for the polish stage.

### What was done about it (1 Jan 2027, not yet tried by Matt)

- 30, 34: proven and fixed. The entries are checked every second and put back. Tested after removeAllActions and after death, as a joined player.
- 28: proven and fixed. The same crate gives a rifle out when simulated and refuses when frozen. Crates are no longer frozen. Saved bases get this too when they load.
- 29, 31, 32: a made item is there within 0.1 s in the test, so the 4 minutes were not reproduced. The inventory shows one container at a time, so the lock may have been in the uniform all along. The game now says where each item went, and a lock in a crate close by can be fitted straight away.
- 33, 36: a dark floodlight offers "No power: why?", an empty generator "No fuel: how to fill it", and a lit lantern has a bright spot you can see by day.
- 27: the old swing moved the weapon bone, which is what a slung rifle hangs on. The new swings keep it on the back.
- 25 ("No ammo"): not explained, not worked on.
- 37: Matt picked B (from the side) and asked for more movement and flow in both views. Done: hips, back, hands and axe head each have their own timing, the legs bend with the feet planted, and the blade bites and is worked loose (`pictures/axe_swing_final.mp4`). Matt liked it and asked for a more downward arc, less stiffness and more feel in the turn from upright to flat, still landing level. Done: the axe starts higher, falls on a slant, the wrists lay it flat in the last 0.06 s, and the shoulders reach after the hands (`pictures/axe_swing_v2.mp4`). Matt: still stiff, too much back and forth in the chest, not enough down; more like a baseball bat. Third round: the back turns round the spine instead of an upright line (chest 9 cm fore and aft, was 26), wider sweep, no pause at the top. Two versions filmed (`pictures/axe_swing_v3_A_B.mp4`): A wide (in `model/anims.py` and the build), B steeper (`build/anims_swing_B.py`). **Matt chose A.**

## Menu (Matt, 1 Jan 2027)

Matt wants it crisper and sleeker, tabs with small clean icons instead of one long list (more buildables are coming), and feels something is off about the place menu.

Found by reading the code, not yet confirmed by Matt:
- The Place tab only lists kits you already carry, so it is often empty, and it never shows a code lock (that is fitted with a scroll option).
- Craft and place are two separate lists of the same things: make it in one, find it again in the other. After crafting, the menu comes back on Craft.
- Every item has the same text there, "Pieces snap to each other", also furniture, which does not snap.
- No groups, though the recipes have a group in config. Pictures of generator, floodlight, lantern, table and chair are photos from the game, the rest are ours.
- Placing ends when the kits run out, without saying so.

Three designs drawn (`pictures/menu_design_*.jpg`, source in `build/work/menu_designs`) plus a bar for placing. One menu for both: each thing has Craft and Place. **Matt chose design 1 (tiles, tabs down the side).**

What Matt really meant by "off": how placing fits with the rest. "If I am building a big base and craft some walls, then walk outside of my workbench area?" Crafting works only within 6 m of a workbench, so a big base means walking back and forth with a few heavy kits at a time. Proposed: near a workbench (about 50 m) building pieces are placed straight from planks, each click takes its planks from you and the crates in that area; kits stay for building away from a workbench. Matt is not sure: keep the idea, look for ways without extra workbenches (see the ideas at the end of PLAN.md).

**Open: one campaign test run of five failed (1 Jan 2027, swing A).** Right after the workbench was placed, both it and the car with the logs were out of the player's reach for the rest of the run, and the player later died although the test makes them invulnerable. The four runs after it passed (29 of 29). Not explained; the best guess is that the player was moved or respawned. `test/campaign.sqf` now writes lines starting with `watch:` for sudden moves, deaths and a missing bench: read those if it happens again.

Matt then agreed to the whole building system (hammer, frames, small kits, pallets on trucks, scaffold): see the end of PLAN.md.

## Step 1 so far (1 Jan 2027)

- Matt on the menu: should look exactly like the drawing (`pictures/menu_v2_building.jpg`), colors too. Done: same places, sizes and colors; only the lettering differs (the drawing used a Windows font that can't be shipped).
- Matt on the hammer: claw hammer without wood out of the top; no head shake in first person, more swing, left hand not used at all. Done: eyes move under 1 cm (was 9), 0.9 s a blow, the left arm hangs while the hammer is out. Waiting for Matt's word on the second film.
- The frames are modelled but can't be built with yet.
