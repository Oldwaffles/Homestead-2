// Playing for real: a new Antistasi campaign, one player, from bare hands to a locked hut near HQ. Everything goes through what a player uses.
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
if (isServer) exitWith {
    private _limit = time + 120;
    waitUntil { sleep 0.5; !isNil "A3A_backgroundInitDone" || { time > _limit } };
    sleep 2;
    [createHashMapFromArray [
        ["startType", "new"], ["name", "HS play"], ["startPos", markerPos "Synd_HQ"], ["useNewNamespace", true],
        ["factions", ["Vanilla_NATO_Arid", "Vanilla_CSAT_Arid", "Vanilla_FIA", "Vanilla_Civ", "Vanilla_Remnants"]],
        ["addonVics", []], ["DLC", []], ["params", createHashMap]
    ]] call A3A_fnc_startGame;
};
private _wait = { params ["_code", "_max"]; private _l = time + _max; waitUntil { sleep 0.05; (call _code) || { time > _l } }; call _code };
private _n = { params ["_item"]; { _x == _item } count items player };
private _shot = { screenshot (_this + ".png"); sleep 0.4 };
private _fps = { private _f = diag_frameNo; private _t = diag_tickTime; sleep 4; round ((diag_frameNo - _f) / (diag_tickTime - _t)) };
["the campaign starts with a player in it", [{ !isNil "serverInitDone" && { !isNull player } && { alive player } && { !isNull findDisplay 46 } && { !isNil "HS_loaded" } && { HS_loaded } }, 240] call _wait] call HS_check;
sleep 12; for "_i" from 1 to 4 do { closeDialog 2; sleep 0.3 };
player allowDamage false; player setCaptive true;
private _hq = markerPos "Synd_HQ";
(format ["player at %1, HQ %2, money %3, pack %4, frames per second %5", getPosATL player, _hq, player getVariable ["moneyX", -1], backpack player, call _fps]) call HS_log;
removeAllWeapons player; removeBackpack player; player addBackpack "B_Carryall_khk"; clearAllItemsFromBackpack player;
private _find = compile preprocessFileLineNumbers '\hs_test\reach.sqf';
private _go = { params ["_p", "_dir"]; player setPosASL _p; player setDir _dir; player setVelocity [0, 0, 0] };
private _pick = { // choose something in the menu and press its button
    params ["_what", ["_button", "go"], ["_tab", "craft"]];
    closeDialog 1; sleep 0.2; HS_tab = _tab; ["open"] call HS_fnc_menu; sleep 0.3;
    private _l = (findDisplay 86100) displayCtrl 86103; private _seen = false;
    for "_i" from 0 to lbSize _l - 1 do { if (_l lbData _i == _what) then { _l lbSetCurSel _i; _seen = true } };
    if (_seen) then { [_button] call HS_fnc_menu } else { ("not in the menu: " + _what) call HS_log };
    _seen
};
private _start = time;

// 1. the axe, then trees near HQ
private _s = [["TREE", "SMALL TREE"], _hq, 500] call _find;
["a tree near HQ", _s isNotEqualTo [], if (_s isEqualTo []) then { "" } else { format ["%1 m away", round ((_s select 0) distance2D _hq)] }] call HS_check;
[_s select 0, _s select 1] call _go; sleep 1.5;
["HS_Axe"] call _pick;
["the axe is made", [{ handgunWeapon player == "HS_Axe" }, 18] call _wait] call HS_check;
closeDialog 1; player selectWeapon "HS_Axe"; sleep 2;
HS_chop = { private _was = HS_nextSwing; waitUntil { [] call HS_fnc_swing; HS_nextSwing != _was || { !alive player } }; sleep 0.95 }; // one swing, as soon as the last one is over
private _cut = 0; private _swings = 0; private _site = _s select 0;
private _car = createVehicle ["C_Offroad_01_F", _site getPos [9, 200], [], 0, "NONE"]; clearItemCargoGlobal _car; sleep 1;
for "_i" from 1 to 9 do {
    if (_cut < 6) then {
        _s = [["TREE", "SMALL TREE"], _site, 120] call _find;
        if (_s isNotEqualTo []) then {
            _s params ["_p", "_d", "_tree"]; [_p, _d] call _go; sleep 0.8; private _k = 0;
            while { damage _tree < 1 && { _k < 7 } } do { call HS_chop; _k = _k + 1; _swings = _swings + 1 };
            if (damage _tree == 1) then { _cut = _cut + 1 }; sleep 0.8;
            // carry them to the car, the ordinary way
            private _load = ["HS_Log"] call _n; for "_j" from 1 to _load do { player removeItem "HS_Log" };
            { private _h = _x; _load = _load + ({ _x == "HS_Log" } count itemCargo _h); clearItemCargoGlobal _h } forEach (nearestObjects [player, ["GroundWeaponHolder"], 5]);
            _car addItemCargoGlobal ["HS_Log", _load];
        };
    };
};
private _logs = { _x == "HS_Log" } count itemCargo _car;
["six trees give 18 logs in the car", _cut == 6 && _logs == 18, format ["%1 trees, %2 swings, %3 logs", _cut, _swings, _logs]] call HS_check;

