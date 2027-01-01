// What went wrong in the first session with friends (PLAYTEST.md 25 to 36), seen from a joined player ('player') or a host ('single').
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
waitUntil { sleep 0.2; !isNull player && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { time > 3 } };
player allowDamage false; removeAllWeapons player; removeAllItems player; player addBackpack "B_Carryall_khk"; clearAllItemsFromBackpack player;
private _wait = { params ["_code", "_max"]; private _l = time + _max; waitUntil { sleep 0.05; (call _code) || { time > _l } }; call _code };
private _shot = { screenshot (_this + ".png"); sleep 0.35 };
setViewDistance 800;
private _f = []; for "_i" from 1 to 9000 do { private _c = [random worldSize, random worldSize, 0]; if (!surfaceIsWater _c && { (_c isFlatEmpty [10, -1, 0.05, 14, 0, false]) isNotEqualTo [] }) exitWith { _f = _c } };
player setPosATL _f; player setDir 0; sleep 1;
private _s = [_f select 0, (_f select 1) + 2.5, getTerrainHeightASL [_f select 0, (_f select 1) + 2.5]];
private _put = { params ["_c", "_o"]; private _p = _s vectorAdd _o; _p set [2, (getTerrainHeightASL _p) + (_o select 2)]; ["HS_place", [player, _c, "HS_Kit_" + (_c select [3]), _p, [0, 1, 0], [0, 0, 1]]] call CBA_fnc_serverEvent };
{ _x call _put } forEach [["HS_Gate", [0, 0, 0]], ["HS_Crate", [-9, 0, 0]], ["HS_Crate", [-12, 0, 0]], ["HS_Lantern", [8, 0, 0.15]], ["HS_Floodlight", [11, 0, 1.55]], ["HS_Generator", [14, 0, 1.55]]]; // the last two at eye level: the test player can only look straight ahead
sleep 2;
private _near = { params ["_c", "_o"]; (nearestObjects [ASLToAGL (_s vectorAdd _o), [_c], 2.5]) param [0, objNull] };
private _gate = ["HS_Gate", [0, 0, 0]] call _near; private _a = ["HS_Crate", [-9, 0, 0]] call _near; private _b = ["HS_Crate", [-12, 0, 0]] call _near;
private _lantern = ["HS_Lantern", [8, 0, 0]] call _near; private _lamp = ["HS_Floodlight", [11, 0, 0]] call _near; private _gen = ["HS_Generator", [14, 0, 0]] call _near;
["everything stands", !(objNull in [_gate, _a, _b, _lantern, _lamp, _gen]), str [_gate, _a, _b, _lantern, _lamp, _gen]] call HS_check;
private _at = { params ["_thing", ["_aside", 0.25]]; private _p = getPosASL _thing; player setPosASL [(_p select 0) + _aside, (_p select 1) - 1.7, getTerrainHeightASL _p]; player setDir 0; sleep 0.2; private _to = (_thing modelToWorldWorld (boundingCenter _thing vectorMultiply 0)) vectorDiff eyePos player; sleep 0.5 };
private _can = { private _w = _this; actionIDs player findIf { private _q = player actionParams _x; _w in (_q select 0) && { player call compile (_q select 7) } } >= 0 };
private _ours = { { ((player actionParams _x) select 0) in ["Open", "Close", "Swing", "Check fuel", "Switch on"] } count actionIDs player };
// 1. the entries
[_gate] call _at;
["the gate can be opened", "Open" call _can, str HS_look] call HS_check;
private _n = count actionIDs player; sleep 3;
["entries are not added twice", count actionIDs player == _n && { (call _ours) == 5 }, format ["%1, then %2", _n, count actionIDs player]] call HS_check;
private _gone = false; isNil { removeAllActions player; _gone = !("Open" call _can) }; ["(they are gone)", _gone] call HS_check;
["taken off like Antistasi does: they come back", [{ "Open" call _can }, 2.5] call _wait && { count actionIDs player == _n }, str count actionIDs player] call HS_check;
if (isMultiplayer) then {
    private _old = player; player allowDamage true; player setDamage 1;
    ["a new body after death", [{ !isNull player && { player != _old } && { alive player } }, 20] call _wait, str player] call HS_check;
    sleep 2.5; player allowDamage false; removeAllWeapons player; if (backpack player == "") then { player addBackpack "B_Carryall_khk" }; clearAllItemsFromBackpack player;
    [_gate] call _at;
    ["after death the gate can still be opened", [{ "Open" call _can }, 2.5] call _wait && { (call _ours) == 5 }, format ["%1 entries, ours %2, look %3", count actionIDs player, call _ours, HS_look]] call HS_check;
};
["open", _gate] call HS_fnc_code; ["and it opens", [{ _gate animationSourcePhase "Door_1_source" > 0.95 }, 4] call _wait] call HS_check; ["open", _gate] call HS_fnc_code;
// 2. taking things out by hand: an ordinary crate, and one frozen as they used to be
[_b, false] remoteExec ["enableSimulationGlobal", 2];
{ _x addItemCargoGlobal ["HS_Plank", 5]; _x addMagazineCargoGlobal ["30Rnd_65x39_caseless_mag", 3]; _x addWeaponCargoGlobal ["arifle_MX_F", 1] } forEach [_a, _b]; sleep 1.5;
private _take = { // through the game's own take action, like a hand in the inventory
    params ["_box"]; [_box] call _at; removeAllWeapons player; { player removeMagazine _x } forEach magazines player;
    player action ["TakeWeapon", _box, "arifle_MX_F"]; private _w = [{ primaryWeapon player == "arifle_MX_F" }, 5] call _wait;
    private _left = count weaponCargo _box; [_w, _left]
};
private _ra = [_a] call _take; private _rb = [_b] call _take;
["a thing can be taken out of the crate", (_ra select 0) && { (_ra select 1) == 0 }, format ["simulated %1: taken %2", simulationEnabled _a, _ra]] call HS_check;
(format ["for comparison, a frozen crate (simulated %1): taken %2", simulationEnabled _b, _rb]) call HS_log;
private _p0 = getPosWorld _a; sleep 2; ["the crate stays where it is", (getPosWorld _a) distance _p0 < 0.01 && { (vectorUp _a) select 2 > 0.99 }, str ((getPosWorld _a) vectorDiff [_s select 0, _s select 1, 0])] call HS_check;
// 3. where things go
{ player removeItem _x } forEach items player; sleep 0.3;
private _t0 = diag_tickTime; private _where = ["HS_CodeLock"] call HS_fnc_give;
["a made lock is there at once", [{ "HS_CodeLock" in items player }, 3] call _wait, format ["%1 after %2 s", _where, diag_tickTime - _t0]] call HS_check;
["and the game says where", _where in ["in your uniform", "in your vest", "in your backpack"], _where] call HS_check;
player removeItem "HS_CodeLock";
while { player canAdd "HS_Log" } do { player addItem "HS_Log" }; while { player canAdd "HS_Nails" } do { player addItem "HS_Nails" };
[_a] call _at; _where = ["HS_CodeLock"] call HS_fnc_give;
["a full pack: it goes in the crate and says so", _where == "in the storage crate" && { [{ "HS_CodeLock" in (itemCargo _a + itemCargo _b) }, 3] call _wait }, _where] call HS_check;
[_gate] call _at; sleep 0.3;
["a lock in a crate close by can be fitted", "Fit code lock" call _can, str HS_look] call HS_check;
["fit", _gate] call HS_fnc_code; sleep 0.3; ((findDisplay 86200) displayCtrl 86202) ctrlSetText "1234"; ["ok"] call HS_fnc_code;
["and it ends up on the gate", [{ _gate getVariable ["hs_locked", false] }, 4] call _wait && { !("HS_CodeLock" in (itemCargo _a + itemCargo _b)) }] call HS_check;
// 4. lights, by day and by night
player setPosASL (_s vectorAdd [11, -9, 0]); removeAllItems player;
private _cam = "camera" camCreate [0, 0, 0]; showCinemaBorder false; _cam cameraEffect ["internal", "back"];
private _aim = { params ["_from", "_to", "_fov"]; _cam camSetPos ASLToAGL (_s vectorAdd _from); _cam camSetTarget ASLToAGL (_s vectorAdd _to); _cam camSetFov _fov; _cam camCommit 0; sleep 1.2 };
[[2035, 6, 24, 11, 0]] remoteExec ["setDate", 0]; sleep 1;
{ if (!("No power" call _can)) then { [_lamp, _x] call _at } } forEach [0, 0.05, -0.05, 0.1, -0.1, 0.2, 0, 0.03, -0.03, 0.15, -0.15]; // a thin post
["a dark floodlight says why", "No power" call _can, str [HS_look, getPosASL player, getPosASL _lamp, eyeDirection player, _lamp getVariable ["hs_on", "-"]]] call HS_check;
[_gen] call _at; ["an empty generator says how to fill it", "No fuel" call _can, str HS_look] call HS_check;
player setPosASL (_s vectorAdd [11, -12, 0]);
["HS_set", [_lantern, "hs_on", false]] call CBA_fnc_serverEvent; sleep 1.5; [[8.3, -2.2, 1], [8, 0, 0.2], 0.6] call _aim; "lantern_day_off" call _shot;
["HS_set", [_lantern, "hs_on", true]] call CBA_fnc_serverEvent; ["the lantern lights up", [{ HS_lights findIf { (_x select 0) == _lantern } >= 0 }, 3] call _wait] call HS_check; sleep 0.5; "lantern_day_on" call _shot;
["HS_set", [_gen, "hs_fuel", 1]] call CBA_fnc_serverEvent; ["HS_set", [_gen, "hs_on", true]] call CBA_fnc_serverEvent;
["the floodlight lights up", [{ HS_lights findIf { (_x select 0) == _lamp } >= 0 }, 4] call _wait] call HS_check; [[10, -6, 1.6], [11, 0, 0.8], 0.6] call _aim; "flood_day_on" call _shot;
[[2035, 6, 24, 0, 30]] remoteExec ["setDate", 0]; sleep 2; [[9.5, -9, 2.2], [10, 0, 0.5], 0.75] call _aim; "night_both" call _shot; [[8.3, -2.6, 1.2], [8, 0, 0.2], 0.7] call _aim; "lantern_night" call _shot;
[[2035, 6, 24, 11, 0]] remoteExec ["setDate", 0]; sleep 1;
// 5. a rifle on the back while the axe swings and while walking
private _o = _s vectorAdd [4, -14, 0]; _o set [2, getTerrainHeightASL _o]; player setPosASL _o; player setDir 0;
removeAllWeapons player; player addWeapon "arifle_MX_F"; player addWeapon "HS_Axe"; player selectWeapon "HS_Axe"; sleep 3;
private _view = { params ["_x1", "_y1", "_z1"]; _cam camSetPos (player modelToWorld [_x1, _y1, _z1]); _cam camSetTarget (player modelToWorld [0, 0.2, 1.3]); _cam camSetFov 0.75; _cam camCommit 0; sleep 0.4 };
[2.4, -0.9, 1.6] call _view; "back_ready" call _shot;
{ HS_nextSwing = 0; ["HS_swung", [player]] call CBA_fnc_globalEvent; private _t = time; waitUntil { time - _t >= _x }; screenshot format ["back_%1.png", round (_x * 100)]; sleep 1.4 } forEach [0.2, 0.34, 0.48, 0.6];
{ player playMoveNow "AmovPercMrunSrasWpstDf"; sleep _x; [2.4, -0.9, 1.6] call { params ["_x1", "_y1", "_z1"]; _cam camSetPos (player modelToWorld [_x1, _y1, _z1]); _cam camSetTarget (player modelToWorld [0, 0.2, 1.3]); _cam camCommit 0 }; sleep 0.02; screenshot format ["run_%1.png", round (_x * 100)]; sleep 1 } forEach [0.3, 0.5];
"finished" call HS_log;
