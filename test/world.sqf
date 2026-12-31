// Server alone: rules that need no player.
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
private _limit = time + 40;
waitUntil { sleep 0.2; HS_loaded || time > _limit };
["the mod starts", HS_loaded, HS_saveName] call HS_check;
{ deleteVehicle _x } forEach HS_pieces;
HS_pieces = [];
HS_trees = [];

// a flat field
private _f = [];
for "_i" from 1 to 8000 do {
    private _c = [random worldSize, random worldSize, 0];
    if (!surfaceIsWater _c && { (_c isFlatEmpty [12, -1, 0.06, 25, 0, false]) isNotEqualTo [] }) exitWith { _f = _c };
};
["a flat field is found", _f isNotEqualTo [], str _f] call HS_check;
private _z = (getTerrainHeightASL _f) + 0.5;
private _at = [_f select 0, _f select 1, _z];
private _bob = (createGroup independent) createUnit ["I_Soldier_F", _f, [], 0, "NONE"];
_bob disableAI "MOVE"; _bob allowDamage false;
removeAllWeapons _bob;
private _put = {
    params ["_class", "_spot"];
    private _d = _spot select 1;
    [_bob, _class, "HS_Kit_" + (_class select [3]), _spot select 0, [sin _d, cos _d, 0], [0, 0, 1]] call HS_fnc_placeRequest
};
private _base = ["HS_Foundation", [_at, 30]] call _put;
["a foundation can be placed", !isNull _base && { (getPosWorld _base) vectorDistance _at < 0.02 }, str ((getPosWorld _base) vectorDiff _at)] call HS_check;
["it is registered once", { _x == _base } count HS_pieces == 1, str (HS_pieces apply { typeOf _x })] call HS_check;

// a hut, every piece found by the snapping code
private _w = { _base modelToWorldWorld _this };
private _walls = [];
{
    _x params ["_class", "_side", "_turned"];
    private _spot = [_class, (_side vectorAdd [0, 0, 1.4]) call _w, 0, _turned] call HS_fnc_snap;
    if (_spot isEqualTo []) then { [_class + " snaps to the floor", false] call HS_check } else {
        private _p = [_class, _spot] call _put;
        _walls pushBack _p;
        private _off = _base worldToModel ASLToAGL getPosWorld _p;
        [_class + " snaps to the floor's edge", _off distance _side < 0.05, str _off] call HS_check;
    };
} forEach [["HS_Doorway", [0, -2, 0], false], ["HS_Wall", [2, 0, 0], false], ["HS_Wall", [0, 2, 0], false], ["HS_Wall", [-2, 0, 0], true]];
private _taken = ["HS_Wall", [0, 2, 1.4] call _w, 0, false] call HS_fnc_snap;
["it does not offer a spot that is taken", _taken isEqualTo [] || { ((_taken select 0) distance ([0, 2, 0] call _w)) > 0.6 }, str _taken] call HS_check;
private _spot = ["HS_Door", [0, -2, 1.1] call _w, 0, false] call HS_fnc_snap;
private _door = if (_spot isEqualTo []) then { objNull } else { ["HS_Door", _spot] call _put };
["the door snaps into the doorway", !isNull _door && { (getPosWorld _door) distance ([0, -2, 0] call _w) < 0.05 }] call HS_check;
_spot = ["HS_Roof", [0, 0.6, 3.2] call _w, 0, false] call HS_fnc_snap;
private _roof = if (_spot isEqualTo []) then { objNull } else { ["HS_Roof", _spot] call _put };
["the roof snaps on top of the walls", !isNull _roof && { (getPosWorld _roof) distance ([0, 0, 3.2] call _w) < 0.05 }, str (_base worldToModel ASLToAGL getPosWorld _roof)] call HS_check;
_spot = ["HS_Foundation", [4, 0.5, 0] call _w, 0, false] call HS_fnc_snap;
private _base2 = ["HS_Foundation", _spot] call _put;
["a second foundation lines up", (getPosWorld _base2) distance ([4, 0, 0] call _w) < 0.05] call HS_check;
_spot = ["HS_Wall", [0, 2, 4.7] call _w, 0, false] call HS_fnc_snap;
["a wall snaps on the roof for a second storey", _spot isNotEqualTo [] && { (_spot select 0) distance ([0, 2, 3.2] call _w) < 0.05 }] call HS_check;
// perimeter
private _far = (_f getPos [25, 80]); _far set [2, getTerrainHeightASL _far];
private _p1 = ["HS_Palisade", [_far, 10]] call _put;
_spot = ["HS_Palisade", _p1 modelToWorldWorld [4, 0, 1.2], 10, false] call HS_fnc_snap;
["perimeter walls join end to end", _spot isNotEqualTo [] && { ((_spot select 0) distance2D (_p1 modelToWorldWorld [4, 0, 0])) < 0.05 }, str _spot] call HS_check;
if (_spot isNotEqualTo []) then { ["HS_Palisade", _spot] call _put };
_spot = ["HS_Gate", _p1 modelToWorldWorld [-5.9, 0, 1.2], 10, false] call HS_fnc_snap;
["the gate joins the wall", _spot isNotEqualTo [] && { ((_spot select 0) distance2D (_p1 modelToWorldWorld [-5.9, 0, 0])) < 0.05 }] call HS_check;
private _gate = ["HS_Gate", _spot] call _put;
_spot = ["HS_Palisade", _p1 modelToWorldWorld [3.4, 1.4, 1.2], 55, false] call HS_fnc_snap;
["walls can turn corners at an angle", _spot isNotEqualTo [] && { abs (((_spot select 1) - 55 + 540) % 360 - 180) < 8 }, str _spot] call HS_check;