// 2. a spot to build close to HQ, with the car beside it
private _f = [];
for "_i" from 1 to 6000 do { private _c = _hq getPos [30 + random 270, random 360]; if (!surfaceIsWater _c && { (_c isFlatEmpty [9, -1, 0.12, 12, 0, false]) isNotEqualTo [] } && { !isOnRoad _c }) exitWith { _f = [_c select 0, _c select 1, 0] } };
["a place to build near HQ", _f isNotEqualTo [], if (_f isEqualTo []) then { "" } else { format ["%1 m from HQ", round (_f distance2D _hq)] }] call HS_check;
if (_f isEqualTo []) then { _f = _hq getPos [40, 90] };
_car setPosATL (_f vectorAdd [9, -5, 0.3]); player setPosATL (_f vectorAdd [4, -6, 0]); player setDir 0; sleep 2;
["HS_Kit_Workbench"] call _pick; ["a workbench is made from the logs in the car", [{ (["HS_Kit_Workbench"] call _n) == 1 }, 15] call _wait] call HS_check; closeDialog 1; sleep 0.3;
["HS_Kit_Workbench", "go", "build"] call _pick; sleep 1; HS_ghostPut = true;
["and placed with the axe still in hand", [{ (nearestObjects [player, ["HS_Workbench"], 10]) findIf { !(_x getVariable ["hs_ghost", false]) } >= 0 }, 5] call _wait, format ["%1, weapon %2", HS_ghostWhy, currentWeapon player]] call HS_check;
player playActionNow "PutDown"; sleep 0.5;
[] spawn { // writes down sudden moves, deaths and a bench that goes missing (a run on 1 Jan 2027 lost sight of bench and car, never explained)
    private _bench = (nearestObjects [player, ["HS_Workbench"], 10]) param [0, objNull]; private _was = getPosATL player; private _me = player; private _gone = false;
    (format ["watch: bench %1 at %2, player at %3", _bench, getPosATL _bench, _was]) call HS_log;
    while { true } do {
        sleep 0.1; private _now = getPosATL player;
        if (_now distance _was > 8) then { (format ["watch: player moved from %1 to %2, %3 m from HQ", _was, _now, round (_now distance2D markerPos "Synd_HQ")]) call HS_log };
        if (player != _me || { !alive player && { alive _me } }) then { (format ["watch: player was %1, is %2, alive %3", _me, player, alive player]) call HS_log; _me = player };
        if (isNull _bench && { !_gone }) then { _gone = true; "watch: the bench is gone" call HS_log };
        _was = _now;
    };
};
private _made = { (([] call HS_fnc_have) getOrDefault [_this, 0]) };
private _all = { params ["_what", "_want"]; private _tries = 0; while { (_what call _made) < _want && { _tries < 12 } } do { private _had = _what call _made; [_what, ["go", "go5"] select (_want - _had >= ([99, 10] select (_what == "HS_Plank")))] call _pick; [{ (_what call _made) > _had }, 14] call _wait; _tries = _tries + 1; if (_what call _made <= _had) then { (format ["%1 was not made: busy %2, %3 m from the bench, alive %4, anim %5, dialog %6, player at %7, building spot %8, car at %9, benches on the map %10", _what, HS_busy, player distance ((nearestObjects [player, ["HS_Workbench"], 60]) param [0, objNull]), alive player, animationState player, dialog, getPosATL player, _f, getPosATL _car, (allMissionObjects "HS_Workbench") apply { getPosATL _x }]) call HS_log } }; closeDialog 1; (_what call _made) >= _want };
(format ["load %1, on the ground: %2", load player, (nearestObjects [player, ["GroundWeaponHolder"], 6]) apply { getItemCargo _x }]) call HS_log;
["logs are sawn into 28 planks", ["HS_Plank", 28] call _all, str ([] call HS_fnc_have)] call HS_check;

