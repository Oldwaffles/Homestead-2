// One server, four maps in a row without a restart: test map, new Antistasi campaign, test map again, the same campaign loaded.
// Each time the right base must come back, and only that one.
HS_log = { diag_log text ("HSTEST " + _this) };
HS_check = { params ["_name", "_ok", ["_detail", ""]]; (format ["%1  %2  %3", ["FAIL", "PASS"] select _ok, _name, _detail]) call HS_log };
private _step = (uiNamespace getVariable ["HS_step", 0]) + 1;
uiNamespace setVariable ["HS_step", _step];
(format ["step %1 on %2", _step, worldName]) call HS_log;
private _next = { (format ["changing to %1: %2", _this, "local" serverCommand ("#mission " + _this)]) call HS_log };
private _names = { private _l = (HS_pieces select { !isNull _x }) apply { typeOf _x }; _l sort true; _l };
private _bob = objNull;
private _put = {
    params ["_class", "_at"];
    [_bob, _class, "HS_Kit_" + (_class select [3]), _at, [0, 1, 0], [0, 0, 1]] call HS_fnc_placeRequest
};
private _ground = { private _p = +_this; _p set [2, (getTerrainHeightASL _p) + 0.4]; _p };
if (worldName == "Stratis") exitWith {
    private _limit = time + 40;
    waitUntil { sleep 0.2; HS_loaded || time > _limit };
    if (_step == 1) then {
        _bob = (createGroup independent) createUnit ["I_Soldier_F", [2000, 5600, 0], [], 0, "NONE"];
        { [_x, ([2000 + 6 * _forEachIndex, 5600, 0] call _ground)] call _put } forEach ["HS_Foundation", "HS_Wall", "HS_Generator"];
        call HS_fnc_save;
        ["the first map's base is built", count HS_pieces == 3, str (call _names)] call HS_check;
    } else {
        ["back on the first map, its own base is there and nothing else", (call _names) isEqualTo ["HS_Foundation", "HS_Generator", "HS_Wall"], str (call _names)] call HS_check;
        profileNamespace setVariable [HS_saveName, nil];
    };
    "Antistasi_green_sea.green_sea" call _next;
};
private _limit = time + 120;
waitUntil { sleep 0.5; !isNil "A3A_backgroundInitDone" || { time > _limit } };
["nothing is loaded while the campaign menu is open", !HS_loaded && { count HS_pieces == 0 }] call HS_check;
sleep 2;
if (_step == 2) then {
    [createHashMapFromArray [
        ["startType", "new"], ["name", "HS test"], ["startPos", markerPos "Synd_HQ"], ["useNewNamespace", true],
        ["factions", ["Vanilla_NATO_Arid", "Vanilla_CSAT_Arid", "Vanilla_FIA", "Vanilla_Civ", "Vanilla_Remnants"]],
        ["addonVics", []], ["DLC", []], ["params", createHashMap]
    ]] call A3A_fnc_startGame;
} else {
    private _saves = call A3A_fnc_collectSaveData;
    ["Antistasi lists its saved campaign", _saves isNotEqualTo [], str (count _saves)] call HS_check;
    if (_saves isEqualTo []) exitWith {};
    private _game = _saves select 0;
    _game set ["startType", "load"];
    [_game] call A3A_fnc_startGame;
};
_limit = time + 240;
waitUntil { sleep 1; !isNil "serverInitDone" || { time > _limit } };
["the campaign starts", !isNil "serverInitDone", str A3A_saveTarget] call HS_check;
_limit = time + 20;
waitUntil { sleep 0.5; HS_loaded || { time > _limit } };
if (_step == 2) then {
    ["a new campaign starts with no base", HS_loaded && { count HS_pieces == 0 }, HS_saveName] call HS_check;
    private _hq = markerPos "Synd_HQ";
    _bob = (createGroup teamPlayer) createUnit ["I_G_Soldier_F", _hq, [], 5, "NONE"];
    private _home = (_hq getPos [18, 45]) call _ground;
    ["you can build at your HQ", !isNull (["HS_Foundation", _home] call _put), [_home] call HS_fnc_buildCheck] call HS_check;
    ["HS_Gate", (_hq getPos [30, 45]) call _ground] call _put;
    ["HS_Crate", (_hq getPos [22, 45]) call _ground] call _put;
    private _enemy = (airportsX select { sidesX getVariable [_x, sideUnknown] != teamPlayer }) select 0;
    ["but not at an enemy airfield", isNull (["HS_Foundation", (markerPos _enemy) call _ground] call _put), [markerPos _enemy] call HS_fnc_buildCheck] call HS_check;
    ["the shop can use Antistasi's money", !isNil "A3A_fnc_resourcesPlayer"] call HS_check;
    sleep 45; // give its clean-up a chance to misbehave
    ["Antistasi leaves the pieces alone", count (call _names) == 3, str (call _names)] call HS_check;
    call HS_fnc_save;
    [] spawn A3A_fnc_saveLoop;
    sleep 3;
    _limit = time + 90;
    waitUntil { sleep 1; !savingServer || { time > _limit } };
    ["Antistasi saves", !savingServer] call HS_check;
    "HS_Test.Stratis" call _next;
} else {
    ["the loaded campaign brings its base back", (call _names) isEqualTo ["HS_Crate", "HS_Foundation", "HS_Gate"], format ["%1 %2", HS_saveName, call _names]] call HS_check;
    "finished" call HS_log;
};