// standing on things, and walls that stop people
private _jim = (createGroup independent) createUnit ["I_Soldier_F", [0, 0, 0], [], 0, "NONE"];
_jim setPosASL ([0.5, 0.5, 3.6] call _w);
private _tom = (createGroup independent) createUnit ["I_Soldier_F", [0, 0, 0], [], 0, "NONE"];
_tom setPosASL ([0.3, 0.3, 0.1] call _w);
sleep 2.5;
["you can stand on the roof", abs ((_base worldToModel ASLToAGL getPosASL _jim) select 2) - 3.2 < 0.15, str (_base worldToModel ASLToAGL getPosASL _jim)] call HS_check;
["you can stand on the floor", abs ((_base worldToModel ASLToAGL getPosASL _tom) select 2) < 0.15, str (_base worldToModel ASLToAGL getPosASL _tom)] call HS_check;
["a closed door blocks the view", lineIntersects [[0, -4, 1.2] call _w, [0, 0.5, 1.2] call _w, _tom, _jim]] call HS_check;
// materials in crates

private _side = _f getPos [12, 200]; _side set [2, getTerrainHeightASL _side];
_bob setPosASL (_side vectorAdd [1.5, 0, 0]);
private _box = ["HS_Crate", [_side, 0]] call _put;
["the crate is empty when made", (itemCargo _box) isEqualTo []] call HS_check;
_box addItemCargoGlobal ["HS_Plank", 10];
_box addItemCargoGlobal ["HS_Nails", 3];
sleep 0.3;
[_bob, [["HS_Plank", 4], ["HS_Nails", 9]], 1] call HS_fnc_consume;
["too few nails: nothing is taken", count itemCargo _box == 13, str getItemCargo _box] call HS_check;
[_bob, [["HS_Plank", 4], ["HS_Nails", 1]], 2] call HS_fnc_consume;
["materials come out of the crate", ({ _x == "HS_Plank" } count itemCargo _box) == 6 && { ({ _x == "HS_Nails" } count itemCargo _box) == 2 }, str getItemCargo _box] call HS_check;