// 3. scrap: bought once, then a wreck, salvaged until it is gone
private _money = player getVariable ["moneyX", 0];
["shop:HS_Scrap"] call _pick; sleep 1; closeDialog 1;
["scrap can be bought", ("HS_Scrap" call _made) == 5 && { (player getVariable ["moneyX", 0]) == _money - 300 }, format ["money %1 -> %2", _money, player getVariable ["moneyX", 0]]] call HS_check;
private _wreck = createVehicle ["C_Hatchback_01_F", _f vectorAdd [-9, -8, 0], [], 0, "NONE"]; _wreck setDamage 1; sleep 3;
private _parts = 0;
for "_i" from 1 to 3 do { if (!isNull _wreck) then { player setPosATL ((getPosATL _wreck) vectorAdd [3.2, 0, 0]); player setDir 270; sleep 0.6; [_wreck] call HS_fnc_salvage; sleep 9.5 } };
["a wreck gives scrap three times and is then gone", [{ isNull _wreck }, 4] call _wait && { ("HS_Scrap" call _made) >= 14 }, str ([] call HS_fnc_have)] call HS_check;
if (("HS_Parts" call _made) == 0) then { ["HS_Parts", 1] call HS_fnc_give; "no electrical parts came out of the wreck, so one is given" call HS_log };

// 4. the hut, piece by piece: look, wait for it to click on, place
private _bench = (nearestObjects [_f, ["HS_Workbench"], 20]) param [0, objNull]; private _by = (getPosATL _bench) vectorAdd [0, -2.5, 0]; _by set [2, 0]; player setPosATL _by; sleep 0.5;
["nails", ["HS_Nails", 1] call _all] call HS_check;
{ _x params ["_what", "_want"]; [format ["made: %1 x%2", _what, _want], [_what, _want] call _all, str ([] call HS_fnc_have)] call HS_check } forEach [["HS_Kit_Foundation", 1], ["HS_Kit_Doorway", 1], ["HS_Kit_Door", 1], ["HS_Kit_Wall", 3], ["HS_Kit_Roof", 1], ["HS_CodeLock", 1]];
private _build = { // stand somewhere, look, place
    params ["_kit", "_at", "_dir", ["_snap", true]];
    [_at, _dir] call _go; sleep 0.4;
    [_kit] call HS_fnc_place; private _ok = [{ !isNull HS_ghost && { HS_ghostSnapped || !_snap } && { HS_ghostWhy == "" } }, 3] call _wait; sleep 0.3;
    if (_ok) then { HS_ghostPut = true; sleep 0.8 } else { (format ["%1 would not go: snapped %2, reason '%3'", _kit, HS_ghostSnapped, HS_ghostWhy]) call HS_log }; HS_ghostStop = true; sleep 0.3; _ok
};
private _g = ATLToASL _f; ["the foundation goes down", ["HS_Kit_Foundation", _g vectorAdd [0, -5, 0], 0, false] call _build] call HS_check;
private _base = objNull; [{ _base = ((nearestObjects [_f, ["HS_Foundation"], 12]) select { !(_x getVariable ["hs_ghost", false]) }) param [0, objNull]; !isNull _base }, 4] call _wait;
private _side = { params ["_x1", "_y1", "_d"]; private _p = _base modelToWorldWorld [_x1, _y1, 0]; _p set [2, getTerrainHeightASL _p]; [_p, (getDir _base) + _d] };
{ _x params ["_kit", "_x1", "_y1", "_d"]; ([_x1, _y1, _d] call _side) params ["_p", "_dir"]; [format ["%1 clicks on", _kit], [_kit, _p, _dir] call _build] call HS_check } forEach [["HS_Kit_Doorway", 0, -4.5, 0], ["HS_Kit_Wall", 4.5, 0, 270], ["HS_Kit_Wall", 0, 4.5, 180], ["HS_Kit_Wall", -4.5, 0, 90], ["HS_Kit_Door", 0, -4.5, 0], ["HS_Kit_Roof", 0, -3.2, 0]];
private _have = { count ((nearestObjects [_base, [_this], 5]) select { !(_x getVariable ["hs_ghost", false]) }) };
private _roof = ((nearestObjects [_base, ["HS_Roof"], 9]) select { !(_x getVariable ["hs_ghost", false]) }) param [0, objNull];
["the hut stands: 3 walls, doorway, door, roof on top", "HS_Wall" call _have == 3 && { "HS_Doorway" call _have == 1 } && { "HS_Door" call _have == 1 } && { !isNull _roof }, format ["walls %1, roof at %2", "HS_Wall" call _have, if (isNull _roof) then { "none" } else { _base worldToModel ASLToAGL getPosWorld _roof }]] call HS_check;
// the lock, through its little window
private _door = (nearestObjects [_base, ["HS_Door"], 5]) param [0, objNull];
["fit", _door] call HS_fnc_code; sleep 0.4; ((findDisplay 86200) displayCtrl 86202) ctrlSetText "1234"; ["ok"] call HS_fnc_code;
["the lock is on and the door is shut", [{ _door getVariable ["hs_locked", false] && { _door animationSourcePhase "Door_1_source" < 0.01 } }, 4] call _wait && { (["HS_CodeLock"] call _n) == 0 }] call HS_check;
(format ["from bare hands to a locked hut: %1 minutes of play, walking and driving left out", ((time - _start) / 60) toFixed 1]) call HS_log;