// power
private _gen = ["HS_Generator", [_side vectorAdd [3, 3, 0], 0]] call _put;
private _lamp = ["HS_Floodlight", [_side vectorAdd [6, 3, 0], 0]] call _put;
private _lantern = ["HS_Lantern", [_side vectorAdd [6, 6, 0], 0]] call _put;
["no power without a running generator", !(_lamp getVariable ["hs_lit", true])] call HS_check;
["a lantern needs no generator", _lantern getVariable ["hs_lit", false]] call HS_check;
["HS_set", [_gen, "hs_fuel", 1]] call CBA_fnc_localEvent;
["HS_set", [_gen, "hs_on", true]] call CBA_fnc_localEvent;
["a running generator lights the floodlight", _lamp getVariable ["hs_lit", false]] call HS_check;
sleep 6;
private _fuel = _gen getVariable ["hs_fuel", 1];
["it burns fuel", _fuel < 1 && _fuel > 0.99, str _fuel] call HS_check;
_gen setVariable ["hs_fuel", 0.0001, true]; sleep 6;
["and stops when it is empty", !(_gen getVariable ["hs_on", true]) && { !(_lamp getVariable ["hs_lit", true]) }] call HS_check;

// damage
private _hurt = _f getPos [60, 260];
private _wallAt = { private _p = _hurt getPos [_this, 90]; _p set [2, getTerrainHeightASL _p]; ["HS_Wall", [_p, 0]] call _put };
private _shot = 0 call _wallAt;
private _nade = 40 call _wallAt;
private _boom = 80 call _wallAt;
for "_i" from 1 to 60 do {
    private _b = "B_556x45_Ball" createVehicle [0, 0, 100];
    _b setPosASL (_shot modelToWorldWorld [random 1, -6, 1.5]);
    _b setVelocity ((_shot vectorModelToWorld [0, 1, 0]) vectorMultiply 850);
    sleep 0.03;
};
private _g = "GrenadeHand" createVehicle [0, 0, 100]; _g setPosASL (_nade modelToWorldWorld [0, -1, 0.2]);
private _s = "SatchelCharge_Remote_Ammo_Scripted" createVehicle [0, 0, 0]; _s setPosASL (_boom modelToWorldWorld [0, -1, 0.2]); _s setDamage 1;
sleep 7;
["60 rifle bullets don't break a wall", !isNull _shot && { alive _shot }, str damage _shot] call HS_check;
(format ["one hand grenade does %1 damage to a wooden wall", if (isNull _nade) then { "full" } else { damage _nade }]) call HS_log;
["a satchel charge breaks a wall", isNull _boom, if (isNull _boom) then { "" } else { str damage _boom }] call HS_check;

// felling
private _tree = (nearestTerrainObjects [[worldSize / 2, worldSize / 2], ["TREE", "SMALL TREE"], 3000, false]) select 0;
for "_i" from 1 to HS_treeHits do { ["HS_cut", [objNull, _tree, HS_treeLogs, HS_treeHits]] call CBA_fnc_localEvent };
["a felled tree falls and is remembered", damage _tree == 1 && { count HS_trees == 1 }] call HS_check;

// wrecks: one from the map, one that was a vehicle
private _wrecks = []; for "_i" from 0 to 15 do { for "_j" from 0 to 15 do { if (count _wrecks < 3) then { { if ("wreck" in toLower ((getModelInfo _x) select 0)) then { _wrecks pushBack _x } } forEach nearestTerrainObjects [[(_i + 0.5) * worldSize / 16, (_j + 0.5) * worldSize / 16], ["HIDE", "BUILDING", "HOUSE", "SHIPWRECK"], worldSize / 22, false, true] } } };
private _old = _wrecks param [0, objNull];
(format ["wrecks on the map found: %1", _wrecks apply { (getModelInfo _x) select 0 }]) call HS_log;
if (!isNull _old) then {
    for "_i" from 2 to HS_wreckUses do { ["HS_salvaged", [_old]] call CBA_fnc_localEvent };
    ["a wreck stays while there is metal in it", !isObjectHidden _old] call HS_check;
    ["HS_salvaged", [_old]] call CBA_fnc_localEvent; sleep 0.5;
    ["then it is gone", isObjectHidden _old && { count HS_wrecks == 1 }] call HS_check;
};
private _car = createVehicle ["C_Offroad_01_F", _f getPos [90, 100], [], 0, "NONE"]; _car setDamage 1; sleep 1;
for "_i" from 1 to HS_wreckUses do { ["HS_salvaged", [_car]] call CBA_fnc_localEvent }; sleep 0.5;
["a destroyed car goes too", isNull _car] call HS_check;
sleep 5; ["the felled tree disappears", isObjectHidden _tree] call HS_check;
_tree hideObjectGlobal false; _tree setDamage 0; if (!isNull _old) then { _old hideObjectGlobal false }; // loading has to hide them again

// save, wipe, load
_box addWeaponWithAttachmentsCargoGlobal [["arifle_MX_F", "muzzle_snds_H", "", "optic_Aco", ["30Rnd_65x39_caseless_mag", 17], [], ""], 1];
_box addMagazineAmmoCargo ["30Rnd_65x39_caseless_mag", 1, 11];
_box addBackpackCargoGlobal ["B_Kitbag_mcamo", 1];
((everyContainer _box) select 0 select 1) addItemCargoGlobal ["FirstAidKit", 3];
[_bob, _door, "fit", "1234"] call HS_fnc_lock;
_gate animateSource ["Door_1_source", 1, true];
sleep 1;
private _picture = { private _l = (HS_pieces select { !isNull _x }) apply { format ["%1 %2 %3", typeOf _x, (getPosWorld _x) apply { _x toFixed 1 }, (getDir _x) toFixed 0] }; _l sort true; _l };
private _was = call _picture;
private _cargo = [_box] call HS_fnc_store;
private _t = diag_tickTime;
call HS_fnc_save;
private _took = diag_tickTime - _t;
{ deleteVehicle _x } forEach HS_pieces; HS_pieces = []; HS_trees = []; HS_wrecks = []; HS_loaded = false;
sleep 1;
call HS_fnc_load; sleep 0.5;
private _is = call _picture;
["everything comes back in its place", _was isEqualTo _is, format ["%1 pieces, saved in %2 s", count _is, _took toFixed 3]] call HS_check;
if (_was isNotEqualTo _is) then { (format ["missing %1 / extra %2", _was - _is, _is - _was]) call HS_log };
private _one = { private _c = _this; HS_pieces select (HS_pieces findIf { typeOf _x == _c }) };
["the crate keeps weapons, part-used magazines and full backpacks", ([("HS_Crate" call _one)] call HS_fnc_store) isEqualTo _cargo, str _cargo] call HS_check;
["the code lock is still on", ("HS_Door" call _one) getVariable ["hs_locked", false] && { ("HS_Door" call _one) getVariable ["hs_code", ""] == "1234" }] call HS_check;
["the gate is still open", ("HS_Gate" call _one) animationSourcePhase "Door_1_source" > 0.9] call HS_check;
["the felled tree stays gone", count HS_trees == 1 && { isObjectHidden _tree }] call HS_check;
if (!isNull _old) then { ["so does the emptied wreck", isObjectHidden _old && { count HS_wrecks == 1 }] call HS_check };

// the limit setting
HS_limit = 5;
["the piece limit works", isNull (["HS_Wall", [_side vectorAdd [20, 20, 0], 0]] call _put)] call HS_check;
HS_limit = 0;
["0 means unlimited", !isNull (["HS_Wall", [_side vectorAdd [20, 20, 0], 0]] call _put)] call HS_check;
// taking apart
private _n = count HS_pieces;
private _r = HS_pieces select (HS_pieces findIf { typeOf _x == "HS_Roof" });
[_bob, _r] call HS_fnc_dismantle; sleep 0.2;
["a piece can be taken apart", count HS_pieces == _n - 1 && { isNull _r }] call HS_check;
private _c = "HS_Crate" call _one;
[_bob, _c] call HS_fnc_dismantle;
["a crate with things in it can't", !isNull _c] call HS_check;
profileNamespace setVariable [HS_saveName, nil];
HS_loaded = false;
"finished" call HS_log;