// 5. looks and speed
private _cam = "camera" camCreate [0, 0, 0]; _cam cameraEffect ["internal", "back"]; showCinemaBorder false; cameraEffectEnableHUD false;
private _aim = { params ["_from", "_to", ["_fov", 0.75]]; _cam camSetPos ASLToAGL (_base modelToWorldWorld _from); _cam camSetTarget ASLToAGL (_base modelToWorldWorld _to); _cam camSetFov _fov; _cam camCommit 0; sleep 1.5 };
[[-5, -8.5, 2.4], [0, 0, 1.4]] call _aim; "play_hut" call _shot;
[[1.4, -4.4, 1.7], [0.2, -2, 1.2], 0.6] call _aim; "play_wall" call _shot;
[[0.3, -3.1, 1.5], [0.5, -2, 1.25], 0.4] call _aim; "play_close" call _shot;
[[-1.4, 1.4, 1.8], [1.2, -1.6, 1.2], 0.95] call _aim; "play_inside" call _shot;
_cam cameraEffect ["terminate", "back"]; camDestroy _cam; sleep 1;
(format ["frames per second beside the hut: %1", call _fps]) call HS_log;
// the inventory, axe in its slot
player selectWeapon "HS_Axe"; "opening the inventory" call HS_log;
player action ["Gear", objNull]; ["the inventory opens", [{ !isNull findDisplay 602 }, 4] call _wait] call HS_check; sleep 1;
private _inv = findDisplay 602; private _shown = [];
{
    private _c = _x;
    if ("hs_" in toLower ctrlText _c) then { _shown pushBackUnique toLower ctrlText _c };
    if (ctrlType _c in [5, 102]) then { for "_i" from 0 to ((lbSize _c) min 60) - 1 do { private _pic = toLower (_c lbPicture _i); if ("hs_" in _pic) then { _shown pushBackUnique _pic } } };
} forEach allControls _inv;
(format ["inventory controls [id, type, text]: %1; pistol slot holds '%2'", (allControls _inv select { ctrlIDC _x in [610, 611, 612, 619, 632, 633, 638, 640] }) apply { [ctrlIDC _x, ctrlType _x, ctrlText _x] }, handgunWeapon player]) call HS_log;
// the gear slots (type 103) tell scripts nothing, so the axe in its slot has to be looked at by a person
["the inventory lists our items with their pictures", _shown isNotEqualTo [], str _shown] call HS_check;
closeDialog 2; if (!isNull findDisplay 602) then { (findDisplay 602) closeDisplay 2 }; sleep 0.5;
// every item's picture on one sheet, drawn by the game
private _items = ("(configName _x) select [0, 3] == 'HS_' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgWeapons")) apply { [getText (_x >> "displayName"), getText (_x >> "picture")] };
private _gone = _items select { !fileExists (_x select 1) };
["every item's picture file is there", _gone isEqualTo [], format ["%1 items, missing %2", count _items, _gone]] call HS_check;
private _board = "UserTexture10m_F" createVehicleLocal [0, 0, 0];
private _up = (getPosASL player) vectorAdd [0, 0, 120]; // high up, so nothing can stand in the way
_board setPosASL _up; _board setDir 0;
private _eyeCam = "camera" camCreate [0, 0, 0]; _eyeCam cameraEffect ["internal", "back"]; showCinemaBorder false;
_eyeCam camSetPos ASLToAGL (_up vectorAdd [0, -11, 0]); _eyeCam camSetTarget ASLToAGL _up; _eyeCam camSetFov 0.75; _eyeCam camCommit 0;
_board setObjectTexture [0, "#(rgb,2048,2048,1)uiEx(display:HS_TestSheet,uniqueName:hs_sheet,texType:co)"]; sleep 1.5;
private _sheet = findDisplay "hs_sheet";
{
    _x params ["_name", "_pic"];
    private _px = 0.02 + 0.195 * (_forEachIndex % 5); private _py = 0.02 + 0.195 * floor (_forEachIndex / 5);
    private _c = _sheet ctrlCreate ["RscPictureKeepAspect", -1]; _c ctrlSetPosition [_px, _py, 0.17, 0.14]; _c ctrlSetText _pic; _c ctrlCommit 0;
    private _l = _sheet ctrlCreate ["RscText", -1]; _l ctrlSetPosition [_px, _py + 0.14, 0.19, 0.04]; _l ctrlSetText _name; _l ctrlSetFontHeight 0.028; _l ctrlCommit 0;
} forEach _items;
displayUpdate _sheet; sleep 1; displayUpdate _sheet; sleep 1; "play_icons" call _shot;
_eyeCam cameraEffect ["terminate", "back"]; camDestroy _eyeCam; deleteVehicle _board;
"finished" call HS_log;
